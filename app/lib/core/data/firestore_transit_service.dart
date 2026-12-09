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
    final fromGovernorateId =
        data['from_governorate_id'] ?? data['fromGovernorateId'];
    final toGovernorateId =
        data['to_governorate_id'] ?? data['toGovernorateId'];
    final fromNameAr = data['from_name_ar'] ?? data['from'];
    final toNameAr = data['to_name_ar'] ?? data['to'];
    final mode = data['mode'];
    final grade = data['grade'];
    final price = data['price'];
    final sourceUrl = data['source_url'] ?? data['sourceUrl'];
    final updatedBy = data['updated_by'] ?? data['updatedBy'];
    if (fromGovernorateId is! String ||
        toGovernorateId is! String ||
        fromNameAr is! String ||
        toNameAr is! String ||
        mode is! String ||
        grade is! String ||
        price is! num ||
        sourceUrl is! String ||
        updatedBy is! String) {
      throw FormatException('Price "$id" has invalid Firestore fields.');
    }
    return TransitFare(
      id: id,
      fromGovernorateId: fromGovernorateId,
      toGovernorateId: toGovernorateId,
      fromNameAr: fromNameAr,
      toNameAr: toNameAr,
      mode: mode,
      grade: grade,
      price: price.toDouble(),
      fareDate: _readDate(data['fare_date'] ?? data['fareDate'], 'fare_date'),
      sourceUrl: sourceUrl,
      updatedBy: updatedBy,
      updatedAt: _readOptionalDate(
        data['updated_at'] ?? data['updatedAt'],
        'updated_at',
      ),
      lastUpdated: _readOptionalDate(
        data['lastUpdated'] ??
            data['last_updated'] ??
            data['updated_at'] ??
            data['updatedAt'],
        'lastUpdated',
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
  final DateTime fareDate;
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

abstract interface class TransitFirestoreSource {
  Stream<List<TransitStation>> watchStations();
  Stream<List<Station>> watchPassengerStations();
  Stream<List<TransitFare>> watchFares({bool includeDeleted = false});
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
      .map(
        (snapshot) => snapshot.docs
            .where((document) => !_isHidden(document.data()))
            .map(
              (document) => TransitStation.fromFirestore(
                document.id,
                _normalizeTimestamps(document.data()),
              ),
            )
            .toList(growable: false),
      );

  @override
  Stream<List<Station>> watchPassengerStations() => watchStations().map(
    (stations) => stations.map(toNetworkStation).toList(),
  );

  @override
  Stream<List<TransitFare>> watchFares({bool includeDeleted = false}) =>
      _firestore
          .collection('prices')
          .snapshots(includeMetadataChanges: true)
          .map(
            (snapshot) => snapshot.docs
                .where(
                  (document) =>
                      includeDeleted || document.data()['is_deleted'] != true,
                )
                .map(
                  (document) => TransitFare.fromFirestore(
                    document.id,
                    _normalizeTimestamps(document.data()),
                    isFromCache: snapshot.metadata.isFromCache,
                  ),
                )
                .toList(growable: false),
          );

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
        controller.add(
          TransitDataset.fromFirestore(
            stations: stations!,
            routes: [
              for (final route in routes!)
                TransitRoute.fromFirestore(
                  route['document_id'] as String,
                  route,
                ),
            ],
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
    return TransitDataset.fromFirestore(
      stations: stations.docs
          .where((document) => !_isHidden(document.data()))
          .map(
            (document) => TransitStation.fromFirestore(
              document.id,
              _normalizeTimestamps(document.data()),
            ),
          ),
      routes: routes.docs
          .where((document) => _isVisibleRoute(document.data()))
          .map(
            (document) => TransitRoute.fromFirestore(
              document.id,
              _normalizeTimestamps(document.data()),
            ),
          ),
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
        if (!_isHidden(document.data()))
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

DateTime _readDate(Object? value, String field) {
  if (value is Timestamp) return value.toDate();
  if (value is DateTime) return value;
  if (value is String) {
    final date = DateTime.tryParse(value);
    if (date != null) return date;
  }
  throw FormatException('Price document has invalid $field.');
}

DateTime? _readOptionalDate(Object? value, String field) {
  if (value == null) return null;
  return _readDate(value, field);
}

bool _isHidden(Map<String, dynamic> data) =>
    data['is_hidden'] == true || data['isHidden'] == true;

bool _isVisibleRoute(Map<String, dynamic> data) =>
    data['needs_review'] != true && data['route_only'] != true;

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
  throw const FormatException('Station record has no Arabic name.');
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

TransitMode _toTransitMode(TransportType type) => switch (type) {
  TransportType.metro => TransitMode.metro,
  TransportType.train => TransitMode.train,
  TransportType.monorail => TransitMode.monorail,
  TransportType.electricTrain => TransitMode.electricTrain,
  TransportType.lrt => TransitMode.electricTrain,
  TransportType.brt => TransitMode.brt,
  TransportType.cta => TransitMode.bus,
  TransportType.tram => TransitMode.tram,
  TransportType.bus => TransitMode.bus,
  TransportType.ferry => TransitMode.ferry,
};
