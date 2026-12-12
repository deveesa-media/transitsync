import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../admin/auth_provider.dart';
import '../data/passenger_rating_store.dart';
import '../models/passenger_rating.dart';
import '../utils/non_fatal_error.dart';

final passengerRatingStoreProvider = Provider<PassengerRatingStore>((ref) {
  if (Firebase.apps.isEmpty) {
    throw StateError('Firebase must be initialized to save a rating.');
  }
  return FirebasePassengerRatingStore(FirebaseFirestore.instance);
});

final adminPassengerRatingsProvider = StreamProvider<List<PassengerRating>>((
  ref,
) {
  final initialization = ref.watch(adminFirebaseInitializationProvider);
  if (initialization.hasError) {
    return Stream.error(initialization.error!, initialization.stackTrace);
  }
  if (!initialization.hasValue) {
    return Stream.value(const <PassengerRating>[]);
  }
  if (!ref.watch(adminAuthProvider) && !ref.watch(adminDemoModeProvider)) {
    return Stream.value(const <PassengerRating>[]);
  }

  return ref
      .watch(adminAuthFirestoreProvider)
      .collection('ratings')
      .orderBy('createdAt', descending: true)
      .snapshots()
      .map((snapshot) {
        final ratings = <PassengerRating>[];
        for (final document in snapshot.docs) {
          try {
            ratings.add(PassengerRating.fromFirestore(document));
          } on Object catch (error, stackTrace) {
            reportNonFatalError(
              error,
              stackTrace: stackTrace,
              operation: 'Parsing a passenger rating document',
            );
          }
        }
        return ratings.toList(growable: false);
      });
}, retry: (_, _) => null);
