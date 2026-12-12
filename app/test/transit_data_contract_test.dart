import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:app/core/data/json_transit_repository.dart';
import 'package:app/core/data/ai_results_repository.dart';
import 'package:app/core/models/ai_results.dart';
import 'package:app/core/models/transit_data.dart';
import 'package:app/core/models/trip.dart';
import 'package:app/core/services/api_service.dart';
import 'package:app/core/services/transparency_service.dart';
import 'package:app/core/widgets/station_name_label.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

double _distanceMeters(
  double firstLat,
  double firstLng,
  double secondLat,
  double secondLng,
) {
  const earthRadiusMeters = 6371000.0;
  double radians(double degrees) => degrees * math.pi / 180;
  final latitude1 = radians(firstLat);
  final latitude2 = radians(secondLat);
  final deltaLatitude = latitude2 - latitude1;
  final deltaLongitude = radians(secondLng - firstLng);
  final haversine =
      math.pow(math.sin(deltaLatitude / 2), 2) +
      math.cos(latitude1) *
          math.cos(latitude2) *
          math.pow(math.sin(deltaLongitude / 2), 2);
  return 2 * earthRadiusMeters * math.asin(math.sqrt(haversine));
}

final _arabicStationName = RegExp(
  r'^[\u0621-\u064A\u064B-\u065F\u0670\u0671\u0640\s(),،.\-]+$',
);

String _stationNameKey(TransitStation station) {
  final punctuation = RegExp(r'[\p{P}\p{Z}\p{M}]', unicode: true);
  final name = station.nameAr
      .toLowerCase()
      .replaceAll(punctuation, '')
      .replaceAll('\u0640', '')
      .replaceAll(RegExp(r'[أإآ]'), 'ا')
      .replaceAll('ى', 'ي');
  final governorate = station.governorate.toLowerCase().replaceAll(
    punctuation,
    '',
  );
  return '${station.country}|$governorate|$name';
}

List<String> _duplicateStationNameKeys(Iterable<TransitStation> stations) {
  final groups = <String, List<TransitStation>>{};
  for (final station in stations) {
    groups.putIfAbsent(_stationNameKey(station), () => []).add(station);
  }
  final duplicates = <String>[];
  for (final entry in groups.entries) {
    for (var firstIndex = 0; firstIndex < entry.value.length; firstIndex++) {
      for (
        var secondIndex = firstIndex + 1;
        secondIndex < entry.value.length;
        secondIndex++
      ) {
        final first = entry.value[firstIndex];
        final second = entry.value[secondIndex];
        if (first.types.any(second.types.contains) &&
            _distanceMeters(first.lat, first.lng, second.lat, second.lng) <
                50) {
          duplicates.add('${entry.key}: ${first.id}, ${second.id}');
        }
      }
    }
  }
  return duplicates;
}

/// Checks `assets/data/transit_data.json` against DATA_CONTRACT.md.
/// If this test fails, the file must NOT be sent to the backend.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final file = File('assets/data/transit_data.json');
  late String body;
  late Map<String, dynamic> raw;
  late TransitDataset dataset;
  late String finalBody;
  late Map<String, dynamic> finalRaw;

  setUpAll(() {
    body = file.readAsStringSync();
    raw = jsonDecode(body) as Map<String, dynamic>;
    dataset = TransitDataset.fromJson(raw);
    finalBody = File(ApiConfig.assetPath).readAsStringSync();
    finalRaw = jsonDecode(finalBody) as Map<String, dynamic>;
  });

  test('transit_data.json contains the declared station and line arrays', () {
    final stations = raw['stations'] as List<dynamic>;
    expect(dataset.stations, hasLength(816));
    expect(dataset.lines, hasLength(8));
    expect(dataset.routes, isEmpty);
    expect(
      stations.every((item) {
        final station = item as Map<String, dynamic>;
        return station['id'] is String &&
            (station['name_ar'] as String?)?.isNotEmpty == true &&
            (station['name_en'] as String?)?.isNotEmpty == true &&
            (station['governorate'] as String?)?.isNotEmpty == true &&
            (station['types'] as List<dynamic>).isNotEmpty;
      }),
      isTrue,
    );
  });

  test('Firestore transportType supports LRT and CTA station records', () {
    TransitStation station(String id, String transportType) =>
        TransitStation.fromFirestore(id, {
          'country': 'EG',
          'city': 'Cairo',
          'governorate': 'القاهرة',
          'transportType': transportType,
        });

    expect(station('lrt-station', 'lrt').types, [TransportType.lrt]);
    expect(station('cta-station', 'cta').types, [TransportType.cta]);
  });

  Set<String> keysOf(Object? record) =>
      (record! as Map<String, dynamic>).keys.toSet();

  String idOf(Object? record) =>
      (record! as Map<String, dynamic>)['id'] as String;

  group('contract: field names', () {
    test('top level has exactly meta, stations, lines, routes', () {
      expect(raw.keys.toSet(), {'meta', 'stations', 'lines', 'routes'});
    });

    group('AI result assets contract', () {
      test('metrics and CSV summaries retain their documented fields', () {
        final metrics = AiMetrics.fromJson(
          jsonDecode(File('assets/data/ai_metrics.json').readAsStringSync())
              as Map<String, dynamic>,
        );
        final modelRows = parseCsvRecords(
          File('assets/data/model_comparison.csv').readAsStringSync(),
        ).map(ModelComparisonRow.fromCsv).toList();
        final peakRows = parseCsvRecords(
          File('assets/data/peak_hours_by_route.csv').readAsStringSync(),
        ).map(PeakHourRow.fromCsv).toList();
        final rankingRows = parseCsvRecords(
          File('assets/data/route_ranking.csv').readAsStringSync(),
        ).map(RouteRankingRow.fromCsv).toList();

        expect(metrics.dataSource, 'synthetic');
        expect(
          metrics.testMetrics.keys,
          containsAll(['MAE', 'RMSE', 'R2', 'WAPE_%']),
        );
        expect(modelRows, isNotEmpty);
        expect(modelRows.every((row) => row.wapePercent.isFinite), isTrue);
        expect(peakRows, isNotEmpty);
        expect(peakRows.every((row) => row.peakHours.length == 3), isTrue);
        expect(rankingRows, isNotEmpty);
      });

      test('source config and source counts preserve provenance', () {
        final config = SourceConfiguration.fromJson(
          jsonDecode(File('assets/data/source_config.json').readAsStringSync())
              as Map<String, dynamic>,
        );
        final counts = TransparencyService().countTransitRecords(dataset);

        expect(config.aiDataSource, 'synthetic');
        expect(config.transitSources, isNotEmpty);
        expect(
          counts.fold<int>(0, (total, item) => total + item.count),
          dataset.stations.length +
              dataset.lines.length +
              dataset.routes.length,
        );
        expect(
          counts.fold<double>(
            0,
            (total, item) =>
                total +
                TransparencyService().percentage(
                  item.count,
                  dataset.stations.length +
                      dataset.lines.length +
                      dataset.routes.length,
                ),
          ),
          closeTo(100, 1e-8),
        );
      });
    });

    test('stations use only contract fields', () {
      const required = {
        'id',
        'name_ar',
        'name_en',
        'city',
        'governorate',
        'last_updated',
        'country',
        'types',
        'source',
      };
      const optional = {'lat', 'lng', 'source_ref', 'lit', 'approx'};
      for (final s in raw['stations'] as List<dynamic>) {
        final keys = keysOf(s);
        expect(keys.containsAll(required), isTrue, reason: idOf(s));
        expect(
          required.union(optional).containsAll(keys),
          isTrue,
          reason: idOf(s),
        );
      }
    });

    test('station coordinates may be absent only as a pair', () {
      final withoutCoordinates =
          Map<String, dynamic>.from(
              (raw['stations'] as List<dynamic>).first as Map<String, dynamic>,
            )
            ..remove('lat')
            ..remove('lng');
      expect(
        TransitStation.fromJson(withoutCoordinates).hasCoordinates,
        isFalse,
      );

      final incompleteCoordinates = Map<String, dynamic>.from(
        (raw['stations'] as List<dynamic>).first as Map<String, dynamic>,
      )..remove('lng');
      expect(
        () => TransitStation.fromJson(incompleteCoordinates),
        throwsFormatException,
      );
    });

    test(
      'optional station lighting is only accepted as an explicit boolean',
      () {
        final station = Map<String, dynamic>.from(
          (raw['stations'] as List<dynamic>).first as Map<String, dynamic>,
        );
        station['lit'] = true;
        expect(TransitStation.fromJson(station).lit, isTrue);

        station['lit'] = 'yes';
        expect(() => TransitStation.fromJson(station), throwsFormatException);
      },
    );

    test('optional station approximation is an explicit boolean', () {
      final station = Map<String, dynamic>.from(
        (raw['stations'] as List<dynamic>).first as Map<String, dynamic>,
      );
      station['approx'] = true;
      expect(TransitStation.fromJson(station).approx, isTrue);

      station['approx'] = false;
      expect(TransitStation.fromJson(station).approx, isFalse);

      station['approx'] = 'yes';
      expect(() => TransitStation.fromJson(station), throwsFormatException);
    });

    test('nullable source references from the master data are accepted', () {
      final station = Map<String, dynamic>.from(
        (raw['stations'] as List<dynamic>).first as Map<String, dynamic>,
      )..['source_ref'] = null;
      expect(TransitStation.fromJson(station).sourceRef, isNull);
    });

    test('lines use only contract fields', () {
      const required = {
        'id',
        'name_ar',
        'name_en',
        'transport_type',
        'company',
        'city',
        'country',
        'station_ids',
        'source',
      };
      const optional = {'code', 'shape', 'source_ref', 'notes'};
      for (final l in raw['lines'] as List<dynamic>) {
        final keys = keysOf(l);
        expect(keys.containsAll(required), isTrue, reason: idOf(l));
        expect(
          required.union(optional).containsAll(keys),
          isTrue,
          reason: idOf(l),
        );
      }
    });

    test('routes use only contract fields', () {
      const required = {
        'id',
        'from_station_id',
        'to_station_id',
        'transport_type',
        'company',
        'departure',
        'arrival',
        'source',
      };
      const optional = {'line_id', 'headway_min', 'service_days', 'source_ref'};
      for (final r in raw['routes'] as List<dynamic>) {
        final keys = keysOf(r);
        expect(keys.containsAll(required), isTrue, reason: idOf(r));
        expect(
          required.union(optional).containsAll(keys),
          isTrue,
          reason: idOf(r),
        );
      }
    });
  });

  group('contract: integrity', () {
    test(
      'Cairo first and last schedule station ids resolve to the dataset',
      () {
        final schedules =
            (jsonDecode(File('assets/data/schedules.json').readAsStringSync())
                    as Map<String, dynamic>)['schedules']
                as List<dynamic>;
        final stationIds = dataset.stations
            .map((station) => station.id)
            .toSet();

        expect(schedules, hasLength(29));
        for (final value in schedules) {
          final schedule = value as Map<String, dynamic>;
          for (final key in ['from_station_id', 'to_station_id']) {
            final stationId = schedule[key] as String?;
            if (stationId != null) {
              expect(
                stationIds,
                contains(stationId),
                reason: schedule['route_id'],
              );
            }
          }
        }
      },
    );

    test('ids are unique inside each array', () {
      for (final key in ['stations', 'lines', 'routes']) {
        final ids = (raw[key] as List<dynamic>)
            .map((e) => (e as Map<String, dynamic>)['id'] as String)
            .toList();
        expect(ids.toSet().length, ids.length, reason: key);
      }
    });

    test('Egypt-only dataset keeps records and provenance in scope', () {
      expect(
        dataset.stations.every((station) => station.country == 'EG'),
        isTrue,
      );
      expect(dataset.lines.every((line) => line.country == 'EG'), isTrue);
      expect(dataset.routes, isEmpty);

      final activeSourceIds = <String>{};
      for (final records in [
        raw['stations'] as List<dynamic>,
        raw['lines'] as List<dynamic>,
        raw['routes'] as List<dynamic>,
      ]) {
        for (final record in records) {
          final sourceRef = (record as Map<String, dynamic>)['source_ref'];
          if (sourceRef is String) {
            activeSourceIds.add(sourceRef.split(':').first);
          }
        }
      }
      final metadataSourceIds = {
        for (final source
            in (raw['meta'] as Map<String, dynamic>)['sources']
                as List<dynamic>)
          (source as Map<String, dynamic>)['id'] as String,
      };
      final sourceConfig = jsonDecode(
        File('assets/data/source_config.json').readAsStringSync(),
      ) as Map<String, dynamic>;
      final configuredSourceIds = {
        for (final source in sourceConfig['transit_sources'] as List<dynamic>)
          (source as Map<String, dynamic>)['id'] as String,
      };

      expect(metadataSourceIds, activeSourceIds);
      expect(configuredSourceIds, activeSourceIds);
    });

    test('ids use the allowed characters', () {
      final pattern = RegExp(r'^[a-z0-9][a-z0-9_.-]*$');
      for (final s in dataset.stations) {
        expect(pattern.hasMatch(s.id), isTrue, reason: s.id);
      }
      for (final l in dataset.lines) {
        expect(pattern.hasMatch(l.id), isTrue, reason: l.id);
      }
    });

    test('every reference points to an existing station or line', () {
      for (final l in dataset.lines) {
        expect(l.stationIds.length, greaterThanOrEqualTo(2), reason: l.id);
        for (final id in l.stationIds) {
          expect(dataset.station(id), isNotNull, reason: '${l.id} -> $id');
        }
      }
      for (final r in dataset.routes) {
        expect(dataset.station(r.fromStationId), isNotNull, reason: r.id);
        expect(dataset.station(r.toStationId), isNotNull, reason: r.id);
        if (r.lineId != null) {
          expect(dataset.line(r.lineId!), isNotNull, reason: r.id);
        }
        final clock = RegExp(r'^(?:[0-3][0-9]|4[0-7]):[0-5][0-9]$');
        expect(clock.hasMatch(r.departure), isTrue, reason: r.id);
        expect(clock.hasMatch(r.arrival), isTrue, reason: r.id);
      }
    });

    test('deduplicated stations leave no orphan line or route references', () {
      final stationIds = dataset.stations.map((station) => station.id).toSet();
      for (final line in dataset.lines) {
        expect(
          line.stationIds.every(stationIds.contains),
          isTrue,
          reason: line.id,
        );
      }
      for (final route in dataset.routes) {
        expect(stationIds, contains(route.fromStationId), reason: route.id);
        expect(stationIds, contains(route.toStationId), reason: route.id);
      }
    });

    test('meta.counts match the arrays', () {
      expect(dataset.meta!.stationCount, dataset.stations.length);
      expect(dataset.meta!.lineCount, dataset.lines.length);
      expect(dataset.meta!.routeCount, dataset.routes.length);
    });

    test('every source_ref starts with a source declared in meta.sources', () {
      final ids = dataset.meta!.sources.map((s) => s.id).toSet();
      String? head(String? ref) => ref?.split(':').first;
      for (final s in dataset.stations) {
        expect(ids, contains(head(s.sourceRef)), reason: s.id);
      }
      for (final l in dataset.lines) {
        expect(ids, contains(head(l.sourceRef)), reason: l.id);
      }
      for (final r in dataset.routes) {
        if (r.sourceRef != null) {
          expect(ids, contains(head(r.sourceRef)), reason: r.id);
        }
      }
    });

    test('every station has real Arabic data and required metadata', () {
      for (final s in dataset.stations) {
        expect(_arabicStationName.hasMatch(s.nameAr), isTrue, reason: s.id);
        expect(s.governorate.trim(), isNotEmpty, reason: s.id);
        expect(s.types, isNotEmpty, reason: s.id);
        expect(s.source, isA<DataSource>(), reason: s.id);
        expect(DateTime.tryParse(s.lastUpdated), isNotNull, reason: s.id);
      }
      expect(dataset.stations.map((s) => s.governorate).toSet(), hasLength(27));
      expect(_duplicateStationNameKeys(dataset.stations), isEmpty);
    });

    test('Maghagha and Al-Fant have their sourced governorates', () {
      final maghagha = dataset.stations.singleWhere(
        (station) => station.nameAr == 'مغاغة',
      );
      final alFant = dataset.stations.singleWhere(
        (station) => station.nameAr == 'الفنت',
      );

      expect(maghagha.city, 'Minya');
      expect(maghagha.governorate, 'المنيا');
      expect(alFant.city, 'Beni Suef');
      expect(alFant.governorate, 'بني سويف');
    });

    test('Damietta, Minya, and Cairo all retain sourced stations', () {
      for (final city in ['Damietta', 'Minya', 'Cairo']) {
        final stations = dataset.stations
            .where((station) => station.city == city)
            .toList();
        expect(stations, isNotEmpty, reason: city);
        expect(
          stations.every(
            (station) =>
                station.nameAr.trim().isNotEmpty &&
                station.governorate.trim().isNotEmpty &&
                station.types.isNotEmpty &&
                station.sourceRef != null &&
                DateTime.tryParse(station.lastUpdated) != null,
          ),
          isTrue,
          reason: city,
        );
      }
    });

    test('local map stations also have names and metadata', () {
      final localData = jsonDecode(
        File('assets/data/stations.json').readAsStringSync(),
      ) as Map<String, dynamic>;
      final localStations = (localData['stations'] as List<dynamic>)
          .map(
            (record) => TransitStation.fromJson(
              Map<String, dynamic>.from(record as Map<String, dynamic>),
            ),
          )
          .toList();
      expect(localStations, isNotEmpty);
      expect(
        localStations.every(
          (station) =>
              _arabicStationName.hasMatch(station.nameAr) &&
              station.governorate.trim().isNotEmpty &&
              station.types.isNotEmpty &&
              station.types.toSet().length == station.types.length &&
              DateTime.tryParse(station.lastUpdated) != null,
        ),
        isTrue,
      );
      for (final station in localStations) {
        expect(station.source, isA<DataSource>(), reason: station.id);
      }
      expect(_duplicateStationNameKeys(localStations), isEmpty);
    });

    test('deduplication leaves no same-name, same-mode station within 50m', () {
      final groups = <String, List<TransitStation>>{};
      final punctuation = RegExp(r'[\p{P}\p{Z}\p{M}]', unicode: true);
      for (final station in dataset.stations) {
        final name = station.nameAr.trim().isNotEmpty
            ? station.nameAr
            : station.nameEn;
        if (!isUsableStationName(name)) continue;
        final normalized = name.toLowerCase().replaceAll(punctuation, '');
        if (normalized.isEmpty) continue;
        groups
            .putIfAbsent('${station.country}|$normalized', () => [])
            .add(station);
      }

      for (final group in groups.values) {
        for (var firstIndex = 0; firstIndex < group.length; firstIndex++) {
          for (
            var secondIndex = firstIndex + 1;
            secondIndex < group.length;
            secondIndex++
          ) {
            final first = group[firstIndex];
            final second = group[secondIndex];
            final sameMode = first.types.any(second.types.contains);
            if (!sameMode) continue;
            expect(
              _distanceMeters(first.lat, first.lng, second.lat, second.lng),
              greaterThanOrEqualTo(50),
              reason: '${first.id} and ${second.id}',
            );
          }
        }
      }
    });

    test('all station coordinates are finite WGS84 values', () {
      for (final s in dataset.stations) {
        expect(s.lat.isFinite && s.lng.isFinite, isTrue, reason: s.id);
        expect(s.lat, inInclusiveRange(-90, 90), reason: s.id);
        expect(s.lng, inInclusiveRange(-180, 180), reason: s.id);
      }
    });

    test('each record source agrees with its declared source metadata', () {
      final sources = {
        for (final source in dataset.meta!.sources) source.id: source.type,
      };
      void verifySource(String? sourceRef, DataSource source, String id) {
        final sourceId = sourceRef?.split(':').first;
        if (sourceId != null) {
          expect(sources[sourceId], source, reason: id);
        } else {
          expect(sources.values, contains(source), reason: id);
        }
      }

      for (final station in dataset.stations) {
        verifySource(station.sourceRef, station.source, station.id);
      }
      for (final line in dataset.lines) {
        verifySource(line.sourceRef, line.source, line.id);
      }
      for (final route in dataset.routes) {
        verifySource(route.sourceRef, route.source, route.id);
      }
    });

    test('parser rejects invalid coordinates and dangling line references', () {
      final invalidCoordinates = Map<String, dynamic>.from(raw);
      final stations = (raw['stations'] as List<dynamic>)
          .map(
            (item) => Map<String, dynamic>.from(item as Map<String, dynamic>),
          )
          .toList();
      stations.first['lat'] = 91;
      invalidCoordinates['stations'] = stations;
      expect(
        () => TransitDataset.fromJson(invalidCoordinates),
        throwsFormatException,
      );

      final danglingReference = Map<String, dynamic>.from(raw);
      final lines = (raw['lines'] as List<dynamic>)
          .map(
            (item) => Map<String, dynamic>.from(item as Map<String, dynamic>),
          )
          .toList();
      (lines.first['station_ids'] as List<dynamic>)[0] = 'missing-station';
      danglingReference['lines'] = lines;
      expect(
        () => TransitDataset.fromJson(danglingReference),
        throwsFormatException,
      );
    });
  });

  group('no invented data', () {
    test('no demo / mock / fake / dummy / sample text anywhere', () {
      final forbidden = RegExp(
        'demo|mock|fake|dummy|sample',
        caseSensitive: false,
      );
      expect(forbidden.hasMatch(body), isFalse);
    });

    test('Egyptian stations are inside Egypt', () {
      for (final s in dataset.stations.where((s) => s.country == 'EG')) {
        expect(s.lat, inInclusiveRange(21.5, 31.9), reason: s.id);
        expect(s.lng, inInclusiveRange(24.5, 37.0), reason: s.id);
      }
    });

    test(
      'neighbouring stations of a metro or tram line are close together',
      () {
        double km(TransitStation a, TransitStation b) {
          const r = 6371.0;
          double rad(double d) => d * math.pi / 180;
          final dLat = rad(b.lat - a.lat);
          final dLng = rad(b.lng - a.lng);
          final h =
              math.pow(math.sin(dLat / 2), 2) +
              math.cos(rad(a.lat)) *
                  math.cos(rad(b.lat)) *
                  math.pow(math.sin(dLng / 2), 2);
          return 2 * r * math.asin(math.sqrt(h));
        }

        // Only lines from verified sources: OSM lines can be regional or wrongly ordered.
        for (final l in dataset.lines.where(
          (l) =>
              (l.transportType == TransportType.metro ||
                  l.transportType == TransportType.tram) &&
              l.source != DataSource.osm,
        )) {
          for (var i = 0; i < l.stationIds.length - 1; i++) {
            final a = dataset.station(l.stationIds[i])!;
            final b = dataset.station(l.stationIds[i + 1])!;
            expect(
              km(a, b),
              lessThan(8),
              reason: '${l.id}: ${a.id} -> ${b.id}',
            );
          }
        }
      },
    );
  });

  group('what the file contains today', () {
    test('Cairo Metro: 61 stations, Line 1 has 35, Line 2 has 20', () {
      expect(
        dataset.stations.where((s) => s.id.startsWith('eg-metro-')).length,
        61,
      );
      expect(dataset.line('eg-metro-m1')!.stationIds, hasLength(35));
      expect(dataset.line('eg-metro-m2')!.stationIds, hasLength(20));
    });

    test('interchanges are one station on two lines', () {
      expect(
        dataset.linesAt('eg-metro-sadat').map((l) => l.code),
        containsAll(['M1', 'M2']),
      );
      expect(
        dataset.linesAt('eg-metro-ramses').map((l) => l.code),
        containsAll(['M1', 'M2']),
      );
      expect(
        dataset.linesAt('eg-metro-attaba').map((l) => l.code),
        containsAll(['M2', 'M3']),
      );
    });

    test('data share by source adds up to 100%', () {
      final total = dataset.stationShareBySource.values.fold<double>(
        0,
        (a, b) => a + b,
      );
      expect(total, closeTo(1.0, 1e-9));
    });

    test('route list stays empty rather than inventing timetable values', () {
      expect(dataset.routes, isEmpty);
    });

    test('only connected OSM route geometries are available to draw', () {
      final shapedLines = dataset.lines
          .where((line) => line.shape != null)
          .toList();
      expect(shapedLines.map((line) => line.id).toSet(), {
        'osm-r14350102',
        'osm-r2063304',
        'osm-r421705',
        'osm-r421706',
      });
      for (final line in shapedLines) {
        expect(line.source, DataSource.osm, reason: line.id);
        expect(line.shape, isNotEmpty, reason: line.id);
        final firstStop = dataset.station(line.stationIds.first)!;
        final lastStop = dataset.station(line.stationIds.last)!;
        expect(
          _distanceMeters(
            line.shape!.first[0],
            line.shape!.first[1],
            firstStop.lat,
            firstStop.lng,
          ),
          lessThan(100),
        );
        expect(
          _distanceMeters(
            line.shape!.last[0],
            line.shape!.last[1],
            lastStop.lat,
            lastStop.lng,
          ),
          lessThan(100),
        );
        for (final point in line.shape!) {
          expect(point[0], inInclusiveRange(-90, 90), reason: line.id);
          expect(point[1], inInclusiveRange(-180, 180), reason: line.id);
        }
      }
      expect(dataset.line('osm-r280689')!.shape, isNull);
    });
  });

  group('ApiService', () {
    final endpoint = Uri.parse('https://backend.test/api/v1/transit-data');

    test('reads the dataset through the swappable source', () async {
      final service = ApiService(source: _StringSource(body));
      final loaded = await service.fetchDataset();
      expect(loaded.stations, hasLength(dataset.stations.length));
    });

    test('loads the bundled asset through the local data source', () async {
      final loaded = await AssetTransitDataSource().load();
      expect(
        loaded.stations,
        hasLength((finalRaw['stations'] as List<dynamic>).length),
      );
    });

    test('repository loads typed stations through ApiService', () async {
      final repository = JsonTransitRepository(
        apiService: ApiService(source: _StringSource(body)),
      );
      final stations = await repository.getStations();
      expect(stations, isNotEmpty);
      expect(stations.every((station) => station.latitude.isFinite), isTrue);
    });

    test('Maghagha is assigned to its Minya governorate', () async {
      final repository = JsonTransitRepository(
        apiService: ApiService(source: _StringSource(body)),
      );
      final stations = await repository.getStations();
      final maghagha = stations.singleWhere(
        (station) => station.name.of('ar') == 'مغاغة',
      );
      final alFant = stations.singleWhere(
        (station) => station.name.of('ar') == 'الفنت',
      );

      expect(maghagha.governorateId, 'minya');
      expect(maghagha.name.of('ar'), 'مغاغة');
      expect(alFant.governorateId, 'beni-suef');
    });

    test('dataset rejects missing or placeholder Arabic station names', () {
      for (final invalidName in [
        '',
        '???',
        'null',
        'unnamed',
        'Station 1',
        'محطة القطار',
        'محطة الحافلات',
        'محطة القطار السريع',
        'محطة Cairo',
        'باب 10',
        'محطة ###',
      ]) {
        final fixture = jsonDecode(body) as Map<String, dynamic>;
        final records = (fixture['stations'] as List<dynamic>)
            .map(
              (item) => Map<String, dynamic>.from(item as Map<String, dynamic>),
            )
            .toList();
        records.first['name_ar'] = invalidName;
        fixture['stations'] = records;
        expect(
          () => TransitDataset.fromJson(fixture),
          throwsFormatException,
          reason: invalidName,
        );
      }
    });

    test('repository does not invent trips without timetable routes', () async {
      final repository = JsonTransitRepository(
        apiService: ApiService(source: _StringSource(body)),
      );
      final trips = await repository.searchTrips(
        const TripQuery(fromId: 'eg-metro-maadi', toId: 'eg-metro-sadat'),
      );
      expect(trips, isEmpty);
      expect(await repository.getTrip('unlisted-service'), isNull);
    });

    test('HTTP source parses a 200 answer', () async {
      final client = MockClient((request) async {
        expect(request.url, endpoint);
        return http.Response.bytes(utf8.encode(finalBody), 200);
      });
      final service = ApiService(
        source: HttpTransitDataSource(endpoint: endpoint, client: client),
      );
      expect((await service.fetchDataset()).stations, isNotEmpty);
    });

    test('HTTP source reports a server error', () async {
      final client = MockClient((request) async => http.Response('boom', 500));
      final service = ApiService(
        source: HttpTransitDataSource(endpoint: endpoint, client: client),
      );
      await expectLater(
        service.fetchDataset(),
        throwsA(isA<ApiException>().having((e) => e.statusCode, 'status', 500)),
      );
    });

    test('HTTP source rejects data that breaks the contract', () async {
      final client = MockClient(
        (request) async => http.Response(
          '{"meta": {}, "stations": [], "lines": [], "routes": []}',
          200,
        ),
      );
      final service = ApiService(
        source: HttpTransitDataSource(endpoint: endpoint, client: client),
      );
      await expectLater(service.fetchDataset(), throwsA(isA<ApiException>()));
    });

    test('HTTP source rejects semantically invalid coordinates', () async {
      final invalid = Map<String, dynamic>.from(finalRaw);
      final stations = (finalRaw['stations'] as List<dynamic>)
          .map(
            (item) => Map<String, dynamic>.from(item as Map<String, dynamic>),
          )
          .toList();
      stations.first['lng'] = -181;
      invalid['stations'] = stations;
      final client = MockClient(
        (request) async => http.Response(jsonEncode(invalid), 200),
      );
      final service = ApiService(
        source: HttpTransitDataSource(endpoint: endpoint, client: client),
      );
      await expectLater(service.fetchDataset(), throwsA(isA<ApiException>()));
    });
  });
}

class _StringSource implements TransitDataSource {
  const _StringSource(this.body);

  final String body;

  @override
  Future<TransitDataset> load() async =>
      TransitDataset.fromJson(jsonDecode(body) as Map<String, dynamic>);
}
