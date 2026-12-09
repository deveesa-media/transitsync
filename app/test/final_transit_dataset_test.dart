import 'dart:convert';

import 'package:app/core/models/transit_data.dart';
import 'package:app/core/services/api_service.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'the bundled FINAL asset provides the canonical stations and trips',
    () async {
      final body = await rootBundle.loadString(ApiConfig.assetPath);
      final finalData = parseFinalTransitDataset(body);
      final dataset = transitDatasetFromFinal(finalData);

      expect(finalData.stations, hasLength(415));
      expect(finalData.trips, hasLength(912));
      expect(dataset.stations, hasLength(415));
      expect(
        dataset.stations.every((station) => station.nameAr.isNotEmpty),
        isTrue,
      );
      expect(
        dataset.stations.every(
          (station) =>
              station.nameEn.isNotEmpty &&
              station.source == DataSource.official,
        ),
        isTrue,
      );
      expect(dataset.lines, isNotEmpty);
      expect(
        dataset.lines.every(
          (line) =>
              line.source == DataSource.official && line.stationIds.length >= 2,
        ),
        isTrue,
      );
      expect(dataset.routes, hasLength(912));
      expect(
        dataset.routes.every(
          (route) =>
              route.lineId != null && dataset.line(route.lineId!) != null,
        ),
        isTrue,
      );

      final stationsByName = {
        for (final station in finalData.stations)
          station['name'] as String: station,
      };
      expect(
        stationsByName.keys,
        containsAll(['برطس', 'الكوم الاحمر', 'الشروق']),
      );

      final damarisSchedules =
          stationsByName['دماريس']!['station_schedules'] as List;
      final train80 = damarisSchedules.singleWhere(
        (schedule) => schedule['trainNumber'] == 80,
      );
      expect(
        (train80['fareToPrev'] as List).any(
          (fare) => fare['class'] == 'ثالثة تهوية' && fare['price'] == 20,
        ),
        isTrue,
      );
      expect(
        (train80['fareToNext'] as List).any(
          (fare) => fare['class'] == 'ثالثة تهوية' && fare['price'] == 15,
        ),
        isTrue,
      );
      final elHammamSchedules =
          stationsByName['الحمام']!['station_schedules'] as List;
      final train299 = elHammamSchedules.singleWhere(
        (schedule) => schedule['trainNumber'] == 299,
      );
      expect(train299['fareToPrev'], isNull);
      expect(train299['fareToNext'], isNull);
      for (final excludedName in ['سوان', 'النوبارية', 'محمد نجيب']) {
        expect(stationsByName[excludedName]?['station_schedules'], isNull);
      }
    },
  );

  test('legacy 412-station FINAL data is rejected', () async {
    final body = await rootBundle.loadString(ApiConfig.assetPath);
    final legacy = jsonDecode(body) as Map<String, dynamic>;
    final metadata = legacy['metadata'] as Map<String, dynamic>
      ..remove('total_stations')
      ..remove('supplemental_station_schedules');
    final stations = (legacy['stations'] as List)
        .take(metadata['verified_stations'] as int)
        .map(
          (station) =>
              Map<String, dynamic>.from(station as Map)
                ..remove('station_schedules'),
        )
        .toList();
    legacy['stations'] = stations;

    expect(
      () => parseFinalTransitDataset(jsonEncode(legacy)),
      throwsFormatException,
    );
  });

  test('station names fall back to the Arabic name in FINAL', () async {
    final body = await rootBundle.loadString(ApiConfig.assetPath);
    final data = jsonDecode(body) as Map<String, dynamic>;
    final stations = data['stations'] as List;
    final station = Map<String, dynamic>.from(stations.first as Map);
    final arabicName = station['name'] as String;
    station['name'] = '';
    station['name_ar'] = arabicName;
    stations[0] = station;

    final dataset = transitDatasetFromFinal(
      parseFinalTransitDataset(jsonEncode(data)),
    );

    expect(
      dataset.stations.firstWhere((item) => item.id == station['id']).nameAr,
      arabicName,
    );
  });

  test(
    'a missing FINAL fare does not invalidate station and trip data',
    () async {
      final body = await rootBundle.loadString(ApiConfig.assetPath);
      final data = jsonDecode(body) as Map<String, dynamic>;
      final trips = data['trips'] as List;
      final firstTrip = Map<String, dynamic>.from(trips.first as Map);
      final fares = List<Map<String, dynamic>>.from(
        (firstTrip['fares'] as List).map(
          (fare) => Map<String, dynamic>.from(fare as Map),
        ),
      );
      fares.first['price'] = null;
      firstTrip['fares'] = fares;
      trips[0] = firstTrip;

      final parsed = parseFinalTransitDataset(jsonEncode(data));

      expect(parsed.stations, hasLength(415));
      expect(parsed.trips, hasLength(912));
      expect((parsed.trips.first['fares'] as List).first['price'], isNull);
    },
  );
}
