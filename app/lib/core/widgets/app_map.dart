import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:maplibre/maplibre.dart';

import '../../theme/app_theme.dart' show AppColors;
import '../utils/context_extensions.dart';

class AppMapStation {
  const AppMapStation({
    required this.id,
    required this.nameArabic,
    required this.nameLatin,
    required this.latitude,
    required this.longitude,
    required this.mode,
    this.crowdStatus,
    this.approximate,
  });

  final String id;
  final String nameArabic;
  final String nameLatin;
  final double latitude;
  final double longitude;
  final String mode;
  final String? crowdStatus;
  final bool? approximate;
}

class AppMapRoute {
  const AppMapRoute({required this.coordinates, required this.mode});

  final List<List<double>> coordinates;
  final String mode;
}

class AppMapControllerStore {
  AppMapControllerStore._();

  static final instance = AppMapControllerStore._();
  MapController? _controller;

  void attach(MapController controller) => _controller = controller;

  void detach(MapController controller) {
    if (identical(_controller, controller)) _controller = null;
  }

  Future<void> moveTo({
    required double latitude,
    required double longitude,
    required double zoom,
  }) async {
    final controller = _controller;
    if (controller == null) return;
    await controller.animateCamera(
      center: Position(longitude, latitude),
      zoom: zoom,
      nativeDuration: Duration.zero,
    );
  }

  Future<void> zoomBy(double delta) async {
    final controller = _controller;
    if (controller == null) return;
    final camera = controller.getCamera();
    await controller.animateCamera(
      center: camera.center,
      zoom: (camera.zoom + delta).clamp(3.0, 19.0).toDouble(),
      nativeDuration: Duration.zero,
    );
  }
}

class AppMap extends StatefulWidget {
  const AppMap({
    super.key,
    required this.initialLatitude,
    required this.initialLongitude,
    required this.initialZoom,
    this.stations = const [],
    this.routes = const [],
    this.clusterStations = true,
    this.languageCode = 'ar',
    this.isOffline = false,
    this.retryToken = 0,
    this.onTap,
    this.onZoomChanged,
    this.onFallbackChanged,
    this.onError,
  });

  static const vectorStyleUrl = 'https://tiles.openfreemap.org/styles/liberty';

  final double initialLatitude;
  final double initialLongitude;
  final double initialZoom;
  final List<AppMapStation> stations;
  final List<AppMapRoute> routes;
  final bool clusterStations;
  final String languageCode;
  final bool isOffline;
  final int retryToken;
  final void Function(double latitude, double longitude)? onTap;
  final ValueChanged<double>? onZoomChanged;
  final ValueChanged<bool>? onFallbackChanged;
  final ValueChanged<String>? onError;

  @override
  State<AppMap> createState() => _AppMapState();
}

class _AppMapState extends State<AppMap> {
  static const _sourceId = 'transitsync-stations';
  static const _routeSourceId = 'transitsync-routes';
  static const _styleLoadTimeout = Duration(seconds: 2);
  static const _styleUris = [
    AppMap.vectorStyleUrl,
    'asset://transitsync_raster_osm_style.json',
    'asset://transitsync_raster_osm_de_style.json',
  ];
  static const _rasterTileUrls = [
    'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
    'https://tile.openstreetmap.de/{z}/{x}/{y}.png',
  ];

  MapController? _controller;
  StyleController? _style;
  Timer? _styleTimer;
  Timer? _sourceUpdateTimer;
  double _zoom = 13;
  String? _lastStationData;
  String? _lastRouteData;
  bool _styleLoaded = false;
  bool _ready = false;
  bool _finalFailure = false;
  bool _tileValidationRunning = false;
  int _styleIndex = 0;

  @override
  void initState() {
    super.initState();
    _zoom = widget.initialZoom;
    if (!kIsWeb && !Platform.isAndroid) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        widget.onFallbackChanged?.call(true);
      });
    }
  }

  @override
  void didUpdateWidget(covariant AppMap oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.retryToken != widget.retryToken) {
      _styleLoaded = false;
      _ready = false;
      _style = null;
      _finalFailure = false;
      _tileValidationRunning = false;
      _styleIndex = 0;
      _lastStationData = null;
      _lastRouteData = null;
    }
    if (oldWidget.isOffline &&
        !widget.isOffline &&
        _styleLoaded &&
        _styleIndex == 0) {
      unawaited(_verifyVectorTilesWithFallback());
    }
    if (oldWidget.stations != widget.stations ||
        oldWidget.routes != widget.routes ||
        oldWidget.clusterStations != widget.clusterStations ||
        oldWidget.languageCode != widget.languageCode) {
      _scheduleSourceUpdate();
    }
  }

  @override
  void dispose() {
    _styleTimer?.cancel();
    _sourceUpdateTimer?.cancel();
    final controller = _controller;
    if (controller != null) AppMapControllerStore.instance.detach(controller);
    super.dispose();
  }

  void _onMapCreated(MapController controller) {
    _controller = controller;
    AppMapControllerStore.instance.attach(controller);
    _styleTimer?.cancel();
    _styleTimer = Timer(_styleLoadTimeout, () {
      if (!mounted || _styleLoaded) return;
      _advanceStyle(
        'Map style ${_styleUris[_styleIndex]} did not load within '
        '${_styleLoadTimeout.inSeconds} seconds.',
      );
    });
  }

  void _onStyleLoaded(StyleController style) {
    _styleTimer?.cancel();
    _style = style;
    _styleLoaded = true;
    unawaited(_finishStyleSetup(style));
  }

  Future<void> _finishStyleSetup(StyleController style) async {
    try {
      final sourcesInstalled = await _installSources(style)
          .timeout(_styleLoadTimeout);
      if (!sourcesInstalled || !mounted) return;
      if (_styleIndex == 0) {
        if (widget.isOffline) {
          if (mounted) setState(() => _ready = true);
          widget.onFallbackChanged?.call(false);
        } else {
          await _verifyVectorTilesWithFallback();
        }
        return;
      }
      await _verifyRasterTile(_rasterTileUrls[_styleIndex - 1]);
      if (mounted) {
        setState(() => _ready = true);
        widget.onFallbackChanged?.call(false);
      }
    } on Exception catch (error, stackTrace) {
      debugPrint('Verifying map tiles failed: $error\n$stackTrace');
      _advanceStyle(error.toString());
    }
  }

  Future<void> _verifyVectorTilesWithFallback() async {
    if (_tileValidationRunning || !_styleLoaded || _styleIndex != 0) return;
    _tileValidationRunning = true;
    try {
      await _verifyVectorTile();
      if (mounted) {
        setState(() => _ready = true);
        widget.onFallbackChanged?.call(false);
      }
    } on Exception catch (error, stackTrace) {
      debugPrint('Verifying vector map tiles failed: $error\n$stackTrace');
      _advanceStyle(error.toString());
    } finally {
      _tileValidationRunning = false;
    }
  }

  void _advanceStyle(String error) {
    if (!mounted) return;
    _styleTimer?.cancel();
    widget.onError?.call(error);
    if (_styleIndex + 1 < _styleUris.length) {
      setState(() {
        _styleIndex++;
        _styleLoaded = false;
        _ready = false;
        _style = null;
        _lastStationData = null;
        _lastRouteData = null;
      });
      return;
    }
    setState(() => _finalFailure = true);
    widget.onFallbackChanged?.call(true);
  }

  Future<void> _verifyRasterTile(String template) async {
    await _verifyTile(template);
  }

  Future<void> _verifyVectorTile() async {
    final styleResponse = await http
        .get(Uri.parse(AppMap.vectorStyleUrl))
        .timeout(const Duration(seconds: 1));
    if (styleResponse.statusCode != 200) {
      throw StateError(
        'Vector style check returned HTTP ${styleResponse.statusCode}.',
      );
    }
    final decoded = jsonDecode(utf8.decode(styleResponse.bodyBytes));
    if (decoded is! Map<String, dynamic> ||
        decoded['sources'] is! Map<String, dynamic>) {
      throw const FormatException('Vector style has no valid sources map.');
    }
    final sources = decoded['sources'] as Map<String, dynamic>;
    String? tileTemplate;
    for (final source in sources.values) {
      if (source is! Map<String, dynamic> || source['type'] != 'vector') {
        continue;
      }
      final tiles = source['tiles'];
      if (tiles is List && tiles.isNotEmpty) {
        tileTemplate = tiles.first.toString();
        break;
      }
      final tileJsonUrl = source['url'];
      if (tileJsonUrl is String) {
        final tileJsonResponse = await http
            .get(Uri.parse(tileJsonUrl))
            .timeout(const Duration(seconds: 1));
        if (tileJsonResponse.statusCode != 200) {
          throw StateError(
            'Vector tile metadata returned HTTP '
            '${tileJsonResponse.statusCode}.',
          );
        }
        final tileJson = jsonDecode(utf8.decode(tileJsonResponse.bodyBytes));
        if (tileJson is Map<String, dynamic> &&
            tileJson['tiles'] is List &&
            (tileJson['tiles'] as List).isNotEmpty) {
          tileTemplate = (tileJson['tiles'] as List).first.toString();
          break;
        }
      }
    }
    if (tileTemplate == null) {
      throw const FormatException('Vector style contains no usable tile URL.');
    }
    await _verifyTile(tileTemplate);
  }

  Future<void> _verifyTile(String template) async {
    const zoom = 8;
    final latitude = widget.initialLatitude.clamp(-85.0, 85.0);
    final worldSize = math.pow(2, zoom);
    final x = ((widget.initialLongitude + 180) / 360 * worldSize).floor();
    final latitudeRadians = latitude * math.pi / 180;
    final y =
        ((1 -
                    math.log(
                          math.tan(latitudeRadians) +
                              1 / math.cos(latitudeRadians),
                        ) /
                        math.pi) /
                2 *
                worldSize)
            .floor();
    final url = template
        .replaceAll('{z}', '$zoom')
        .replaceAll('{x}', '$x')
        .replaceAll('{y}', '$y')
        .replaceAll('{r}', '')
        .replaceAll('{ratio}', '')
        .replaceAll('{prefix}', '');
    String? lastError;
    for (var attempt = 0; attempt < 4; attempt++) {
      try {
        final response = await http
            .get(
              Uri.parse(url),
              headers: const {'User-Agent': 'TransitSync/1.0'},
            )
            .timeout(const Duration(seconds: 1));
        if (response.statusCode == 200 && response.bodyBytes.isNotEmpty) {
          return;
        }
        lastError =
            'HTTP ${response.statusCode} (empty body: '
            '${response.bodyBytes.isEmpty})';
      } on Exception catch (error) {
        lastError = error.toString();
      }
      if (attempt < 3) {
        await Future<void>.delayed(const Duration(milliseconds: 150));
      }
    }
    throw StateError('Raster tile $url failed after 4 attempts: $lastError');
  }

  Future<bool> _installSources(StyleController style) async {
    final stationData = _stationGeoJson(widget.stations, _zoom);
    final routeData = _routeGeoJson(widget.routes);
    final approximateLocationLabel = context.l10n.mapApproximateLocationPending;
    try {
      await style.addSource(GeoJsonSource(id: _sourceId, data: stationData));
      await style.addLayer(
        CircleStyleLayer(
          id: 'transitsync-station-circles',
          sourceId: _sourceId,
          paint: {
            'circle-radius': [
              'case',
              [
                '==',
                ['get', 'mode'],
                'user',
              ],
              8,
              [
                '==',
                ['get', 'isCluster'],
                true,
              ],
              15,
              6,
            ],
            'circle-color': [
              'case',
              [
                '==',
                ['get', 'approximate'],
                true,
              ],
              '#F59E0B',
              [
                '==',
                ['get', 'approximate'],
                false,
              ],
              '#2F80ED',
              [
                'match',
                ['get', 'crowdStatus'],
                'good',
                '#2E7D32',
                'warning',
                '#FBC02D',
                'bad',
                '#D32F2F',
                [
                  'match',
                  ['get', 'mode'],
                  'user',
                  '#2F80ED',
                  'metro',
                  '#E53935',
                  'train',
                  '#EF6C00',
                  'monorail',
                  '#7E57C2',
                  'electric_train',
                  '#2E7D32',
                  'brt',
                  '#1976D2',
                  'tram',
                  '#FBC02D',
                  'meeting',
                  '#1A1A1A',
                  AppColors.tealHex,
                ],
              ],
            ],
            'circle-stroke-width': 2,
            'circle-stroke-color': '#F7F3E8',
          },
        ),
      );
      final primaryNameKey = widget.languageCode == 'ar'
          ? 'nameArabic'
          : 'nameLatin';
      final secondaryNameKey = widget.languageCode == 'ar'
          ? 'nameLatin'
          : 'nameArabic';
      await style.addLayer(
        SymbolStyleLayer(
          id: 'transitsync-station-symbols',
          sourceId: _sourceId,
          layout: {
            'text-field': [
              'case',
              [
                '==',
                ['get', 'isCluster'],
                true,
              ],
              ['get', 'label'],
              [
                'case',
                [
                  '==',
                  ['get', 'approximate'],
                  true,
                ],
                [
                  'format',
                  ['get', primaryNameKey],
                  {'font-scale': 1.0},
                  '\n',
                  {},
                  ['get', secondaryNameKey],
                  {'font-scale': 0.75},
                  '\n',
                  {},
                  approximateLocationLabel,
                  {'font-scale': 0.75},
                ],
                [
                  'format',
                  ['get', primaryNameKey],
                  {'font-scale': 1.0},
                  '\n',
                  {},
                  ['get', secondaryNameKey],
                  {'font-scale': 0.75},
                ],
              ],
            ],
            'text-font': [
              'Noto Naskh Arabic',
              'Noto Sans Arabic',
              'Open Sans Regular',
            ],
            'text-size': 12,
            'text-offset': [0, 1.4],
            'text-anchor': 'top',
            'text-allow-overlap': false,
          },
          paint: {
            'text-color': '#111111',
            'text-halo-color': '#FFFFFF',
            'text-halo-width': 1.5,
          },
        ),
      );
      await style.addSource(GeoJsonSource(id: _routeSourceId, data: routeData));
      await style.addLayer(
        LineStyleLayer(
          id: 'transitsync-routes-line',
          sourceId: _routeSourceId,
          paint: {
            'line-color': [
              'match',
              ['get', 'mode'],
              'metro',
              '#E53935',
              'train',
              '#EF6C00',
              'monorail',
              '#7E57C2',
              'electric_train',
              '#2E7D32',
              'brt',
              '#1976D2',
              'tram',
              '#FBC02D',
              AppColors.tealHex,
            ],
            'line-width': 3,
            'line-opacity': 0.85,
          },
        ),
      );
      _lastStationData = stationData;
      _lastRouteData = routeData;
      return true;
    } on Exception catch (error, stackTrace) {
      debugPrint('Adding TransitSync map layers failed: $error\n$stackTrace');
      _advanceStyle('Adding TransitSync map layers failed: $error');
      return false;
    }
  }

  void _onMapEvent(MapEvent event) {
    switch (event) {
      case MapEventClick(:final point):
        widget.onTap?.call(point.lat.toDouble(), point.lng.toDouble());
      case MapEventMoveCamera(:final camera):
        if ((camera.zoom - _zoom).abs() >= 0.5) {
          _zoom = camera.zoom;
          widget.onZoomChanged?.call(camera.zoom);
          _scheduleSourceUpdate();
        }
      default:
        break;
    }
  }

  void _scheduleSourceUpdate() {
    _sourceUpdateTimer?.cancel();
    _sourceUpdateTimer = Timer(const Duration(milliseconds: 500), () {
      final style = _style;
      if (!mounted || style == null) return;
      final stationData = _stationGeoJson(widget.stations, _zoom);
      final routeData = _routeGeoJson(widget.routes);
      if (stationData != _lastStationData) {
        unawaited(
          _updateGeoJsonSource(
            style,
            _sourceId,
            stationData,
            isStationSource: true,
          ),
        );
      }
      if (routeData != _lastRouteData) {
        unawaited(
          _updateGeoJsonSource(
            style,
            _routeSourceId,
            routeData,
            isStationSource: false,
          ),
        );
      }
    });
  }

  Future<void> _updateGeoJsonSource(
    StyleController style,
    String id,
    String data, {
    required bool isStationSource,
  }) async {
    try {
      await style.updateGeoJsonSource(id: id, data: data);
      if (isStationSource) {
        _lastStationData = data;
      } else {
        _lastRouteData = data;
      }
    } on Exception catch (error, stackTrace) {
      debugPrint(
        'Updating TransitSync ${isStationSource ? 'station' : 'route'} '
        'layers failed: $error\n$stackTrace',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!kIsWeb && !Platform.isAndroid) {
      return ColoredBox(
        color: const Color(0xFFD8D2C0),
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
              context.l10n.mapUnavailable,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Color(0xFF111111),
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
      );
    }
    if (_finalFailure) {
      return ColoredBox(
        color: const Color(0xFFD8D2C0),
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
              context.l10n.mapLoadFailure,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Color(0xFF111111),
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
      );
    }
    return Stack(
      fit: StackFit.expand,
      children: [
        MapLibreMap(
          key: ValueKey('$_styleIndex:${widget.retryToken}'),
          options: MapOptions(
            initStyle: _styleUris[_styleIndex],
            initCenter: Position(
              widget.initialLongitude,
              widget.initialLatitude,
            ),
            initZoom: widget.initialZoom,
            minZoom: 3,
            maxZoom: 19,
          ),
          onMapCreated: _onMapCreated,
          onStyleLoaded: _onStyleLoaded,
          onEvent: _onMapEvent,
        ),
        if (!_ready)
          const IgnorePointer(
            child: ColoredBox(
              color: AppColors.mapTilePlaceholder,
              child: Center(child: CircularProgressIndicator()),
            ),
          ),
      ],
    );
  }

  String _stationGeoJson(List<AppMapStation> stations, double zoom) {
    final features = <Map<String, Object?>>[];
    final clusters = widget.clusterStations
        ? _clusterStations(stations, zoom)
        : stations.map((station) => [station]).toList(growable: false);
    for (final cluster in clusters) {
      final first = cluster.first;
      final latitude =
          cluster.map((station) => station.latitude).reduce((a, b) => a + b) /
          cluster.length;
      final longitude =
          cluster.map((station) => station.longitude).reduce((a, b) => a + b) /
          cluster.length;
      final isCluster = cluster.length > 1;
      features.add({
        'type': 'Feature',
        'id': isCluster ? 'cluster-${first.id}' : first.id,
        'properties': {
          'label': isCluster ? '${cluster.length}' : '',
          'mode': first.mode,
          'isCluster': isCluster,
          'point_count': cluster.length,
          'nameArabic': first.nameArabic,
          'nameLatin': first.nameLatin,
          'crowdStatus': isCluster ? null : first.crowdStatus,
          'approximate': isCluster ? null : first.approximate,
        },
        'geometry': {
          'type': 'Point',
          'coordinates': [longitude, latitude],
        },
      });
    }
    return jsonEncode({'type': 'FeatureCollection', 'features': features});
  }

  List<List<AppMapStation>> _clusterStations(
    List<AppMapStation> stations,
    double zoom,
  ) {
    if (zoom >= 14) {
      return [
        for (final station in stations) [station],
      ];
    }
    var clusterSize = 56.0;
    while (true) {
      final worldSize = 256 * math.pow(2, zoom);
      final groups = <String, List<AppMapStation>>{};
      for (final station in stations) {
        if (station.mode == 'user') {
          groups['user:${station.id}'] = [station];
          continue;
        }
        final x = (station.longitude + 180) / 360 * worldSize;
        final latitudeRadians = station.latitude * math.pi / 180;
        final y =
            (1 -
                math.log(
                      math.tan(latitudeRadians) + 1 / math.cos(latitudeRadians),
                    ) /
                    math.pi) /
            2 *
            worldSize;
        final key = '${(x / clusterSize).floor()}:${(y / clusterSize).floor()}';
        groups.putIfAbsent(key, () => []).add(station);
      }
      if (groups.length <= 50) {
        return groups.values.toList(growable: false);
      }
      clusterSize *= 2;
    }
  }

  String _routeGeoJson(List<AppMapRoute> routes) {
    final features = [
      for (final route in routes)
        if (route.coordinates.length > 1)
          {
            'type': 'Feature',
            'properties': {'mode': route.mode},
            'geometry': {
              'type': 'LineString',
              'coordinates': [
                for (final point in route.coordinates) [point[1], point[0]],
              ],
            },
          },
    ];
    return jsonEncode({'type': 'FeatureCollection', 'features': features});
  }
}
