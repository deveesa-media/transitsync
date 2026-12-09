import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/services.dart';

import '../models/train_route.dart';

const trainRoutesAssetPath = 'assets/data/train_routes.json';

Future<List<TrainRoute>> loadLocalTrainRoutes() async {
  final body = await rootBundle.loadString(trainRoutesAssetPath);
  final decoded = jsonDecode(body);
  if (decoded is! Map<String, dynamic> || decoded['routes'] is! List) {
    throw const FormatException(
      'Train routes asset must contain a routes list.',
    );
  }
  final routes = (decoded['routes'] as List)
      .map((item) {
        if (item is! Map<String, dynamic>) {
          throw const FormatException(
            'Train routes entries must be JSON objects.',
          );
        }
        return Map<String, dynamic>.from(item);
      })
      .where((route) => route['isVerified'] == true)
      .map(TrainRoute.fromLocalJson)
      .toList(growable: false);
  if (routes.map((route) => route.id).toSet().length != routes.length) {
    throw const FormatException('Train routes asset has duplicate route IDs.');
  }
  return List<TrainRoute>.unmodifiable(routes);
}

List<TrainRoute> missingTrainRoutes(
  Iterable<TrainRoute> routes,
  Set<String> existingIds,
) => List<TrainRoute>.unmodifiable(
  routes.where((route) => !existingIds.contains(route.id)),
);

class TrainRouteService {
  TrainRouteService(this._firestore);

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _routes =>
      _firestore.collection('train_routes');

  FirebaseFirestore get firestore => _firestore;

  Stream<List<TrainRoute>> watchRoutes() => _routes.snapshots().map(
    (snapshot) => snapshot.docs
        .map(
          (document) => TrainRoute.fromFirestore(document.id, document.data()),
        )
        .toList(growable: false),
  );

  Future<String> create(TrainRoute route) async {
    final document = route.id.isEmpty ? _routes.doc() : _routes.doc(route.id);
    await document.set(route.toFirestore());
    return document.id;
  }

  Future<void> update(TrainRoute route) =>
      _routes.doc(route.id).set(route.toFirestore());

  Future<void> delete(String id) => _routes.doc(id).delete();
}
