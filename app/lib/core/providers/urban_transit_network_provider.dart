import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/urban_transit_network_service.dart';
import '../models/urban_transit_network.dart';

final urbanTransitNetworkSourceProvider = Provider<UrbanTransitNetworkSource>((
  ref,
) {
  if (Firebase.apps.isEmpty) {
    throw StateError('Firebase is not initialized.');
  }
  return FirestoreUrbanTransitNetworkService(FirebaseFirestore.instance);
});

final urbanTransitNetworkProvider = FutureProvider<UrbanTransitNetworkData>(
  (ref) => loadLocalUrbanTransitNetwork(),
);

final urbanTransitAdminNetworkProvider =
    FutureProvider<UrbanTransitNetworkData>((ref) async {
      final local = await loadLocalUrbanTransitNetwork();
      if (Firebase.apps.isEmpty) return local;
      return ref
          .watch(urbanTransitNetworkSourceProvider)
          .load(local)
          .timeout(const Duration(seconds: 10));
    });
