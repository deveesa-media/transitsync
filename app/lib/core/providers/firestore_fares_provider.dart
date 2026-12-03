import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/firestore_transit_service.dart';
import 'transit_data_provider.dart';

class FareRoute {
  const FareRoute({
    required this.fromGovernorateId,
    required this.toGovernorateId,
  });

  final String fromGovernorateId;
  final String toGovernorateId;

  @override
  bool operator ==(Object other) =>
      other is FareRoute &&
      other.fromGovernorateId == fromGovernorateId &&
      other.toGovernorateId == toGovernorateId;

  @override
  int get hashCode => Object.hash(fromGovernorateId, toGovernorateId);
}

final adminFaresProvider = StreamProvider<List<TransitFare>>(
  (ref) => ref.watch(firestoreTransitServiceProvider).watchFares(),
);

final passengerFaresProvider =
    StreamProvider.family<List<TransitFare>, FareRoute>((ref, route) {
      return ref
          .watch(firestoreTransitServiceProvider)
          .watchFares()
          .map(
            (fares) => fares
                .where(
                  (fare) =>
                      fare.fromGovernorateId == route.fromGovernorateId &&
                      fare.toGovernorateId == route.toGovernorateId,
                )
                .toList(growable: false),
          );
    });
