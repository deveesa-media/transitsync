import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/fare_migration.dart';
import '../data/firestore_transit_service.dart';
import '../services/api_service.dart';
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
  (ref) => logTransitFareStream(
    ref.watch(firestoreTransitServiceProvider).watchFares(),
  ),
);

final passengerTransitFaresProvider = StreamProvider<List<TransitFare>>(
  (ref) => _passengerFareStream(ref.watch(firestoreTransitServiceProvider)),
);

final passengerFaresProvider =
    StreamProvider.family<List<TransitFare>, FareRoute>((ref, route) {
      return _passengerFareStream(ref.watch(firestoreTransitServiceProvider))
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

Stream<List<TransitFare>> _passengerFareStream(
  TransitFirestoreSource service,
) async* {
  try {
    await for (final snapshot in service.watchFareSnapshots()) {
      if (snapshot.isFromCache && snapshot.fares.isEmpty) {
        yield await _loadBundledFares();
      } else {
        yield snapshot.fares;
      }
    }
  } on FirebaseException catch (error) {
    if (!const {
      'unavailable',
      'deadline-exceeded',
      'network-request-failed',
    }.contains(error.code)) {
      rethrow;
    }
    yield await _loadBundledFares();
  }
}

Future<List<TransitFare>> _loadBundledFares() async {
  final source = await FinalAssetTransitDataSource().load();
  final plan = buildFareMigrationPlan(source);
  if (plan.skippedTrips.isNotEmpty) {
    throw StateError(
      'Bundled fares contain ${plan.skippedTrips.length} unmappable trips: '
      '${plan.skippedTrips.first}',
    );
  }
  return plan.documents.entries
      .map(
        (entry) => TransitFare.fromFirestore(
          entry.key,
          Map<String, dynamic>.from(entry.value),
          isFromCache: true,
        ),
      )
      .toList(growable: false);
}

Stream<T> logTransitFareStream<T>(Stream<T> stream) async* {
  try {
    yield* stream;
  } on Object catch (_) {
    rethrow;
  }
}
