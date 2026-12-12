import 'dart:async';

import 'package:app/core/data/firestore_transit_service.dart';
import 'package:app/core/providers/firestore_fares_provider.dart';
import 'package:app/core/providers/transit_data_provider.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('migrated fare fields remain readable by Passenger and Admin', () {
    final fare = TransitFare.fromFirestore('minya-qena-train', {
      'from_station': 'المنيا',
      'to_station': 'قنا',
      'from_governorate': 'Minya',
      'to_governorate': 'Qena',
      'mode': 'train',
      'price': 100,
      'previous_price': 999,
    });

    expect(fare.fromNameAr, 'المنيا');
    expect(fare.toNameAr, 'قنا');
    expect(fare.fromGovernorateId, 'minya');
    expect(fare.toGovernorateId, 'qena');
    expect(fare.price, 100);
    expect(fare.mode, 'train');
  });

  test(
    'Passenger fare stream emits Firestore price edits immediately',
    () async {
      final firestore = FakeFirebaseFirestore();
      final service = FirestoreTransitService(firestore);
      final container = ProviderContainer(
        overrides: [firestoreTransitServiceProvider.overrideWithValue(service)],
      );
      addTearDown(container.dispose);

      final updatedFare = Completer<TransitFare>();
      final subscription = container.listen(passengerTransitFaresProvider, (
        previous,
        next,
      ) {
        final fares = next.asData?.value;
        if (fares case final fares?
            when fares.length == 1 &&
                fares.single.price == 100 &&
                !updatedFare.isCompleted) {
          updatedFare.complete(fares.single);
        }
      }, fireImmediately: true);
      addTearDown(subscription.close);

      final price = firestore.collection('prices').doc('minya-cairo-train');
      await price.set({
        'from_governorate_id': 'minya',
        'to_name_ar': 'Qena',
        'priceEgp': 999,
        'transportType': 'train',
      });
      final initialFares = await container.read(
        passengerTransitFaresProvider.future,
      );
      expect(initialFares.single.price, 999);
      await price.update({'priceEgp': 100});

      final fare = await updatedFare.future;
      expect(fare.fromGovernorateId, 'minya');
      expect(fare.toGovernorateId, 'qena');
      expect(fare.mode, 'train');
      expect(fare.price, 100);
    },
  );

  test(
    'Passenger falls back to bundled fares when Firestore cache is empty',
    () async {
      final container = ProviderContainer(
        overrides: [
          firestoreTransitServiceProvider.overrideWithValue(
            _OfflineFareService(),
          ),
        ],
      );
      addTearDown(container.dispose);
      final bundledFares = Completer<List<TransitFare>>();
      final subscription = container.listen(passengerTransitFaresProvider, (
        previous,
        next,
      ) {
        if (next case AsyncData(value: final fares)
            when !bundledFares.isCompleted) {
          bundledFares.complete(fares);
        } else if (next case AsyncError(error: final error)
            when !bundledFares.isCompleted) {
          bundledFares.completeError(error);
        }
      }, fireImmediately: true);
      addTearDown(subscription.close);

      final fares = await bundledFares.future;

      expect(fares, hasLength(912));
      expect(
        fares,
        everyElement(predicate<TransitFare>((fare) => fare.price > 0)),
      );
      expect(
        fares,
        everyElement(predicate<TransitFare>((fare) => fare.isFromCache)),
      );
    },
  );

  test('legacy bus fare mode is exposed as metro', () {
    final fare = TransitFare.fromFirestore('cairo-giza-bus', {
      'from_governorate_id': 'cairo',
      'to_governorate_id': 'giza',
      'mode': 'bus',
      'price': 20,
    });

    expect(fare.mode, 'metro');
  });
}

class _OfflineFareService extends FirestoreTransitService {
  _OfflineFareService() : super(FakeFirebaseFirestore());

  @override
  Stream<FareCollectionSnapshot> watchFareSnapshots({
    bool includeDeleted = false,
  }) =>
      Stream.value(const FareCollectionSnapshot(fares: [], isFromCache: true));
}
