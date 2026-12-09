import 'dart:convert';

import 'package:app/core/models/transit_data.dart';
import 'package:app/core/services/api_service.dart';
import 'package:app/data/train_schedule.dart';
import 'package:app/passenger/screens/station_details_screen.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('bundled data uses the canonical FINAL stations and trips', () async {
    final dataset = await BundledTransitDataSource().load();
    final finalData = jsonDecode(
      await rootBundle.loadString(ApiConfig.assetPath),
    ) as Map<String, dynamic>;
    final metadata = finalData['metadata'] as Map<String, dynamic>;

    expect(dataset.stations.length, metadata['total_stations']);
    expect(dataset.stations, isNotEmpty);
    expect(dataset.routes, hasLength(metadata['manual_trips'] as int));
    expect(dataset.lines, isNotEmpty);
    expect(
      dataset.stations.every(
        (station) =>
            station.nameAr.isNotEmpty &&
            station.nameEn.isNotEmpty &&
            station.governorate.isNotEmpty,
      ),
      isTrue,
    );
    expect(
      dataset.routes.every(
        (route) =>
            route.transportType == TransportType.train &&
            route.source == DataSource.official,
      ),
      isTrue,
    );
  });

  test('train schedule parser validates the record shape', () {
    final schedule = TrainSchedule.fromFirestore('train-1', {
      'train_number': '1',
      'origin_station_id': 'cairo',
      'destination_station_id': 'alexandria',
      'origin_name_ar': 'القاهرة',
      'destination_name_ar': 'الإسكندرية',
      'departure_time': '07:00',
      'arrival_time': '10:00',
      'grade': 'ثالثة مكيفة',
      'price_egp': 75,
      'service_days': ['sun', 'mon'],
      'source_url': 'https://www.enr.gov.eg/',
      'source_verified': true,
    });

    expect(schedule.trainNumber, '1');
    expect(schedule.priceEgp, 75);
    expect(
      () => TrainSchedule.fromFirestore('bad', {
        ...schedule.toFirestore(),
        'departure_time': '25:70',
      }),
      throwsFormatException,
    );
  });

  test('Google Maps URL uses the exact station coordinates', () {
    final uri = stationGoogleMapsUri(27.9339, 30.8415);
    expect(uri.host, 'www.google.com');
    expect(uri.path, '/maps/search/');
    expect(uri.queryParameters['query'], '27.9339,30.8415');
  });
}
