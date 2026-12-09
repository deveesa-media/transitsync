import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/train_route_service.dart';
import '../models/train_route.dart';

final trainRouteServiceProvider = Provider<TrainRouteService?>((ref) {
  if (Firebase.apps.isEmpty) return null;
  return TrainRouteService(FirebaseFirestore.instance);
});

final trainRoutesProvider = StreamProvider<List<TrainRoute>>((ref) {
  final service = ref.watch(trainRouteServiceProvider);
  if (service == null) return Stream.value(const <TrainRoute>[]);
  return service.watchRoutes().map(_uniqueActiveRoutes);
});

final adminTrainRoutesProvider = StreamProvider<List<TrainRoute>>((ref) async* {
  final masterRoutes = (await loadLocalTrainRoutes())
      .where((route) => route.isVerified && route.isActive != false)
      .toList(growable: false);
  final service = ref.watch(trainRouteServiceProvider);
  if (service == null) {
    yield _uniqueActiveRoutes(masterRoutes);
    return;
  }
  await for (final routes in service.watchRoutes()) {
    yield _uniqueActiveRoutes([...routes, ...masterRoutes]);
  }
});

List<TrainRoute> _uniqueActiveRoutes(Iterable<TrainRoute> routes) {
  final seenNumbers = <String>{};
  return List.unmodifiable(
    routes.where(
      (route) =>
          route.isVerified &&
          route.isActive != false &&
          seenNumbers.add(route.trainNumber),
    ),
  );
}
