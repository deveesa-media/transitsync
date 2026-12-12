import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'core/localization/app_languages.dart';
import 'core/motion/splash_overlay.dart';
import 'core/utils/context_extensions.dart';
import 'core/widgets/station_name_label.dart';

const _finalAsset = 'assets/data/egypt_transit_FINAL.json';

Future<OfflineTransitData> loadOfflineTransitData() async {
  final contents = await rootBundle.loadString(_finalAsset);
  final decoded = jsonDecode(contents);
  if (decoded is! Map<String, dynamic>) {
    throw const FormatException('FINAL root must be a JSON object.');
  }
  return OfflineTransitData.fromJson(decoded);
}

class OfflineStation {
  const OfflineStation({
    required this.id,
    required this.name,
    required this.governorate,
    required this.latitude,
    required this.longitude,
    required this.isVerified,
  });

  final String id;
  final String name;
  final String governorate;
  final double? latitude;
  final double? longitude;
  final bool isVerified;

  bool get hasVerifiedCoordinates =>
      isVerified && latitude != null && longitude != null;

  String get label => governorate.isEmpty ? name : '$name — $governorate';
}

class OfflineFareLeg {
  const OfflineFareLeg({
    required this.from,
    required this.to,
    required this.firstClassEgp,
    required this.secondClassEgp,
  });

  final OfflineStation from;
  final OfflineStation to;
  final num? firstClassEgp;
  final num? secondClassEgp;
}

class OfflineJourney {
  const OfflineJourney({required this.legs, required this.noDirectTrain});

  final List<OfflineFareLeg> legs;
  final bool noDirectTrain;

  num? get firstClassTotal => _totalFor((leg) => leg.firstClassEgp);

  num? get secondClassTotal => _totalFor((leg) => leg.secondClassEgp);

  num? _totalFor(num? Function(OfflineFareLeg) fareFor) {
    num total = 0;
    for (final leg in legs) {
      final fare = fareFor(leg);
      if (fare == null) return null;
      total += fare;
    }
    return total;
  }
}

class OfflineTransitData {
  OfflineTransitData._({
    required this.journeyStations,
    required this.allStations,
    required this.stationById,
    required this.aliasToId,
    required this.pairs,
  });

  factory OfflineTransitData.fromJson(Map<String, dynamic> root) {
    if (root['enr_fare_matrix'] == null) {
      return OfflineTransitData.fromFinalJson(root);
    }
    final matrix = _object(root['enr_fare_matrix'], 'enr_fare_matrix');
    final stationsById = <String, OfflineStation>{};
    final aliases = <String, String>{};

    void addMatrixStations(Object? rawStations, String where) {
      if (rawStations is! List) {
        throw FormatException('$where must be an array.');
      }
      for (final raw in rawStations) {
        final item = _object(raw, '$where[]');
        final id = _string(item['station_id'], '$where[].station_id');
        final name = _string(item['name_en'], '$where[].name_en');
        final lat = _coordinate(item['lat']);
        final lng = _coordinate(item['lng']);
        final coordinateSource = item['coordinate_source'];
        final coordinateStatus = coordinateSource is Map
            ? coordinateSource['status']
            : null;
        stationsById[id] = OfflineStation(
          id: id,
          name: name,
          governorate: item['governorate'] is String
              ? item['governorate'] as String
              : '',
          latitude: coordinateStatus == 'needs_review' ? null : lat,
          longitude: coordinateStatus == 'needs_review' ? null : lng,
          isVerified:
              lat != null && lng != null && coordinateStatus != 'needs_review',
        );
        aliases[id] = id;
        final rawAliases = item['alias_station_ids'];
        if (rawAliases is List) {
          for (final alias in rawAliases.whereType<String>()) {
            aliases[alias] = id;
          }
        }
      }
    }

    addMatrixStations(matrix['stations'], 'enr_fare_matrix.stations');
    addMatrixStations(
      matrix['external_stations'],
      'enr_fare_matrix.external_stations',
    );

    final modeRoot = _object(root['other_modes'], 'other_modes');
    final allStations = <OfflineStation>[...stationsById.values];
    for (final modeEntry in modeRoot.entries) {
      if (modeEntry.value is! Map) continue;
      final mode = Map<String, dynamic>.from(modeEntry.value as Map);
      for (final key in const [
        'stations',
        'phase2_stations',
        'verified_coordinate_supplements',
      ]) {
        final rawStations = mode[key];
        if (rawStations is! List) continue;
        for (final raw in rawStations) {
          final item = _object(raw, 'other_modes.${modeEntry.key}.$key[]');
          final id = item['station_id'] ?? item['id'];
          final name = item['name_en'];
          if (id is! String) continue;
          final lat = _coordinate(item['lat']);
          final lng = _coordinate(item['lng']);
          final coordinateSource = item['coordinate_source'];
          final coordinateStatus = coordinateSource is Map
              ? coordinateSource['status']
              : null;
          final verified =
              item['status'] != 'TODO_MANUAL' &&
              item['status'] != 'needs_review' &&
              coordinateStatus != 'needs_review' &&
              lat != null &&
              lng != null;
          allStations.add(
            OfflineStation(
              id: id,
              name: name is String && name.trim().isNotEmpty
                  ? name
                  : '${modeEntry.key.toUpperCase()} station — name TODO_MANUAL',
              governorate: item['governorate'] is String
                  ? item['governorate'] as String
                  : '',
              latitude: verified ? lat : null,
              longitude: verified ? lng : null,
              isVerified: verified,
            ),
          );
        }
      }
    }

    final rawPairs = [
      ..._array(matrix['pairs'], 'enr_fare_matrix.pairs'),
      ..._array(matrix['external_pairs'], 'enr_fare_matrix.external_pairs'),
    ];
    final pairs = <String, Map<String, dynamic>>{};
    for (final raw in rawPairs) {
      final pair = _object(raw, 'enr_fare_matrix pair');
      final from = _string(pair['from_station_id'], 'pair.from_station_id');
      final to = _string(pair['to_station_id'], 'pair.to_station_id');
      pairs[_pairKey(from, to)] = pair;
    }

    final journeyStations = List<OfflineStation>.unmodifiable(
      stationsById.values.toList()
        ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase())),
    );
    return OfflineTransitData._(
      journeyStations: journeyStations,
      allStations: List<OfflineStation>.unmodifiable(allStations),
      stationById: Map.unmodifiable(stationsById),
      aliasToId: Map.unmodifiable(aliases),
      pairs: Map.unmodifiable(pairs),
    );
  }

  factory OfflineTransitData.fromFinalJson(Map<String, dynamic> root) {
    final rawStations = root['stations'];
    final rawTrips = root['trips'];
    if (rawStations is! List || rawTrips is! List) {
      throw const FormatException('FINAL requires stations and trips lists.');
    }
    final stationsById = <String, OfflineStation>{};
    final namesToId = <String, String>{};
    for (final raw in rawStations) {
      final item = _object(raw, 'FINAL stations[]');
      final id = _string(item['id'], 'FINAL station id');
      final name = _string(item['name'], 'FINAL station name');
      final lat = _coordinate(item['lat']);
      final lng = _coordinate(item['lng']);
      final station = OfflineStation(
        id: id,
        name: name,
        governorate: '',
        latitude: lat,
        longitude: lng,
        isVerified: lat != null && lng != null,
      );
      if (stationsById.containsKey(id) || namesToId.containsKey(name)) {
        throw const FormatException(
          'FINAL contains duplicate station IDs or names.',
        );
      }
      stationsById[id] = station;
      namesToId[name] = id;
    }
    final pairs = <String, Map<String, dynamic>>{};
    for (final raw in rawTrips) {
      final trip = _object(raw, 'FINAL trips[]');
      final fromName = _string(trip['from'], 'trip.from');
      final toName = _string(trip['to'], 'trip.to');
      final fromId = namesToId[fromName];
      final toId = namesToId[toName];
      if (fromId == null || toId == null || fromId == toId) {
        throw const FormatException(
          'FINAL trip has an unknown station endpoint.',
        );
      }
      final rawFares = trip['fares'];
      if (rawFares is! List) {
        throw const FormatException('FINAL trip fares must be a list.');
      }
      num? firstClass;
      num? secondClass;
      for (final rawFare in rawFares) {
        final fare = _object(rawFare, 'FINAL trip fares[]');
        final price = fare['price'];
        final fareClass = fare['class'];
        if (price is! num || fareClass is! String) {
          throw const FormatException('FINAL trip fare is invalid.');
        }
        if (fareClass.toUpperCase().contains('1')) firstClass = price;
        if (fareClass.toUpperCase().contains('2')) secondClass = price;
      }
      pairs[_pairKey(fromId, toId)] = {
        'price_first': firstClass,
        'price_second': secondClass,
      };
    }
    final journeyStations = List<OfflineStation>.unmodifiable(
      stationsById.values.toList()
        ..sort((first, second) => first.name.compareTo(second.name)),
    );
    return OfflineTransitData._(
      journeyStations: journeyStations,
      allStations: journeyStations,
      stationById: Map.unmodifiable(stationsById),
      aliasToId: Map.unmodifiable({for (final id in stationsById.keys) id: id}),
      pairs: Map.unmodifiable(pairs),
    );
  }

  final List<OfflineStation> journeyStations;
  final List<OfflineStation> allStations;
  final Map<String, OfflineStation> stationById;
  final Map<String, String> aliasToId;
  final Map<String, Map<String, dynamic>> pairs;

  List<OfflineStation> get verifiedMapStations {
    final stationsById = <String, OfflineStation>{};
    for (final station in allStations) {
      if (station.hasVerifiedCoordinates) {
        stationsById.putIfAbsent(station.id, () => station);
      }
    }
    return stationsById.values.toList(growable: false);
  }

  List<OfflineStation> get stationsWithoutVerifiedCoordinates =>
      allStations.where((station) => !station.hasVerifiedCoordinates).toList();

  OfflineStation? stationNamed(String name) {
    for (final station in journeyStations) {
      if (station.name.toLowerCase() == name.toLowerCase()) return station;
    }
    return null;
  }

  OfflineJourney? journey(String fromId, String toId) {
    final from = _station(fromId);
    final to = _station(toId);
    if (from == null || to == null || from.id == to.id) return null;

    final pair = _pair(from.id, to.id);
    if (pair == null) return null;
    final noDirect = pair['no_direct_train'] == true;
    if (!noDirect) {
      return OfflineJourney(
        legs: [_fareLeg(from, to, pair)],
        noDirectTrain: false,
      );
    }

    final viaId = pair['via_station_id'];
    if (viaId is! String) return null;
    final via = _station(viaId);
    if (via == null) return null;
    final first = _pair(from.id, via.id);
    final second = _pair(via.id, to.id);
    if (first == null || second == null) return null;
    return OfflineJourney(
      legs: [_fareLeg(from, via, first), _fareLeg(via, to, second)],
      noDirectTrain: true,
    );
  }

  OfflineStation? _station(String id) {
    final canonicalId = aliasToId[id] ?? id;
    return stationById[canonicalId];
  }

  Map<String, dynamic>? _pair(String fromId, String toId) =>
      pairs[_pairKey(fromId, toId)] ?? pairs[_pairKey(toId, fromId)];

  OfflineFareLeg _fareLeg(
    OfflineStation from,
    OfflineStation to,
    Map<String, dynamic> pair,
  ) => OfflineFareLeg(
    from: from,
    to: to,
    firstClassEgp: _number(pair['price_first']),
    secondClassEgp: _number(pair['price_second']),
  );
}

class OfflineSubmissionApp extends StatelessWidget {
  const OfflineSubmissionApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    onGenerateTitle: (context) => context.l10n.appName,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: appSupportedLocales,
    builder: (context, child) => TickerMode(
      enabled: true,
      child: SplashOverlay(child: child ?? const SizedBox.shrink()),
    ),
    theme: ThemeData(
      colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xff087e8b)),
      useMaterial3: true,
    ),
    home: const OfflineHomeScreen(),
  );
}

class OfflineHomeScreen extends StatefulWidget {
  const OfflineHomeScreen({super.key});

  @override
  State<OfflineHomeScreen> createState() => _OfflineHomeScreenState();
}

class _OfflineHomeScreenState extends State<OfflineHomeScreen> {
  late final Future<OfflineTransitData> _data = loadOfflineTransitData();
  String? _fromId;
  String? _toId;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(context.l10n.appName),
      actions: [
        IconButton(
          tooltip: context.l10n.navigationMap,
          onPressed: () async {
            final data = await _data;
            if (!context.mounted) return;
            await Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => OfflineMapScreen(data: data),
              ),
            );
          },
          icon: const Icon(Icons.map_outlined),
        ),
      ],
    ),
    body: FutureBuilder<OfflineTransitData>(
      future: _data,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const _LoadError();
        }
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final data = snapshot.data!;
        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: ListView(
              padding: const EdgeInsets.all(24),
              children: [
                Text(
                  context.l10n.offlinePlanTrainJourney,
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 8),
                Text(context.l10n.offlineBundledDataDescription),
                const SizedBox(height: 24),
                DropdownButtonFormField<String>(
                  initialValue: _fromId,
                  decoration: InputDecoration(
                    labelText: context.l10n.fromLabel,
                    border: const OutlineInputBorder(),
                  ),
                  items: data.journeyStations
                      .where(
                        (station) => stationDisplayName(
                          context,
                          station.name,
                        ).isNotEmpty,
                      )
                      .map(
                        (station) => DropdownMenuItem(
                          value: station.id,
                          child: Text(
                            stationDisplayName(context, station.name),
                          ),
                        ),
                      )
                      .toList(),
                  onChanged: (value) => setState(() => _fromId = value),
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  initialValue: _toId,
                  decoration: InputDecoration(
                    labelText: context.l10n.toLabel,
                    border: const OutlineInputBorder(),
                  ),
                  items: data.journeyStations
                      .where(
                        (station) => stationDisplayName(
                          context,
                          station.name,
                        ).isNotEmpty,
                      )
                      .map(
                        (station) => DropdownMenuItem(
                          value: station.id,
                          child: Text(
                            stationDisplayName(context, station.name),
                          ),
                        ),
                      )
                      .toList(),
                  onChanged: (value) => setState(() => _toId = value),
                ),
                const SizedBox(height: 20),
                FilledButton.icon(
                  onPressed: _fromId == null || _toId == null
                      ? null
                      : () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => OfflineResultScreen(
                              data: data,
                              fromId: _fromId!,
                              toId: _toId!,
                            ),
                          ),
                        ),
                  icon: const Icon(Icons.search),
                  label: Text(context.l10n.startJourney),
                ),
              ],
            ),
          ),
        );
      },
    ),
  );
}

class OfflineResultScreen extends StatelessWidget {
  const OfflineResultScreen({
    super.key,
    required this.data,
    required this.fromId,
    required this.toId,
  });

  final OfflineTransitData data;
  final String fromId;
  final String toId;

  @override
  Widget build(BuildContext context) {
    final journey = data.journey(fromId, toId);
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.resultsTitle)),
      body: journey == null
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(context.l10n.journeyNoRoute),
              ),
            )
          : ListView(
              padding: const EdgeInsets.all(24),
              children: [
                if (journey.noDirectTrain)
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Text(
                        context.l10n.noDirectTrainRoute,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                for (var index = 0; index < journey.legs.length; index++)
                  _FareLegCard(index: index + 1, leg: journey.legs[index]),
                const SizedBox(height: 16),
                Card(
                  color: Theme.of(context).colorScheme.surfaceContainerHighest,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          context.l10n.offlineTotalLabel,
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          context.l10n.journeyFareFirstTotal(
                            _fareText(context, journey.firstClassTotal),
                          ),
                        ),
                        Text(
                          context.l10n.journeyFareSecondTotal(
                            _fareText(context, journey.secondClassTotal),
                          ),
                        ),
                        if (journey.firstClassTotal == null ||
                            journey.secondClassTotal == null) ...[
                          const SizedBox(height: 8),
                          Text(context.l10n.journeyFareGuidanceOnly),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}

class _FareLegCard extends StatelessWidget {
  const _FareLegCard({required this.index, required this.leg});

  final int index;
  final OfflineFareLeg leg;

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            context.l10n.offlineLegLabel(index),
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          Text(
            '${stationDisplayName(context, leg.from.name)} → '
            '${stationDisplayName(context, leg.to.name)}',
          ),
          const SizedBox(height: 8),
          Text(
            context.l10n.journeyFareFirstClass(
              _fareText(context, leg.firstClassEgp),
            ),
          ),
          Text(
            context.l10n.journeyFareSecondClass(
              _fareText(context, leg.secondClassEgp),
            ),
          ),
        ],
      ),
    ),
  );
}

String _fareText(BuildContext context, num? fare) => fare == null
    ? context.l10n.transportCompareNoFare
    : '$fare ${context.l10n.currencyEgpShort}';

class OfflineMapScreen extends StatelessWidget {
  const OfflineMapScreen({super.key, required this.data});

  final OfflineTransitData data;

  @override
  Widget build(BuildContext context) {
    final located = data.verifiedMapStations
        .where(
          (station) => stationDisplayName(context, station.name).isNotEmpty,
        )
        .toList(growable: false);
    final unlocated = data.stationsWithoutVerifiedCoordinates
        .where(
          (station) => stationDisplayName(context, station.name).isNotEmpty,
        )
        .toList(growable: false);
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.offlineVerifiedStationLocations)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            context.l10n.offlineCoordinatePlotSummary(located.length),
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 320,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(12),
              ),
              child: CustomPaint(
                painter: _StationPlotPainter(located),
                child: const SizedBox.expand(),
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            context.l10n.offlineVerifiedCoordinatesCount(located.length),
            style: Theme.of(context).textTheme.titleMedium,
          ),
          for (final station in located)
            ListTile(
              dense: true,
              leading: const Icon(Icons.location_on_outlined),
              title: Text(stationDisplayName(context, station.name)),
              subtitle: Text(
                '${station.latitude!.toStringAsFixed(5)}, '
                '${station.longitude!.toStringAsFixed(5)}',
              ),
            ),
          const Divider(),
          Text(
            context.l10n.offlineMissingCoordinatesCount(unlocated.length),
            style: Theme.of(context).textTheme.titleMedium,
          ),
          for (final station in unlocated)
            ListTile(
              dense: true,
              title: Text(stationDisplayName(context, station.name)),
              subtitle: Text(context.l10n.offlineLocationPending),
            ),
        ],
      ),
    );
  }
}

class _StationPlotPainter extends CustomPainter {
  const _StationPlotPainter(this.stations);

  final List<OfflineStation> stations;

  @override
  void paint(Canvas canvas, Size size) {
    final grid = Paint()
      ..color = const Color(0x22000000)
      ..strokeWidth = 1;
    for (var index = 1; index < 5; index++) {
      final x = size.width * index / 5;
      final y = size.height * index / 5;
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), grid);
      canvas.drawLine(Offset(0, y), Offset(size.width, y), grid);
    }
    final marker = Paint()..color = const Color(0xff087e8b);
    for (final station in stations) {
      final latitude = station.latitude!;
      final longitude = station.longitude!;
      if (latitude < 22 || latitude > 32 || longitude < 25 || longitude > 36) {
        continue;
      }
      final point = Offset(
        (longitude - 25) / 11 * size.width,
        (32 - latitude) / 10 * size.height,
      );
      canvas.drawCircle(point, 3.5, marker);
    }
  }

  @override
  bool shouldRepaint(covariant _StationPlotPainter oldDelegate) =>
      oldDelegate.stations != stations;
}

class OfflineDemoApp extends StatelessWidget {
  const OfflineDemoApp({super.key, this.data});

  final Future<OfflineTransitData>? data;

  @override
  Widget build(BuildContext context) => MaterialApp(
    onGenerateTitle: (context) => context.l10n.appName,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: appSupportedLocales,
    theme: ThemeData(
      colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xff087e8b)),
      useMaterial3: true,
    ),
    home: OfflineDemoScreen(data: data ?? loadOfflineTransitData()),
  );
}

class OfflineDemoScreen extends StatefulWidget {
  const OfflineDemoScreen({super.key, required this.data});

  final Future<OfflineTransitData> data;

  @override
  State<OfflineDemoScreen> createState() => _OfflineDemoScreenState();
}

class _OfflineDemoScreenState extends State<OfflineDemoScreen> {
  OfflineJourney? _journey;
  OfflineStation? _minya;
  OfflineStation? _alexandria;
  Object? _error;

  Future<void> _showDemo() async {
    try {
      final data = await widget.data;
      final minya = data.stationNamed('Minya');
      final alexandria = data.stationNamed('Masr Station (Alexandria)');
      if (minya == null || alexandria == null) {
        throw StateError(
          'The Minya or Alexandria station is not in the master.',
        );
      }
      final journey = data.journey(minya.id, alexandria.id);
      if (journey == null) {
        throw StateError('The master has no Minya–Alexandria fare record.');
      }
      if (!mounted) return;
      setState(() {
        _minya = minya;
        _alexandria = alexandria;
        _journey = journey;
        _error = null;
      });
    } on Object catch (error) {
      if (!mounted) return;
      setState(() => _error = error);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(context.l10n.offlineDemoTitle)),
    body: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560),
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.all(24),
          children: [
            FilledButton(
              onPressed: _showDemo,
              child: Text(context.l10n.offlineDemoButton),
            ),
            if (_error != null) ...[
              const SizedBox(height: 16),
              Text(context.l10n.offlineDemoLoadError(context.l10n.errorBody)),
            ],
            if (_journey != null) ...[
              const SizedBox(height: 20),
              Text(
                context.l10n.noDirectTrainRoute,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 12),
              for (var index = 0; index < _journey!.legs.length; index++)
                _FareLegCard(index: index + 1, leg: _journey!.legs[index]),
              const SizedBox(height: 12),
              Text(
                context.l10n.offlineDemoTotalRoute,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              Text(context.l10n.journeyFareFirstTotalUnknown),
              if (_minya != null && _alexandria != null)
                Text(
                  '${stationDisplayName(context, _minya!.name)} → '
                  '${stationDisplayName(context, _alexandria!.name)}',
                ),
            ],
          ],
        ),
      ),
    ),
  );
}

class _LoadError extends StatelessWidget {
  const _LoadError();

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Text(context.l10n.errorBody),
    ),
  );
}

Map<String, dynamic> _object(Object? value, String where) {
  if (value is Map<String, dynamic>) return value;
  if (value is Map) return Map<String, dynamic>.from(value);
  throw FormatException('$where must be an object.');
}

List<Object?> _array(Object? value, String where) {
  if (value is List) return value;
  throw FormatException('$where must be an array.');
}

String _string(Object? value, String where) {
  if (value is String && value.isNotEmpty) return value;
  throw FormatException('$where must be a non-empty string.');
}

num? _number(Object? value) => value is num ? value : null;

double? _coordinate(Object? value) => value is num ? value.toDouble() : null;

String _pairKey(String fromId, String toId) => '$fromId|$toId';
