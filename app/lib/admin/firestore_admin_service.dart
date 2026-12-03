import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

class AdminStationRecord {
  const AdminStationRecord({
    required this.id,
    required this.name,
    required this.lineId,
    this.lineIds,
    required this.lat,
    required this.lng,
    required this.order,
    required this.isActive,
    this.governorate,
    this.transportType,
    this.transportTypes,
  });

  final String id;
  final String name;
  final String lineId;
  final List<String>? lineIds;
  final double? lat;
  final double? lng;
  final int order;
  final bool isActive;
  final String? governorate;
  final String? transportType;
  final List<String>? transportTypes;

  Map<String, Object?> toFirestore() => {
    'name': name,
    'lineId': lineId,
    if (lineIds != null) 'lineIds': lineIds,
    'lat': lat,
    'lng': lng,
    'order': order,
    'StationOrder': order,
    'isActive': isActive,
    if (governorate != null) 'governorate': governorate,
    if (transportType != null) 'transportType': transportType,
    if (transportTypes != null) 'transportTypes': transportTypes,
    'updatedAt': FieldValue.serverTimestamp(),
  };

  factory AdminStationRecord.fromDocument(
    QueryDocumentSnapshot<Map<String, dynamic>> document,
  ) {
    final data = document.data();
    final latitude = data['lat'];
    final longitude = data['lng'];
    final rawOrder = data['order'] ?? data['StationOrder'];
    final rawLineIds = data['lineIds'];
    final rawGovernorate = data['governorate'];
    final rawTransportType = data['transportType'];
    final rawTransportTypes = data['transportTypes'];
    if (data['name'] is! String ||
        data['lineId'] is! String ||
        (latitude != null && latitude is! num) ||
        (longitude != null && longitude is! num) ||
        rawOrder is! int ||
        data['isActive'] is! bool ||
        (rawGovernorate != null && rawGovernorate is! String) ||
        (rawTransportType != null && rawTransportType is! String) ||
        (rawLineIds != null &&
            (rawLineIds is! List ||
                rawLineIds.any((value) => value is! String))) ||
        (rawTransportTypes != null &&
            (rawTransportTypes is! List ||
                rawTransportTypes.any((value) => value is! String)))) {
      throw FormatException('Invalid stations/${document.id} Firestore data.');
    }
    return AdminStationRecord(
      id: document.id,
      name: data['name'] as String,
      lineId: data['lineId'] as String,
      lineIds: rawLineIds?.cast<String>(),
      lat: latitude?.toDouble(),
      lng: longitude?.toDouble(),
      order: rawOrder,
      isActive: data['isActive'] as bool,
      governorate: rawGovernorate as String?,
      transportType: rawTransportType as String?,
      transportTypes: rawTransportTypes?.cast<String>(),
    );
  }
}

class AdminLineRecord {
  const AdminLineRecord({
    required this.id,
    required this.name,
    required this.mode,
    required this.color,
    required this.isActive,
  });

  final String id;
  final String name;
  final String mode;
  final String color;
  final bool isActive;

  Map<String, Object> toFirestore() => {
    'name': name,
    'mode': mode,
    'transport_type': mode,
    'color': color,
    'isActive': isActive,
    'updatedAt': FieldValue.serverTimestamp(),
  };

  factory AdminLineRecord.fromDocument(
    QueryDocumentSnapshot<Map<String, dynamic>> document,
  ) {
    final data = document.data();
    final transportType = data['transport_type'] ?? data['mode'];
    if (data['name'] is! String ||
        transportType is! String ||
        data['color'] is! String ||
        data['isActive'] is! bool) {
      throw FormatException('Invalid lines/${document.id} Firestore data.');
    }
    return AdminLineRecord(
      id: document.id,
      name: data['name'] as String,
      mode: transportType,
      color: data['color'] as String,
      isActive: data['isActive'] as bool,
    );
  }
}

class FirestoreAdminService {
  FirestoreAdminService(this._firestore);

  final FirebaseFirestore _firestore;

  String? _normalizeStationId(String stationId, {required String operation}) {
    debugPrint('Station ID input for $operation: $stationId');
    final trimmed = stationId.trim();
    final normalized = trimmed.replaceFirst(RegExp(r'^[./]+'), '');
    if (normalized.isEmpty ||
        normalized.contains('.csv') ||
        normalized.contains('/') ||
        normalized.contains(RegExp(r'\s')) ||
        normalized.startsWith('.')) {
      debugPrint(
        'Skipping $operation for invalid station ID: ${stationId.trim()}.',
      );
      return null;
    }
    if (normalized != stationId) {
      debugPrint('Normalized station ID for $operation.');
    }
    return normalized;
  }

  Stream<List<AdminStationRecord>> watchStations() => _firestore
      .collection('stations')
      .orderBy('order')
      .snapshots()
      .map((snapshot) {
        final stations = <AdminStationRecord>[];
        for (final document in snapshot.docs) {
          try {
            stations.add(AdminStationRecord.fromDocument(document));
          } on Object catch (error) {
            debugPrint('Skipping malformed stations/${document.id}: $error');
            continue;
          }
        }
        return stations;
      });

  Stream<List<AdminLineRecord>> watchLines() => _firestore
      .collection('lines')
      .orderBy('name')
      .snapshots()
      .map(
        (snapshot) => snapshot.docs
            .map(AdminLineRecord.fromDocument)
            .toList(growable: false),
      );

  Future<void> saveStation(
    AdminStationRecord station, {
    String? existingId,
  }) async {
    final stationId = existingId == null
        ? null
        : _normalizeStationId(existingId, operation: 'save');
    if (existingId != null && stationId == null) return;
    final stations = _firestore.collection('stations');
    final reference = stationId == null
        ? stations.doc()
        : stations.doc(stationId);
    debugPrint(
      'saveStation Firestore document ID: ${reference.id}; '
      'incoming ID: ${existingId ?? '(generated)'}.',
    );
    await reference.set(station.toFirestore(), SetOptions(merge: true));
  }

  Future<void> deleteStation(String id) async {
    final stationId = _normalizeStationId(id, operation: 'delete');
    if (stationId == null) return;
    debugPrint('deleteStation Firestore document ID: $stationId.');
    await _firestore.collection('stations').doc(stationId).delete();
  }

  Future<void> saveLine(AdminLineRecord line, {String? existingId}) async {
    final reference = existingId == null
        ? _firestore.collection('lines').doc()
        : _firestore.collection('lines').doc(existingId);
    await reference.set(line.toFirestore());
  }

  Future<void> deleteLine(String id) =>
      _firestore.collection('lines').doc(id).delete();
}
