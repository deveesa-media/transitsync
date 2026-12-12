import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/backend_trip.dart';
import '../models/enums.dart';
import 'egypt_governorates.dart';
import '../models/localized_text.dart';
import '../models/network.dart';
import '../models/transit_data.dart';
import '../models/trip.dart';

class TransitFare {
  const TransitFare({
    required this.id,
    required this.fromGovernorateId,
    required this.toGovernorateId,
    required this.fromNameAr,
    required this.toNameAr,
    required this.mode,
    required this.grade,
    required this.price,
    required this.fareDate,
    required this.sourceUrl,
    required this.updatedBy,
    required this.updatedAt,
    this.lastUpdated,
    this.isFromCache = false,
  });

  factory TransitFare.fromFirestore(
    String id,
    Map<String, dynamic> data, {
    bool isFromCache = false,
  }) {
    final fromNameAr =
        _safeFirestoreString(data['from_name_ar'] ?? data['fromNameAr']) ??
        _safeFirestoreString(data['from_station']) ??
        _safeFirestoreString(data['from']) ??
        _safeFirestoreString(data['from_governorate']) ??
        _safeFirestoreString(data['from_governorate_id']) ??
        'Unknown';
    final toNameAr =
        _safeFirestoreString(data['to_name_ar'] ?? data['toNameAr']) ??
        _safeFirestoreString(data['to_station']) ??
        _safeFirestoreString(data['to']) ??
        _safeFirestoreString(data['to_governorate']) ??
        _safeFirestoreString(data['to_governorate_id']) ??
        'Unknown';
    final fromGovernorateId =
        _fareGovernorateId(
          data['from_governorate_id'] ??
              data['fromGovernorateId'] ??
              data['from_governorate'] ??
              data['from_name_ar'] ??
              data['from_station'] ??
              data['from'],
        ) ??
        'unknown';
    final toGovernorateId =
        _fareGovernorateId(
          data['to_governorate_id'] ??
              data['toGovernorateId'] ??
              data['to_governorate'] ??
              data['to_name_ar'] ??
              data['to_station'] ??
              data['to'],
        ) ??
        'unknown';
    final rawMode =
        _safeFirestoreString(
          data['mode'] ?? data['transportType'] ?? data['transport_type'],
        ) ??
        'train';
    final normalizedMode = rawMode.trim().toLowerCase();
    final grade =
        _safeFirestoreString(data['grade'] ?? data['class']) ?? 'Standard';
    final rawPrice = data['price'] ?? data['priceEgp'];
    final parsedPrice = rawPrice is num
        ? rawPrice.toDouble()
        : rawPrice is String
        ? double.tryParse(rawPrice)
        : null;
    final price =
        parsedPrice != null && parsedPrice.isFinite && parsedPrice >= 0
        ? parsedPrice
        : 0.0;
    final sourceUrl =
        _safeFirestoreString(data['source_url'] ?? data['sourceUrl']) ?? '';
    final updatedBy =
        _safeFirestoreString(data['updated_by'] ?? data['updatedBy']) ?? '';
    final updatedAtValue = data['updated_at'] ?? data['updatedAt'];
    final fareDateValue =
        data['fare_date'] ?? data['fareDate'] ?? updatedAtValue;
    return TransitFare(
      id: id,
      fromGovernorateId: fromGovernorateId,
      toGovernorateId: toGovernorateId,
      fromNameAr: fromNameAr,
      toNameAr: toNameAr,
      mode: normalizedMode == 'bus' ? 'metro' : normalizedMode,
      grade: grade,
      price: price,
      fareDate: _readOptionalDate(fareDateValue),
      sourceUrl: sourceUrl,
      updatedBy: updatedBy,
      updatedAt: _readOptionalDate(updatedAtValue),
      lastUpdated: _readOptionalDate(
        data['lastUpdated'] ??
            data['last_updated'] ??
            data['updated_at'] ??
            data['updatedAt'],
      ),
      isFromCache: isFromCache,
    );
  }

  final String id;
  final String fromGovernorateId;
  final String toGovernorateId;
  final String fromNameAr;
  final String toNameAr;
  final String mode;
  final String grade;
  final double price;
  final DateTime? fareDate;
  final String sourceUrl;
  final String updatedBy;
  final DateTime? updatedAt;
  final DateTime? lastUpdated;
  final bool isFromCache;

  bool hasSameFare(TransitFare other) =>
      id == other.id &&
      price == other.price &&
      fareDate == other.fareDate &&
      updatedAt == other.updatedAt &&
      lastUpdated == other.lastUpdated;
}

class FareCollectionSnapshot {
  const FareCollectionSnapshot({
    required this.fares,
    required this.isFromCache,
  });

  final List<TransitFare> fares;
  final bool isFromCache;
}

abstract interface class TransitFirestoreSource {
  Stream<List<TransitStation>> watchStations();
  Stream<List<Station>> watchPassengerStations();
  Stream<List<TransitFare>> watchFares({bool includeDeleted = false});
  Stream<FareCollectionSnapshot> watchFareSnapshots({
    bool includeDeleted = false,
  });
  Stream<List<Map<String, dynamic>>> watchRoutes();
  Stream<List<Map<String, dynamic>>> watchSchedules();
  Stream<TransitDataset> watchDataset();
  Future<TransitDataset> fetchDataset();
  Future<List<BackendTrip>> getTrips(TripQuery query);
  Future<void> saveStation({
    required String? id,
    required Map<String, Object?> fields,
    required String changedBy,
  });
  Future<void> hideStation({required String id, required String changedBy});
  Future<void> saveFare({
    required String? id,
    required String fromGovernorateId,
    required String toGovernorateId,
    required String fromNameAr,
    required String toNameAr,
    required String mode,
    required String grade,
    required double price,
    required DateTime fareDate,
    required String sourceUrl,
    required String changedBy,
  });
  Future<void> deleteFare({required String id, required String changedBy});
}

class FirestoreTransitService implements TransitFirestoreSource {
  FirestoreTransitService(this._firestore);

  final FirebaseFirestore _firestore;

  @override
  Stream<List<TransitStation>> watchStations() => _firestore
      .collection('stations')
      .snapshots(includeMetadataChanges: true)
      .map((snapshot) {
        final stations = <TransitStation>[];
        for (final document in snapshot.docs) {
          final data = document.data();
          if (_isHidden(data)) continue;
          final station = _tryParseFirestoreDocument(
            'stations',
            document.id,
            () => TransitStation.fromFirestore(
              document.id,
              _normalizeTimestamps(data),
            ),
          );
          if (station != null && station.isActive) stations.add(station);
        }
        return stations.toList(growable: false);
      });

  @override
  Stream<List<Station>> watchPassengerStations() => watchStations().map(
    (stations) => stations
        .where(_isPassengerVisibleStation)
        .map(toNetworkStation)
        .toList(growable: false),
  );

  @override
  Stream<List<TransitFare>> watchFares({bool includeDeleted = false}) =>
      watchFareSnapshots(includeDeleted: includeDeleted)
          .map((snapshot) => snapshot.fares);

  @override
  Stream<FareCollectionSnapshot> watchFareSnapshots({
    bool includeDeleted = false,
  }) => _firestore
      .collection('prices')
      .snapshots(includeMetadataChanges: true)
      .map((snapshot) {
        final fares = <TransitFare>[];
        for (final document in snapshot.docs) {
          final data = document.data();
          if (!includeDeleted && data['is_deleted'] == true) continue;
          final fare = _tryParseFirestoreDocument(
            'prices',
            document.id,
            () => TransitFare.fromFirestore(
              document.id,
              _normalizeTimestamps(data),
              isFromCache: snapshot.metadata.isFromCache,
            ),
          );
          if (fare != null) fares.add(fare);
        }
        return FareCollectionSnapshot(
          fares: fares.toList(growable: false),
          isFromCache: snapshot.metadata.isFromCache,
        );
      });

  @override
  Stream<List<Map<String, dynamic>>> watchRoutes() =>
      _watchCollection('routes')
          .map((routes) => routes.where(_isVisibleRoute).toList());

  @override
  Stream<List<Map<String, dynamic>>> watchSchedules() =>
      _watchCollection('schedules');

  @override
  Stream<TransitDataset> watchDataset() {
    final controller = StreamController<TransitDataset>();
    List<TransitStation>? stations;
    List<Map<String, dynamic>>? routes;
    late final StreamSubscription<List<TransitStation>> stationSubscription;
    late final StreamSubscription<List<Map<String, dynamic>>> routeSubscription;

    void emitIfReady() {
      if (stations == null || routes == null || controller.isClosed) return;
      try {
        final parsedRoutes = <TransitRoute>[];
        for (final routeData in routes!) {
          final route = _parseFirestoreRoute(routeData);
          if (route != null) parsedRoutes.add(route);
        }
        controller.add(
          TransitDataset.fromFirestore(
            stations: stations!,
            routes: parsedRoutes,
          ),
        );
      } on Object catch (error, stackTrace) {
        controller.addError(error, stackTrace);
      }
    }

    stationSubscription = watchStations().listen((value) {
      stations = value;
      emitIfReady();
    }, onError: controller.addError);
    routeSubscription = watchRoutes().listen((value) {
      routes = value;
      emitIfReady();
    }, onError: controller.addError);
    controller.onCancel = () async {
      await stationSubscription.cancel();
      await routeSubscription.cancel();
    };
    return controller.stream;
  }

  @override
  Future<TransitDataset> fetchDataset() async {
    final results = await Future.wait([
      _firestore
          .collection('stations')
          .get(const GetOptions(source: Source.serverAndCache)),
      _firestore
          .collection('routes')
          .get(const GetOptions(source: Source.serverAndCache)),
    ]);
    final stations = results[0];
    final routes = results[1];
    final parsedStations = <TransitStation>[];
    for (final document in stations.docs) {
      final data = document.data();
      if (_isHidden(data)) continue;
      final station = _tryParseFirestoreDocument(
        'stations',
        document.id,
        () => TransitStation.fromFirestore(
          document.id,
          _normalizeTimestamps(data),
        ),
      );
      if (station != null &&
          station.isActive &&
          _isPassengerVisibleStation(station)) {
        parsedStations.add(station);
      }
    }

    final parsedRoutes = <TransitRoute>[];
    for (final document in routes.docs) {
      final data = document.data();
      if (!_isVisibleRoute(data)) continue;
      final route = _tryParseFirestoreDocument(
        'routes',
        document.id,
        () =>
            TransitRoute.fromFirestore(document.id, _normalizeTimestamps(data)),
      );
      if (route != null) parsedRoutes.add(route);
    }

    return TransitDataset.fromFirestore(
      stations: parsedStations,
      routes: parsedRoutes,
    );
  }

  @override
  Future<List<BackendTrip>> getTrips(TripQuery query) async {
    final results = await Future.wait([
      _firestore
          .collection('routes')
          .get(const GetOptions(source: Source.serverAndCache)),
      _firestore
          .collection('schedules')
          .get(const GetOptions(source: Source.serverAndCache)),
      _firestore
          .collection('stations')
          .get(const GetOptions(source: Source.serverAndCache)),
    ]);
    final routes = results[0];
    final schedules = results[1];
    final stations = results[2];
    final routeById = <String, Map<String, dynamic>>{
      for (final document in routes.docs)
        if (_isVisibleRoute(document.data()))
          document.id: _normalizeTimestamps(document.data()),
    };
    final stationById = <String, Map<String, dynamic>>{
      for (final document in stations.docs)
        if (!_isHidden(document.data()) &&
            _isPassengerVisibleStationData(document.data()))
          document.id: _normalizeTimestamps(document.data()),
    };
    final matchingRoutes = routeById.entries.where((entry) {
      final route = entry.value;
      return _stringField(route, 'from_station_id', 'fromStationId') ==
              query.fromId &&
          _stringField(route, 'to_station_id', 'toStationId') == query.toId;
    }).toList();
    final result = <BackendTrip>[];
    for (final entry in matchingRoutes) {
      final fromStation = stationById[query.fromId];
      final toStation = stationById[query.toId];
      if (fromStation == null || toStation == null) continue;
      for (final schedule in schedules.docs) {
        final data = _normalizeTimestamps(schedule.data());
        final routeId = _stringField(data, 'route_id', 'routeId');
        if (routeId == null) {
          throw FormatException(
            'Schedule "${schedule.id}" is missing its route reference.',
          );
        }
        if (routeId != entry.key) continue;
        final route = entry.value;
        final line =
            _stringField(data, 'line', 'line_code') ??
            _stringField(route, 'line', 'line_id');
        final duration = data['duration_min'] ?? data['durationMin'];
        final transfers = data['transfers'];
        final departure = data['departure_time'] ?? data['departureTime'];
        if (line == null ||
            duration is! int ||
            transfers is! int ||
            (departure != null && departure is! String)) {
          throw FormatException(
            'Schedule "${schedule.id}" is missing verified trip fields.',
          );
        }
        result.add(
          BackendTrip(
            fromCode: query.fromId,
            fromNameAr: _stationName(fromStation),
            toCode: query.toId,
            toNameAr: _stationName(toStation),
            line: line,
            durationMin: duration,
            transfers: transfers,
            departureTime: departure as String?,
          ),
        );
      }
    }
    return result;
  }

  @override
  Future<void> saveStation({
    required String? id,
    required Map<String, Object?> fields,
    required String changedBy,
  }) async {
    final reference = id == null
        ? _firestore.collection('stations').doc()
        : _firestore.collection('stations').doc(id);
    final history = reference.collection('history').doc();
    await _firestore.runTransaction((transaction) async {
      final snapshot = await transaction.get(reference);
      final before = snapshot.data() ?? <String, dynamic>{};
      final after = <String, Object?>{
        ...fields,
        'updated_by': changedBy,
        'updated_at': FieldValue.serverTimestamp(),
      };
      transaction.set(reference, after, SetOptions(merge: true));
      transaction.set(history, {
        'changed_by': changedBy,
        'changed_at': FieldValue.serverTimestamp(),
        'before': _auditValues(before, fields.keys),
        'after': fields,
      });
    });
  }

  @override
  Future<void> hideStation({
    required String id,
    required String changedBy,
  }) async {
    final reference = _firestore.collection('stations').doc(id);
    final history = reference.collection('history').doc();
    await _firestore.runTransaction((transaction) async {
      final snapshot = await transaction.get(reference);
      if (!snapshot.exists) throw StateError('Station "$id" was not found.');
      final before = snapshot.data()!;
      transaction.update(reference, {
        'is_hidden': true,
        'updated_by': changedBy,
        'updated_at': FieldValue.serverTimestamp(),
      });
      transaction.set(history, {
        'changed_by': changedBy,
        'changed_at': FieldValue.serverTimestamp(),
        'before': {'is_hidden': before['is_hidden']},
        'after': {'is_hidden': true},
      });
    });
  }

  @override
  Future<void> saveFare({
    required String? id,
    required String fromGovernorateId,
    required String toGovernorateId,
    required String fromNameAr,
    required String toNameAr,
    required String mode,
    required String grade,
    required double price,
    required DateTime fareDate,
    required String sourceUrl,
    required String changedBy,
  }) async {
    final reference = id == null
        ? _firestore.collection('prices').doc()
        : _firestore.collection('prices').doc(id);
    final history = reference.collection('history').doc();
    await _firestore.runTransaction((transaction) async {
      final snapshot = await transaction.get(reference);
      final oldPrice = snapshot.data()?['price'];
      final now = FieldValue.serverTimestamp();
      transaction.set(reference, {
        'from_governorate_id': fromGovernorateId,
        'to_governorate_id': toGovernorateId,
        'from_name_ar': fromNameAr,
        'to_name_ar': toNameAr,
        'mode': mode,
        'grade': grade,
        'price': price,
        'fare_date': Timestamp.fromDate(fareDate.toUtc()),
        'source_url': sourceUrl,
        'previous_price': oldPrice,
        'updated_by': changedBy,
        'updated_at': now,
        'lastUpdated': now,
        'is_deleted': false,
      }, SetOptions(merge: true));
      transaction.set(history, {
        'changed_by': changedBy,
        'changed_at': now,
        'previous_price': oldPrice,
        'new_price': price,
        'fare_date': Timestamp.fromDate(fareDate.toUtc()),
        'source_url': sourceUrl,
      });
    });
  }

  @override
  Future<void> deleteFare({
    required String id,
    required String changedBy,
  }) async {
    final reference = _firestore.collection('prices').doc(id);
    final history = reference.collection('history').doc();
    await _firestore.runTransaction((transaction) async {
      final snapshot = await transaction.get(reference);
      if (!snapshot.exists) throw StateError('Price "$id" was not found.');
      final oldPrice = snapshot.data()?['price'];
      final now = FieldValue.serverTimestamp();
      transaction.update(reference, {
        'is_deleted': true,
        'previous_price': oldPrice,
        'updated_by': changedBy,
        'updated_at': now,
        'lastUpdated': now,
      });
      transaction.set(history, {
        'changed_by': changedBy,
        'changed_at': now,
        'previous_price': oldPrice,
        'deleted': true,
      });
    });
  }

  Stream<List<Map<String, dynamic>>> _watchCollection(String collection) =>
      _firestore
          .collection(collection)
          .snapshots(includeMetadataChanges: true)
          .map(
            (snapshot) => snapshot.docs
                .where((document) => document.data()['is_deleted'] != true)
                .map(
                  (document) => {
                    ..._normalizeTimestamps(document.data()),
                    'document_id': document.id,
                    'is_from_cache': snapshot.metadata.isFromCache,
                  },
                )
                .toList(growable: false),
          );
}

Map<String, dynamic> _normalizeTimestamps(
  Map<String, dynamic> value,
) => value.map((key, item) {
  if (item is Timestamp) return MapEntry(key, item.toDate().toIso8601String());
  if (item is Map<String, dynamic>) {
    return MapEntry(key, _normalizeTimestamps(item));
  }
  if (item is List) {
    return MapEntry(
      key,
      item
          .map(
            (entry) =>
                entry is Timestamp ? entry.toDate().toIso8601String() : entry,
          )
          .toList(growable: false),
    );
  }
  return MapEntry(key, item);
});

String? _safeFirestoreString(Object? value) =>
    value is String && value.trim().isNotEmpty ? value.trim() : null;

DateTime? _readOptionalDate(Object? value) {
  if (value is Timestamp) return value.toDate();
  if (value is DateTime) return value;
  if (value is String) {
    return DateTime.tryParse(value);
  }
  return null;
}

T? _tryParseFirestoreDocument<T>(
  String collection,
  String documentId,
  T Function() parse,
) {
  try {
    return parse();
  } on Object catch (_) {
    return null;
  }
}

TransitRoute? _parseFirestoreRoute(Map<String, dynamic> data) {
  final documentId = data['document_id'];
  if (documentId is! String || documentId.trim().isEmpty) {
    return null;
  }
  return _tryParseFirestoreDocument(
    'routes',
    documentId,
    () => TransitRoute.fromFirestore(documentId, data),
  );
}

bool _isHidden(Map<String, dynamic> data) =>
    data['is_hidden'] == true || data['isHidden'] == true;

bool _isVisibleRoute(Map<String, dynamic> data) {
  if (data['needs_review'] == true || data['route_only'] == true) return false;
  final mode =
      data['transport_type'] ??
      data['transportType'] ??
      data['mode'] ??
      data['types'];
  return _isPassengerVisibleModeValue(mode);
}

bool _isPassengerVisibleModeValue(Object? value) {
  if (value is Iterable) {
    return !value.any((item) => !_isPassengerVisibleModeValue(item));
  }
  if (value is! String) return true;
  final mode = value.trim().toLowerCase().replaceAll('-', '_');
  return mode != 'tram' &&
      mode != 'ferry' &&
      mode != 'cta' &&
      mode != 'tram_ferry';
}

bool _isPassengerVisibleStation(TransitStation station) => !station.types.any(
  (type) =>
      type == TransportType.tram ||
      type == TransportType.ferry ||
      type == TransportType.cta,
);

bool _isPassengerVisibleStationData(Map<String, dynamic> data) {
  final types = data['types'] ?? data['modes'];
  if (types != null && !_isPassengerVisibleModeValue(types)) return false;
  final mode = data['transportType'] ?? data['transport_type'];
  return _isPassengerVisibleModeValue(mode);
}

Map<String, dynamic> _auditValues(
  Map<String, dynamic> before,
  Iterable<String> fields,
) => {for (final field in fields) field: before[field]};

String? _stringField(
  Map<String, dynamic> data,
  String key,
  String alternateKey,
) {
  final value = data[key] ?? data[alternateKey];
  return value is String ? value : null;
}

String _stationName(Map<String, dynamic> data) {
  final ar = data['name_ar'];
  if (ar is String && ar.isNotEmpty) return ar;
  final names = data['name'];
  if (names is Map<String, dynamic> && names['ar'] is String) {
    return names['ar'] as String;
  }
  if (names is String && names.trim().isNotEmpty) return names;
  final english = data['name_en'] ?? data['english_name'];
  return english is String && english.trim().isNotEmpty ? english : 'Unknown';
}

Station toNetworkStation(TransitStation station) {
  final governorate = _governorateId(station.governorate) ?? '';
  return Station(
    id: station.id,
    name: LocalizedText({'ar': station.nameAr, 'en': station.nameEn}),
    governorateId: governorate,
    city: station.city,
    region: station.region,
    metroLines: station.metroLines,
    latitude: station.lat,
    longitude: station.lng,
    hasCoordinates: station.hasCoordinates,
    modes: station.types.map(_toTransitMode).toList(growable: false),
    source: station.source,
    lit: station.lit,
    verificationStatus: station.verificationStatus,
    isDemo: station.isDemo,
  );
}

String? _governorateId(String value) {
  final normalized = value.trim().toLowerCase();
  for (final governorate in egyptGovernorates) {
    if (normalized == governorate.id ||
        normalized == governorate.name.of('en').toLowerCase() ||
        normalized == governorate.name.of('ar').toLowerCase()) {
      return governorate.id;
    }
  }
  return null;
}

String? _fareGovernorateId(Object? value) {
  if (value is! String || value.trim().isEmpty) return null;
  final normalized = value.trim();
  return _governorateId(normalized) ?? normalized.toLowerCase();
}

TransitMode _toTransitMode(TransportType type) => switch (type) {
  TransportType.metro => TransitMode.metro,
  TransportType.train => TransitMode.train,
  TransportType.monorail => TransitMode.monorail,
  TransportType.electricTrain => TransitMode.electricTrain,
  TransportType.lrt => TransitMode.electricTrain,
  TransportType.brt => TransitMode.brt,
  TransportType.cta => TransitMode.tram,
  TransportType.tram => TransitMode.tram,
  TransportType.bus => TransitMode.metro,
  TransportType.ferry => TransitMode.ferry,
};
