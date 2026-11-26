import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';

import '../../core/motion/motion_icon_switcher.dart';
import '../../core/models/transit_data.dart';
import '../../core/providers/connectivity_provider.dart';
import '../../core/providers/local_transit_provider.dart';
import '../../core/providers/settings_provider.dart';
import '../../core/providers/transit_data_provider.dart';
import '../../core/services/meeting_point_service.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/utils/context_extensions.dart';
import '../../core/widgets/async_view.dart';
import '../../core/widgets/station_name_label.dart';
import '../../core/widgets/transit_app_bar.dart';

class MapScreen extends ConsumerStatefulWidget {
  const MapScreen({
    super.key,
    this.selectLocation = false,
    this.focusStationId,
    this.meetingPoint,
  });

  final bool selectLocation;
  final String? focusStationId;
  final MeetingPointMapData? meetingPoint;

  @override
  ConsumerState<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends ConsumerState<MapScreen> {
  static const _tileFailureThreshold = 3;

  String? _region;
  double _zoom = 12;
  int _tileFailureCount = 0;
  int _tileRetryGeneration = 0;
  bool _tilesUnavailable = false;
  final Set<TransportType> _selectedTypes = {
    TransportType.metro,
    TransportType.train,
    TransportType.tram,
  };

  void _onTileError(TileImage tile, Object error, StackTrace? stackTrace) {
    if (!mounted || _tilesUnavailable) return;
    _tileFailureCount++;
    if (_tileFailureCount >= _tileFailureThreshold) {
      setState(() => _tilesUnavailable = true);
    }
  }

  void _retryTiles() {
    setState(() {
      _tileFailureCount = 0;
      _tilesUnavailable = false;
      _tileRetryGeneration++;
    });
  }

  List<TransitStation> _markersForZoom(List<TransitStation> stations) {
    final limit = _zoom < 6
        ? 80
        : _zoom < 8
        ? 160
        : _zoom < 10
        ? 320
        : _zoom < 12
        ? 600
        : stations.length;
    if (stations.length <= limit) return stations;

    final stride = (stations.length / limit).ceil();
    final sampled = [
      for (var index = 0; index < stations.length; index += stride)
        stations[index],
    ];
    final focused = stations
        .where((station) => station.id == widget.focusStationId)
        .firstOrNull;
    if (focused != null &&
        !sampled.any((station) => station.id == focused.id)) {
      sampled.add(focused);
    }
    return sampled;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: TransitAppBar(
        title: Text(l10n.mapTitle),
        actions: [
          IconButton(
            tooltip: l10n.nearestStationButton,
            onPressed: () => unawaited(context.push('/nearby')),
            icon: const Icon(Icons.near_me_outlined),
          ),
        ],
      ),
      body: SafeArea(
        child: AsyncView<TransitDataset>(
          value: ref.watch(transitDatasetProvider),
          onRetry: () => ref.invalidate(transitDatasetProvider),
          builder: (dataset) => _buildMap(
            context,
            dataset,
            isOffline: ref
                .watch(connectivityProvider)
                .when(
                  data: (isOnline) => !isOnline,
                  loading: () => false,
                  error: (error, stackTrace) => false,
                ),
          ),
        ),
      ),
    );
  }

  Widget _buildMap(
    BuildContext context,
    TransitDataset dataset, {
    required bool isOffline,
  }) {
    final l10n = context.l10n;
    final regions =
        dataset.stations
            .map((station) => '${station.country}|${station.city}')
            .toSet()
            .toList()
          ..sort();
    if (regions.isEmpty) {
      return Center(child: Text(l10n.mapNoStations));
    }
    final defaultRegion = regions.firstWhere(
      (region) => region.startsWith('EG|'),
      orElse: () => regions.first,
    );
    final savedRegion = ref.read(preferencesServiceProvider).lastMapRegion;
    final focusCandidate = dataset.stations
        .where((station) => station.id == widget.focusStationId)
        .firstOrNull;
    final focusRegion = focusCandidate == null
        ? null
        : '${focusCandidate.country}|${focusCandidate.city}';
    final region = regions.contains(_region)
        ? _region!
        : focusRegion != null && regions.contains(focusRegion)
        ? focusRegion
        : savedRegion != null && regions.contains(savedRegion)
        ? savedRegion
        : defaultRegion;
    final parts = region.split('|');
    final country = parts.first;
    final city = parts.skip(1).join('|');
    final stationCounts = <String, int>{
      for (final item in regions)
        item: dataset.stations
            .where(
              (station) =>
                  station.country == item.split('|').first &&
                  station.city == item.split('|').skip(1).join('|'),
            )
            .length,
    };
    final regionStations = dataset.stations
        .where((station) => station.country == country && station.city == city)
        .toList();
    final visibleStations = regionStations
        .where(
          (station) =>
              station.types.any(_selectedTypes.contains) ||
              station.id == widget.focusStationId,
        )
        .toList();
    final cityLineRoutes = dataset.lines
        .where(
          (line) =>
              line.country == country &&
              line.city == city &&
              line.shape != null,
        )
        .toList();
    final visibleLines = cityLineRoutes
        .where((line) => _selectedTypes.contains(line.transportType))
        .toList();
    final focusedStation = regionStations
        .where((station) => station.id == widget.focusStationId)
        .firstOrNull;
    final centerStation = focusedStation ?? regionStations.first;
    final center = LatLng(centerStation.lat, centerStation.lng);
    final cameraStations = visibleStations.isEmpty
        ? regionStations
        : visibleStations;
    final markerStations = _markersForZoom(visibleStations);
    final modeTypes = <TransportType>{
      for (final station in regionStations) ...station.types,
    }.toList()..sort((a, b) => a.index.compareTo(b.index));

    return Column(
      children: [
        if (widget.selectLocation)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
            child: Text(
              l10n.manualLocationHint,
              style: context.text.bodyMedium,
              textAlign: TextAlign.center,
            ),
          ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
          child: DropdownButtonFormField<String>(
            initialValue: region,
            decoration: InputDecoration(
              labelText: l10n.mapRegion,
              border: const OutlineInputBorder(),
              isDense: true,
            ),
            items: regions.map((item) {
              final cityName = item.split('|').skip(1).join('|');
              final count = stationCounts[item] ?? 0;
              return DropdownMenuItem(
                value: item,
                child: SizedBox(
                  width: 240,
                  child: Text(
                    '$cityName · ${l10n.mapStationCount(count)}'
                    '${count < 20 ? ' · ${l10n.mapLimitedCoverage}' : ''}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              );
            }).toList(),
            onChanged: (value) async {
              if (value == null) return;
              setState(() {
                _region = value;
                final selectedRegion = value.split('|');
                final availableTypes = dataset.stations
                    .where(
                      (station) =>
                          station.country == selectedRegion.first &&
                          station.city == selectedRegion.skip(1).join('|'),
                    )
                    .expand((station) => station.types)
                    .toSet();
                if (!_selectedTypes.any(availableTypes.contains)) {
                  _selectedTypes
                    ..clear()
                    ..addAll(availableTypes);
                }
              });
              await ref
                  .read(preferencesServiceProvider)
                  .setLastMapRegion(value);
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: Text(l10n.mapModes, style: context.text.titleSmall),
          ),
        ),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Row(
            children: [
              for (final type in modeTypes)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: FilterChip(
                    label: Text(_modeLabel(l10n, type)),
                    selected: _selectedTypes.contains(type),
                    onSelected: (selected) => setState(() {
                      if (selected) {
                        _selectedTypes.add(type);
                      } else {
                        _selectedTypes.remove(type);
                      }
                    }),
                  ),
                ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  '${l10n.mapStationCount(visibleStations.length)} · '
                  '${cityLineRoutes.isEmpty ? l10n.mapNoLineRoutes : l10n.mapLineCount(visibleLines.length)}',
                  style: context.text.bodySmall,
                ),
              ),
              Text(
                l10n.mapOsmAttribution,
                style: context.text.bodySmall,
                textAlign: TextAlign.end,
              ),
            ],
          ),
        ),
        if (visibleLines.isNotEmpty)
          SizedBox(
            height: 48,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              children: [
                for (final line in visibleLines)
                  Consumer(
                    builder: (context, ref, _) {
                      final isFavorite = ref
                          .watch(favoritesProvider)
                          .lineIds
                          .contains(line.id);
                      return Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: ActionChip(
                          avatar: MotionIconSwitcher(
                            icon: isFavorite ? Icons.star : Icons.star_border,
                            state: isFavorite,
                            size: 18,
                          ),
                          label: Text(line.name(context.langCode)),
                          onPressed: () => ref
                              .read(favoritesProvider.notifier)
                              .toggleLine(line.id),
                        ),
                      );
                    },
                  ),
              ],
            ),
          ),
        Expanded(
          child: Stack(
            children: [
              FlutterMap(
                key: ValueKey(region),
                options: MapOptions(
                  initialCenter: center,
                  initialZoom: widget.meetingPoint != null
                      ? 12
                      : focusedStation == null
                      ? 12
                      : 16,
                  backgroundColor: context.colors.surfaceContainerHighest,
                  initialCameraFit: widget.meetingPoint != null
                      ? CameraFit.coordinates(
                          coordinates: [
                            widget.meetingPoint!.firstLocation,
                            widget.meetingPoint!.secondLocation,
                            LatLng(
                              widget.meetingPoint!.suggestion.station.latitude,
                              widget.meetingPoint!.suggestion.station.longitude,
                            ),
                          ],
                          padding: const EdgeInsets.all(48),
                          maxZoom: 15,
                        )
                      : focusedStation == null
                      ? CameraFit.coordinates(
                          coordinates: [
                            for (final station in cameraStations)
                              LatLng(station.lat, station.lng),
                          ],
                          padding: const EdgeInsets.all(32),
                          maxZoom: 15,
                        )
                      : null,
                  minZoom: 3,
                  maxZoom: 19,
                  onPositionChanged: (camera, _) {
                    if ((camera.zoom - _zoom).abs() >= 0.5) {
                      setState(() => _zoom = camera.zoom);
                    }
                  },
                  onTap: widget.selectLocation
                      ? (tapPosition, point) => context.pop(point)
                      : null,
                ),
                children: [
                  if (!isOffline && !_tilesUnavailable)
                    TileLayer(
                      key: ValueKey(_tileRetryGeneration),
                      urlTemplate:
                          'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                      userAgentPackageName: 'com.transitsync.app',
                      errorTileCallback: _onTileError,
                      tileBuilder:
                          Theme.of(context).brightness == Brightness.dark
                          ? darkModeTileBuilder
                          : null,
                    ),
                  PolylineLayer(
                    polylines: [
                      for (final line in visibleLines)
                        Polyline(
                          points: [
                            for (final point in line.shape!)
                              LatLng(point[0], point[1]),
                          ],
                          color: _lineColor(context, line.transportType),
                          strokeWidth: 4,
                        ),
                    ],
                  ),
                  MarkerLayer(
                    markers: [
                      for (final station in markerStations)
                        Marker(
                          point: LatLng(station.lat, station.lng),
                          width: 30,
                          height: 36,
                          child: Tooltip(
                            message:
                                station.nameAr.isEmpty &&
                                    context.langCode == 'ar' &&
                                    isUsableStationName(
                                      station.name(context.langCode),
                                    )
                                ? '${stationDisplayName(context, station.name(context.langCode))} · '
                                      '${l10n.stationEnglishOnly}'
                                : stationDisplayName(
                                    context,
                                    station.name(context.langCode),
                                  ),
                            child: GestureDetector(
                              onTap: () => _showStation(context, station),
                              child: Icon(
                                Icons.location_on,
                                color: _sourceColor(context, station.source),
                                size: 30,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                  if (widget.meetingPoint case final meetingPoint?)
                    MarkerLayer(
                      markers: [
                        Marker(
                          point: meetingPoint.firstLocation,
                          width: 42,
                          height: 48,
                          child: Tooltip(
                            message: l10n.meetingPointMapFirst,
                            child: Icon(
                              Icons.looks_one,
                              color: context.colors.secondary,
                              size: 40,
                            ),
                          ),
                        ),
                        Marker(
                          point: meetingPoint.secondLocation,
                          width: 42,
                          height: 48,
                          child: Tooltip(
                            message: l10n.meetingPointMapSecond,
                            child: Icon(
                              Icons.looks_two,
                              color: context.colors.tertiary,
                              size: 40,
                            ),
                          ),
                        ),
                        Marker(
                          point: LatLng(
                            meetingPoint.suggestion.station.latitude,
                            meetingPoint.suggestion.station.longitude,
                          ),
                          width: 42,
                          height: 48,
                          child: Tooltip(
                            message: l10n.meetingPointMapStation,
                            child: Icon(
                              Icons.push_pin,
                              color: context.colors.primary,
                              size: 40,
                            ),
                          ),
                        ),
                      ],
                    ),
                  const RichAttributionWidget(
                    attributions: [
                      TextSourceAttribution('© OpenStreetMap contributors'),
                    ],
                  ),
                ],
              ),
              if (isOffline || _tilesUnavailable || visibleStations.isEmpty)
                PositionedDirectional(
                  top: AppSpacing.sm,
                  start: AppSpacing.sm,
                  end: AppSpacing.sm,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (isOffline || _tilesUnavailable)
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.sm,
                              vertical: AppSpacing.xs,
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.layers_outlined,
                                  color: context.colors.onSurfaceVariant,
                                  size: 18,
                                ),
                                const SizedBox(width: AppSpacing.xs),
                                Expanded(
                                  child: Text(
                                    isOffline
                                        ? l10n.mapTilesUnavailable
                                        : l10n.mapTilesError,
                                    style: context.text.bodySmall,
                                  ),
                                ),
                                if (!isOffline)
                                  TextButton(
                                    onPressed: _retryTiles,
                                    child: Text(l10n.retry),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      if (visibleStations.isEmpty) ...[
                        if (isOffline || _tilesUnavailable)
                          const SizedBox(height: AppSpacing.xs),
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.all(AppSpacing.sm),
                            child: Text(
                              l10n.mapNoStations,
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              const PositionedDirectional(
                bottom: 12,
                start: 12,
                child: _SourceLegend(),
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _showStation(BuildContext context, TransitStation station) {
    final l10n = context.l10n;
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              StationNameLabel(
                name: station.name(context.langCode),
                englishOnly: context.langCode == 'ar' && station.nameAr.isEmpty,
                style: context.text.titleLarge,
              ),
              const SizedBox(height: 8),
              Text('${station.city}, ${station.country}'),
              const SizedBox(height: 8),
              Text(
                station.types.map((type) => _modeLabel(l10n, type)).join(' · '),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Chip(
                    label: Text(_sourceLabel(l10n, station.source)),
                    avatar: Icon(
                      Icons.circle,
                      size: 12,
                      color: _sourceColor(context, station.source),
                    ),
                  ),
                  Consumer(
                    builder: (context, ref, _) {
                      final isFavorite = ref
                          .watch(favoritesProvider)
                          .stationIds
                          .contains(station.id);
                      return IconButton.filledTonal(
                        tooltip: context.l10n.favoritesTitle,
                        onPressed: () => ref
                            .read(favoritesProvider.notifier)
                            .toggleStation(station.id),
                        icon: MotionIconSwitcher(
                          icon: isFavorite ? Icons.star : Icons.star_border,
                          state: isFavorite,
                        ),
                      );
                    },
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SourceLegend extends StatelessWidget {
  const _SourceLegend();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            _legendItem(
              context,
              _sourceColor(context, DataSource.official),
              _sourceLabel(l10n, DataSource.official),
            ),
            _legendItem(
              context,
              _sourceColor(context, DataSource.osm),
              _sourceLabel(l10n, DataSource.osm),
            ),
            _legendItem(
              context,
              _sourceColor(context, DataSource.openData),
              _sourceLabel(l10n, DataSource.openData),
            ),
          ],
        ),
      ),
    );
  }

  Widget _legendItem(BuildContext context, Color color, String label) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(Icons.circle, size: 10, color: color),
      const SizedBox(width: 6),
      Text(label, style: context.text.bodySmall),
    ],
  );
}

String _modeLabel(AppLocalizations l10n, TransportType type) => switch (type) {
  TransportType.metro => l10n.modeMetro,
  TransportType.train => l10n.modeTrain,
  TransportType.tram => l10n.modeTram,
  TransportType.bus => l10n.modeBus,
  TransportType.microbus => l10n.modeMicrobus,
  TransportType.ferry => l10n.modeFerry,
};

String _sourceLabel(AppLocalizations l10n, DataSource source) =>
    switch (source) {
      DataSource.official => l10n.mapSourceOfficial,
      DataSource.openData => l10n.mapSourceOpenData,
      DataSource.osm => l10n.mapSourceOsm,
    };

Color _sourceColor(BuildContext context, DataSource source) => switch (source) {
  DataSource.official => context.colors.primary,
  DataSource.openData => context.colors.secondary,
  DataSource.osm => context.colors.tertiary,
};

Color _lineColor(BuildContext context, TransportType type) => switch (type) {
  TransportType.metro => context.colors.primary,
  TransportType.train => context.colors.secondary,
  TransportType.tram => context.colors.tertiary,
  TransportType.bus => context.colors.secondary,
  TransportType.microbus => context.colors.primary,
  TransportType.ferry => context.colors.onSurfaceVariant,
};
