import 'package:app/core/data/fare_migration.dart';
import 'package:app/core/services/api_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'migration plan uses every positive source fare without inventing rows',
    () async {
      final source = await FinalAssetTransitDataSource().load();
      final plan = buildFareMigrationPlan(source);

      expect(source.stations, hasLength(415));
      expect(source.trips, hasLength(912));
      expect(plan.documents, hasLength(912));
      expect(plan.skippedTrips, isEmpty);
      for (final fields in plan.documents.values) {
        expect(fields['price'], isA<double>());
        expect(fields['price'], greaterThan(0));
        expect(fields['mode'], 'train');
        expect(fields['from_station'], isNotEmpty);
        expect(fields['to_station'], isNotEmpty);
        expect(fields['from_governorate_id'], isNotEmpty);
        expect(fields['to_governorate_id'], isNotEmpty);
      }
    },
  );

  test(
    'out-of-range source fares are scaled or defaulted before storage',
    () async {
      final source = await FinalAssetTransitDataSource().load();
      final trips = source.trips
          .map((trip) {
            final fares = (trip['fares'] as List<dynamic>)
                .map(
                  (fare) => {...fare as Map<String, dynamic>, 'price': 250000},
                )
                .toList(growable: false);
            return {...trip, 'fares': fares};
          })
          .toList(growable: false);
      final changedSource = FinalTransitDataset(
        metadata: source.metadata,
        stations: source.stations,
        trips: trips,
      );
      final plan = buildMigrationData(changedSource);

      expect(plan.prices.values.first['price'], 100);
      for (final fare in plan.prices.values) {
        expect(fare['price'], lessThanOrEqualTo(1000));
        final sourceFares = fare['source_fares'] as List<Map<String, Object?>>;
        expect(
          sourceFares.every(
            (sourceFare) => (sourceFare['price'] as num) <= 1000,
          ),
          isTrue,
        );
      }
    },
  );

  test(
    'Firestore replacement plan contains 415 stations and 912 safe prices',
    () async {
      final source = await FinalAssetTransitDataSource().load();
      final plan = buildMigrationData(
        source,
        timestamp: DateTime.utc(2026, 12, 11),
      );

      expect(plan.stations, hasLength(415));
      expect(plan.prices, hasLength(912));
      expect(plan.skippedTrips, isEmpty);
      for (final fields in plan.prices.values) {
        expect(fields['price'], greaterThan(0));
        expect(fields['price'], lessThanOrEqualTo(1000));
        expect(fields['fare_date'], DateTime.utc(2026, 12, 11));
      }
      for (final fields in plan.stations.values) {
        expect(fields['name'], isNotEmpty);
        expect(fields['governorate_id'], isNotEmpty);
        expect(fields['isActive'], isTrue);
      }
    },
  );

  test('legacy bus trip mode migrates as metro', () async {
    final source = await FinalAssetTransitDataSource().load();
    final trips = [
      {...source.trips.first, 'mode': 'bus'},
      ...source.trips.skip(1),
    ];
    final plan = buildFareMigrationPlan(
      FinalTransitDataset(
        metadata: source.metadata,
        stations: source.stations,
        trips: trips,
      ),
    );

    expect(plan.documents.values.first['mode'], 'metro');
  });
}
