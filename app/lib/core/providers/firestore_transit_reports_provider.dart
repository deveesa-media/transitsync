import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../admin/auth_provider.dart';
import '../models/admin_transit_report.dart';

final firestoreTransitReportsFirestoreProvider = Provider<FirebaseFirestore>(
  (ref) => ref.watch(adminAuthFirestoreProvider),
);

final firestoreTransitReportsProvider =
    StreamProvider<List<AdminTransitReport>>((ref) {
      if (!ref.watch(adminAuthProvider)) {
        return Stream.error(
          StateError('Admin sign-in is required to view passenger reports.'),
        );
      }
      return ref
          .watch(firestoreTransitReportsFirestoreProvider)
          .collection('reports')
          .orderBy('submitted_at', descending: true)
          .limit(50)
          .snapshots()
          .map(
            (snapshot) => snapshot.docs
                .map(AdminTransitReport.fromFirestore)
                .toList(growable: false),
          );
    }, retry: (_, _) => null);
