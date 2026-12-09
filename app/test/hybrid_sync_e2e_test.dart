import 'package:app/core/data/firestore_transit_service.dart';
import 'package:app/core/models/transit_data.dart';
import 'package:app/core/services/journey_planner.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'admin price writes sync online and fall back to FINAL offline',
    () async {
      const routeId = 'cairo-giza-e2e';
      const finalPrice = 10.0;
      final firestore = FakeFirebaseFirestore();
      final admin = FirestoreTransitService(firestore);
      final planner = JourneyPlanner.fromMaster(
        {
          'journey_routes': [
            {
              'id': routeId,
              'from_station_id': 'cairo',
              'to_station_id': 'giza',
              'mode': 'train',
              'line': 'Train 1',
              'price_egp': finalPrice,
              'duration_minutes': 30,
              'first_trip': '06:00',
              'last_trip': '23:00',
              'frequency_minutes': 60,
              'verification_status': 'verified',
              'source_ref': 'FINAL test fixture',
            },
          ],
        },
        datasetOverride: TransitDataset(
          stations: [
            const TransitStation(
              id: 'cairo',
              nameAr: 'القاهرة',
              nameEn: 'Cairo',
              city: 'Cairo',
              country: 'EG',
              lat: null,
              lng: null,
              types: [TransportType.train],
              source: DataSource.unknown,
            ),
            const TransitStation(
              id: 'giza',
              nameAr: 'الجيزة',
              nameEn: 'Giza',
              city: 'Giza',
              country: 'EG',
              lat: null,
              lng: null,
              types: [TransportType.train],
              source: DataSource.unknown,
            ),
          ],
          lines: const [],
          routes: const [],
        ),
      );

      Future<void> adminSavesPrice(double price) => admin.saveFare(
        id: routeId,
        fromGovernorateId: 'cairo',
        toGovernorateId: 'giza',
        fromNameAr: 'القاهرة',
        toNameAr: 'الجيزة',
        mode: 'train',
        grade: 'standard',
        price: price,
        fareDate: DateTime.utc(2026, 1, 1),
        sourceUrl: 'test',
        changedBy: 'test-admin',
      );

      await adminSavesPrice(finalPrice);
      await adminSavesPrice(12);

      final online = await planner.getEffectivePrice(
        routeId,
        finalPrice,
        firestore: firestore,
        isOnline: true,
      );
      final offline = await planner.getEffectivePrice(
        routeId,
        finalPrice,
        firestore: firestore,
        isOnline: false,
      );

      expect(online, (price: 12.0, isOverride: true, isOffline: false));
      expect(offline, (price: finalPrice, isOverride: false, isOffline: true));
      final savedPrice =
          (await firestore.collection('prices').doc(routeId).get()).data();
      expect(savedPrice, containsPair('price', 12.0));
      expect(savedPrice, containsPair('previous_price', 10.0));
    },
  );
}
