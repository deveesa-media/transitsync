import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../admin/auth_provider.dart';
import '../models/admin_trip_feedback.dart';

final firestoreTripFeedbackProvider = StreamProvider<List<AdminTripFeedback>>((
  ref,
) {
  final initialization = ref.watch(adminFirebaseInitializationProvider);
  if (initialization.hasError) {
    return Stream.error(initialization.error!, initialization.stackTrace);
  }
  if (!initialization.hasValue || Firebase.apps.isEmpty) {
    return Stream.value(const <AdminTripFeedback>[]);
  }
  if (!ref.watch(adminAuthProvider)) {
    return Stream.value(const <AdminTripFeedback>[]);
  }

  return FirebaseFirestore.instance
      .collection('trip_feedback')
      .orderBy('submittedAt', descending: true)
      .snapshots()
      .map(
        (snapshot) => snapshot.docs
            .map(AdminTripFeedback.fromFirestore)
            .toList(growable: false),
      );
}, retry: (_, _) => null);
