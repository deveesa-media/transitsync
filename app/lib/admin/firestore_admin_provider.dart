import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'firestore_admin_service.dart';

final firestoreAdminServiceProvider = Provider<FirestoreAdminService>(
  (ref) => FirestoreAdminService(FirebaseFirestore.instance),
);

final firestoreAdminStationsProvider =
    StreamProvider.autoDispose<List<AdminStationRecord>>(
      (ref) => ref.watch(firestoreAdminServiceProvider).watchStations(),
    );

final firestoreAdminLinesProvider =
    StreamProvider.autoDispose<List<AdminLineRecord>>(
      (ref) => ref.watch(firestoreAdminServiceProvider).watchLines(),
    );
