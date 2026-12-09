import 'dart:math' as math;

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../core/utils/arabic_normalize.dart';

class StationAutoMergePair {
  const StationAutoMergePair({
    required this.canonical,
    required this.alias,
    required this.distanceMeters,
  });

  final StationDuplicateCandidate canonical;
  final StationDuplicateCandidate alias;
  final double distanceMeters;
}

class StationBulkMergeResult {
  const StationBulkMergeResult({
    required this.autoMergedCount,
    required this.failures,
    required this.remainingCandidates,
  });

  final int autoMergedCount;
  final List<String> failures;
  final List<StationDuplicateCandidate> remainingCandidates;
}

class StationDuplicateCandidate {
  const StationDuplicateCandidate({
    required this.id,
    required this.name,
    this.englishName,
    required this.governorate,
    required this.lat,
    required this.lng,
    this.source,
    this.osmElementType,
    this.coordinateAccuracyMeters,
    this.isHidden = false,
  });

  final String id;
  final String? name;
  final String? englishName;
  final String? governorate;
  final double? lat;
  final double? lng;
  final String? source;
  final String? osmElementType;
  final double? coordinateAccuracyMeters;
  final bool isHidden;

  factory StationDuplicateCandidate.fromDocument(
    QueryDocumentSnapshot<Map<String, dynamic>> document,
  ) => StationDuplicateCandidate.fromData(document.id, document.data());

  factory StationDuplicateCandidate.fromData(
    String id,
    Map<String, dynamic> data,
  ) {
    final rawName = data['name'];
    final localizedName = rawName is Map ? rawName['ar'] : null;
    final rawEnglishName =
        data['name_en'] ??
        data['english_name'] ??
        (rawName is Map ? rawName['en'] : null);
    final rawGovernorate =
        data['governorate'] ??
        data['governorate_name'] ??
        data['governorate_id'];
    final localizedGovernorate = rawGovernorate is Map
        ? rawGovernorate['ar']
        : rawGovernorate;
    final rawLatitude = data['lat'];
    final rawLongitude = data['lng'];
    final rawAccuracy = data['coordinate_accuracy_m'] ?? data['accuracy_m'];
    final rawArabicName =
        data['name_ar'] ?? (rawName is String ? rawName : localizedName);

    return StationDuplicateCandidate(
      id: id,
      name: rawArabicName is String ? rawArabicName : null,
      englishName: rawEnglishName is String ? rawEnglishName : null,
      governorate: localizedGovernorate is String ? localizedGovernorate : null,
      lat: rawLatitude is num ? rawLatitude.toDouble() : null,
      lng: rawLongitude is num ? rawLongitude.toDouble() : null,
      source: data['source'] is String ? data['source'] as String : null,
      osmElementType: data['osm_element_type'] is String
          ? data['osm_element_type'] as String
          : null,
      coordinateAccuracyMeters: rawAccuracy is num && rawAccuracy >= 0
          ? rawAccuracy.toDouble()
          : null,
      isHidden: data['is_hidden'] == true || data['isHidden'] == true,
    );
  }
}

class AdminStationRecord {
  const AdminStationRecord({
    required this.id,
    required this.name,
    this.englishName,
    required this.lineId,
    this.lineIds,
    required this.lat,
    required this.lng,
    required this.order,
    required this.isActive,
    this.region,
    this.governorate,
    this.city,
    this.transportType,
    this.transportTypes,
    this.coordPending = false,
    this.source,
    this.status,
    this.verified,
  });

  final String id;
  final String name;
  final String? englishName;
  final String lineId;
  final List<String>? lineIds;
  final double? lat;
  final double? lng;
  final int order;
  final bool isActive;
  final String? region;
  final String? governorate;
  final String? city;
  final String? transportType;
  final List<String>? transportTypes;
  final bool coordPending;
  final String? source;
  final String? status;
  final bool? verified;

  bool get needsCoordinates => coordPending || lat == null || lng == null;

  AdminStationRecord withCoordinates({
    required double latitude,
    required double longitude,
  }) => AdminStationRecord(
    id: id,
    name: name,
    englishName: englishName,
    lineId: lineId,
    lineIds: lineIds,
    lat: latitude,
    lng: longitude,
    order: order,
    isActive: isActive,
    region: region,
    governorate: governorate,
    city: city,
    transportType: transportType,
    transportTypes: transportTypes,
    coordPending: false,
    source: source,
    status: 'verified',
    verified: true,
  );

  Map<String, Object?> toFirestore() => {
    'name': name,
    if (englishName != null) 'name_en': englishName,
    'lineId': lineId,
    if (lineIds != null) 'lineIds': lineIds,
    'lat': lat,
    'lng': lng,
    'order': order,
    'StationOrder': order,
    'isActive': isActive,
    'region': region ?? '',
    'governorate': governorate ?? '',
    'city': city ?? '',
    'coord_pending': needsCoordinates,
    if (transportType != null) 'transportType': transportType,
    if (transportTypes != null) 'transportTypes': transportTypes,
    if (source != null) 'source': source,
    if (status != null) 'status': status,
    if (verified != null) 'verified': verified,
    'updatedAt': FieldValue.serverTimestamp(),
  };

  factory AdminStationRecord.fromDocument(
    QueryDocumentSnapshot<Map<String, dynamic>> document,
  ) {
    final data = document.data();
    final rawName = data['name'];
    final localizedName = rawName is Map ? rawName : const <String, dynamic>{};
    final name = rawName is String ? rawName : localizedName['ar'];
    final englishName =
        data['name_en'] ?? data['english_name'] ?? localizedName['en'];
    final latitude = data['lat'];
    final longitude = data['lng'];
    final rawOrder = data['order'] ?? data['StationOrder'];
    final rawLineIds = data['lineIds'];
    final rawRegion = data['region'];
    final rawGovernorate = data['governorate'];
    final rawCity = data['city'];
    final rawTransportType = data['transportType'];
    final rawTransportTypes = data['transportTypes'];
    final rawCoordPending = data['coord_pending'];
    if (name is! String ||
        (englishName != null && englishName is! String) ||
        data['lineId'] is! String ||
        (latitude != null && latitude is! num) ||
        (longitude != null && longitude is! num) ||
        rawOrder is! int ||
        data['isActive'] is! bool ||
        (rawRegion != null && rawRegion is! String) ||
        (rawGovernorate != null && rawGovernorate is! String) ||
        (rawCity != null && rawCity is! String) ||
        (rawTransportType != null && rawTransportType is! String) ||
        (rawCoordPending != null && rawCoordPending is! bool) ||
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
      name: name,
      englishName: englishName as String?,
      lineId: data['lineId'] as String,
      lineIds: rawLineIds?.cast<String>(),
      lat: latitude?.toDouble(),
      lng: longitude?.toDouble(),
      order: rawOrder,
      isActive: data['isActive'] as bool,
      region: rawRegion as String?,
      governorate: rawGovernorate as String?,
      city: rawCity as String?,
      transportType: rawTransportType as String?,
      transportTypes: rawTransportTypes?.cast<String>(),
      coordPending:
          (rawCoordPending as bool?) ?? (latitude == null || longitude == null),
      source: data['source'] as String?,
      status: data['status'] as String?,
      verified: data['verified'] as bool?,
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

  Future<int?> countTrips() async {
    final snapshot = await _firestore.collection('trips').count().get();
    return snapshot.count;
  }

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

  Stream<List<StationDuplicateCandidate>> watchStationDuplicateCandidates() =>
      _firestore
          .collection('stations')
          .snapshots()
          .map(
            (snapshot) => snapshot.docs
                .map(StationDuplicateCandidate.fromDocument)
                .toList(growable: false),
          );

  Future<List<StationDuplicateCandidate>> fetchStationDuplicateCandidates() =>
      _firestore
          .collection('stations')
          .get()
          .then(
            (snapshot) => snapshot.docs
                .map(StationDuplicateCandidate.fromDocument)
                .toList(growable: false),
          );

  Future<StationBulkMergeResult> mergeStationAliases({
    required List<StationAutoMergePair> merges,
    required Set<String> seedIds,
    required String changedBy,
  }) async {
    var mergedCount = 0;
    final failures = <String>[];
    final stations = _firestore.collection('stations');

    for (final merge in merges) {
      try {
        final merged = await _firestore.runTransaction<bool>((
          transaction,
        ) async {
          final canonicalReference = stations.doc(merge.canonical.id);
          final aliasReference = stations.doc(merge.alias.id);
          final canonicalSnapshot = await transaction.get(canonicalReference);
          final aliasSnapshot = await transaction.get(aliasReference);
          final canonicalData = canonicalSnapshot.data();
          final aliasData = aliasSnapshot.data();
          if (canonicalData == null || aliasData == null) {
            throw StateError('إحدى المحطتين لم تعد موجودة.');
          }

          final canonical = StationDuplicateCandidate.fromData(
            canonicalSnapshot.id,
            canonicalData,
          );
          final alias = StationDuplicateCandidate.fromData(
            aliasSnapshot.id,
            aliasData,
          );
          if (!seedIds.contains(canonical.id) ||
              !seedIds.contains(alias.id) ||
              canonical.isHidden ||
              alias.isHidden ||
              canonical.name == null ||
              canonical.name!.trim().isEmpty ||
              canonical.name != alias.name ||
              compareStationCoordinateQuality(canonical, alias) > 0 ||
              normalizeArabic(canonical.governorate ?? '') !=
                  normalizeArabic(alias.governorate ?? '') ||
              _coordinateDistanceMeters(canonical, alias) >= 100) {
            return false;
          }

          final historyReference = aliasReference.collection('history').doc();
          transaction.update(aliasReference, {
            'is_hidden': true,
            'updatedAt': FieldValue.serverTimestamp(),
          });
          transaction.set(historyReference, {
            'changed_by': changedBy,
            'changed_at': FieldValue.serverTimestamp(),
            'before': {'is_hidden': aliasData['is_hidden']},
            'after': {
              'is_hidden': true,
              'alias_of': canonical.id,
              'name': alias.name,
              'coordinates': {'lat': alias.lat, 'lng': alias.lng},
            },
          });
          return true;
        });
        if (merged) {
          mergedCount++;
        } else {
          failures.add(
            '${merge.alias.name ?? merge.alias.id}: تغير السجل قبل الدمج؛ '
            'يحتاج مراجعة.',
          );
        }
      } on Object catch (error) {
        failures.add(
          '${merge.alias.name ?? merge.alias.id} '
          '(${merge.alias.id}): $error',
        );
      }
    }

    return StationBulkMergeResult(
      autoMergedCount: mergedCount,
      failures: List.unmodifiable(failures),
      remainingCandidates: await fetchStationDuplicateCandidates(),
    );
  }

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

double _coordinateDistanceMeters(
  StationDuplicateCandidate first,
  StationDuplicateCandidate second,
) {
  if (first.lat == null ||
      first.lng == null ||
      second.lat == null ||
      second.lng == null ||
      !first.lat!.isFinite ||
      !first.lng!.isFinite ||
      !second.lat!.isFinite ||
      !second.lng!.isFinite ||
      first.lat! < -90 ||
      first.lat! > 90 ||
      second.lat! < -90 ||
      second.lat! > 90 ||
      first.lng! < -180 ||
      first.lng! > 180 ||
      second.lng! < -180 ||
      second.lng! > 180) {
    return double.infinity;
  }
  const earthRadiusMeters = 6371000.0;
  double radians(double degrees) => degrees * math.pi / 180;
  final firstLatitude = radians(first.lat!);
  final secondLatitude = radians(second.lat!);
  final latitudeDelta = secondLatitude - firstLatitude;
  final longitudeDelta = radians(second.lng! - first.lng!);
  final haversine =
      math.pow(math.sin(latitudeDelta / 2), 2) +
      math.cos(firstLatitude) *
          math.cos(secondLatitude) *
          math.pow(math.sin(longitudeDelta / 2), 2);
  return 2 *
      earthRadiusMeters *
      math.asin(math.sqrt(haversine.clamp(0.0, 1.0).toDouble()));
}

int compareStationCoordinateQuality(
  StationDuplicateCandidate first,
  StationDuplicateCandidate second,
) {
  final firstAccuracy = first.coordinateAccuracyMeters;
  final secondAccuracy = second.coordinateAccuracyMeters;
  if (firstAccuracy != null || secondAccuracy != null) {
    if (firstAccuracy == null) return 1;
    if (secondAccuracy == null) return -1;
    final accuracyComparison = firstAccuracy.compareTo(secondAccuracy);
    if (accuracyComparison != 0) return accuracyComparison;
  }

  final sourceComparison = _sourcePriority(second.source)
      .compareTo(_sourcePriority(first.source));
  if (sourceComparison != 0) return sourceComparison;

  final geometryComparison = _osmGeometryPriority(second.osmElementType)
      .compareTo(_osmGeometryPriority(first.osmElementType));
  if (geometryComparison != 0) return geometryComparison;
  return first.id.compareTo(second.id);
}

int _sourcePriority(String? source) => switch (source) {
  'official' => 4,
  'google_maps' => 3,
  'open_data' => 2,
  'osm' => 1,
  _ => 0,
};

int _osmGeometryPriority(String? elementType) => switch (elementType) {
  'node' => 3,
  'way' => 2,
  'relation' => 1,
  _ => 0,
};
