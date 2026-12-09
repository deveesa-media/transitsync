import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart';

import 'firestore_admin_service.dart';

const _finalTransitAsset = 'assets/data/egypt_transit_FINAL.json';

final canonicalStationIdsProvider = FutureProvider<Set<String>>((ref) async {
  final body = await rootBundle.loadString(_finalTransitAsset);
  final decoded = jsonDecode(body);
  if (decoded is! Map<String, dynamic> || decoded['stations'] is! List) {
    throw const FormatException('FINAL has no station list.');
  }
  final ids = <String>{};
  for (final station in decoded['stations'] as List) {
    if (station is! Map<String, dynamic> || station['id'] is! String) {
      throw const FormatException('FINAL contains an invalid station.');
    }
    ids.add(station['id'] as String);
  }
  return ids;
});

final firestoreAdminServiceProvider = Provider<FirestoreAdminService>(
  (ref) => FirestoreAdminService(FirebaseFirestore.instance),
);

final firestoreAdminStationsProvider =
    StreamProvider.autoDispose<List<AdminStationRecord>>(
      (ref) => ref.watch(firestoreAdminServiceProvider).watchStations(),
    );

final firestoreAdminTripCountProvider = FutureProvider<int?>((ref) async {
  if (Firebase.apps.isEmpty) return null;
  return ref.watch(firestoreAdminServiceProvider).countTrips();
});

final firestoreAdminStationDuplicateCandidatesProvider =
    StreamProvider.autoDispose<List<StationDuplicateCandidate>>(
      (ref) => ref
          .watch(firestoreAdminServiceProvider)
          .watchStationDuplicateCandidates(),
    );

final firestoreAdminLinesProvider =
    StreamProvider.autoDispose<List<AdminLineRecord>>(
      (ref) => ref.watch(firestoreAdminServiceProvider).watchLines(),
    );
