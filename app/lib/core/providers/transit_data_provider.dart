import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

import '../data/firestore_transit_service.dart';
import '../models/backend_trip.dart';
import '../models/gtfs_metro_station.dart';
import '../models/network.dart';
import '../models/trip.dart';
import '../models/transit_data.dart';
import '../services/api_service.dart';
import '../services/station_service.dart';
import '../services/trips_api_service.dart';
import 'settings_provider.dart';

const _offlineCacheUpdatedAtKey = 'transitsync.offline_cache_updated_at.v1';

class OfflineCacheUpdatedAtNotifier extends Notifier<DateTime?> {
  @override
  DateTime? build() => DateTime.tryParse(
    ref.watch(sharedPreferencesProvider).getString(_offlineCacheUpdatedAtKey) ??
        '',
  );

  Future<void> recordUpdate(DateTime updatedAt) async {
    final value = updatedAt.toUtc();
    final saved = await ref
        .read(sharedPreferencesProvider)
        .setString(_offlineCacheUpdatedAtKey, value.toIso8601String());
    if (!saved) throw StateError('Could not save the offline cache timestamp');
    state = value;
  }
}

final offlineCacheUpdatedAtProvider =
    NotifierProvider<OfflineCacheUpdatedAtNotifier, DateTime?>(
      OfflineCacheUpdatedAtNotifier.new,
    );

/// Screens never create an [ApiService] themselves. They read this provider.
final apiServiceProvider = Provider<ApiService>((ref) {
  return ApiService();
});

final stationServiceProvider = Provider<StationService>(
  (ref) => StationService(),
);

final backendTransitDataSourceProvider = Provider<TransitFirestoreSource>((
  ref,
) {
  final client = http.Client();
  ref.onDispose(client.close);
  return _BackendTransitDataSource(
    apiService: ref.watch(apiServiceProvider),
    tripsApiService: TripsApiService(client: client),
  );
});

final firestoreTransitServiceProvider = Provider<TransitFirestoreSource>((ref) {
  final backend = ref.watch(backendTransitDataSourceProvider);
  if (Firebase.apps.isEmpty) return backend;

  try {
    return _FirestoreTransitSourceWithFallback(
      primary: FirestoreTransitService(FirebaseFirestore.instance),
      fallback: backend,
    );
  } on Object catch (error, stackTrace) {
    debugPrint(
      'Firebase transit data is unavailable; using the backend: '
      '$error\n$stackTrace',
    );
    return backend;
  }
});

/// Uses Firebase when initialized and falls back to backend reads otherwise.
final stationDatasetProvider = FutureProvider<TransitDataset>((ref) async {
  try {
    return await ref.watch(apiServiceProvider).fetchDataset();
  } on Object catch (error, stackTrace) {
    debugPrint(
      'Passenger FINAL dataset is unavailable; using an empty dataset: '
      '$error\n$stackTrace',
    );
    return TransitDataset(
      stations: const [],
      lines: const [],
      routes: const [],
    );
  }
});
final firestoreStationsProvider = StreamProvider<List<TransitStation>>(
  (ref) => ref.watch(firestoreTransitServiceProvider).watchStations(),
);
final firestoreRoutesProvider = StreamProvider<List<Map<String, dynamic>>>(
  (ref) => ref.watch(firestoreTransitServiceProvider).watchRoutes(),
);
final firestoreSchedulesProvider = StreamProvider<List<Map<String, dynamic>>>(
  (ref) => ref.watch(firestoreTransitServiceProvider).watchSchedules(),
);

final transitDatasetProvider = FutureProvider<TransitDataset>(
  (ref) => ref.watch(stationDatasetProvider.future),
);
final localTransitDatasetProvider = FutureProvider<TransitDataset>(
  (ref) => ref.watch(stationDatasetProvider.future),
);

final mapReferenceDatasetProvider = FutureProvider<TransitDataset>(
  (ref) => ref.watch(apiServiceProvider).fetchDataset(),
  retry: (_, _) => null,
);

final gtfsMetroStationsProvider = FutureProvider<List<GtfsMetroStation>>((
  ref,
) async {
  final dataset = await ref.watch(stationDatasetProvider.future);
  return dataset.stations
      .where(
        (station) =>
            station.types.contains(TransportType.metro) &&
            station.hasCoordinates &&
            station.metroLines.isNotEmpty,
      )
      .map(
        (station) => GtfsMetroStation(
          id: station.id,
          nameAr: station.nameAr,
          nameEn: station.nameEn,
          line: station.metroLines.first,
          latitude: station.lat,
          longitude: station.lng,
        ),
      )
      .toList(growable: false);
});

class _BackendTransitDataSource implements TransitFirestoreSource {
  const _BackendTransitDataSource({
    required this._apiService,
    required this._tripsApiService,
  });

  final ApiService _apiService;
  final TripsApiService _tripsApiService;

  Future<List<TransitStation>> _loadStations() async {
    return (await _apiService.fetchDataset()).stations;
  }

  @override
  Stream<List<TransitStation>> watchStations() =>
      Stream.fromFuture(_loadStations());

  @override
  Stream<List<Station>> watchPassengerStations() => Stream.fromFuture(
    _loadStations().then(
      (stations) => stations.map(toNetworkStation).toList(growable: false),
    ),
  );

  @override
  Stream<List<TransitFare>> watchFares({bool includeDeleted = false}) =>
      Stream.value(const []);

  @override
  Stream<List<Map<String, dynamic>>> watchRoutes() => Stream.value(const []);

  @override
  Stream<List<Map<String, dynamic>>> watchSchedules() => Stream.value(const []);

  @override
  Stream<TransitDataset> watchDataset() => Stream.fromFuture(fetchDataset());

  @override
  Future<TransitDataset> fetchDataset() async {
    return _apiService.fetchDataset();
  }

  @override
  Future<List<BackendTrip>> getTrips(TripQuery query) =>
      _tripsApiService.getTrips(query);

  @override
  Future<void> saveStation({
    required String? id,
    required Map<String, Object?> fields,
    required String changedBy,
  }) => _firebaseRequired();

  @override
  Future<void> hideStation({required String id, required String changedBy}) =>
      _firebaseRequired();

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
  }) => _firebaseRequired();

  @override
  Future<void> deleteFare({required String id, required String changedBy}) =>
      _firebaseRequired();

  Future<void> _firebaseRequired() => Future.error(
    StateError('Firebase is required for this write operation.'),
  );
}

class _FirestoreTransitSourceWithFallback implements TransitFirestoreSource {
  const _FirestoreTransitSourceWithFallback({
    required this._primary,
    required this._fallback,
  });

  final TransitFirestoreSource _primary;
  final TransitFirestoreSource _fallback;

  Stream<T> _streamWithFallback<T>(
    String operation,
    Stream<T> Function() primary,
    Stream<T> Function() fallback,
  ) async* {
    try {
      await for (final value in primary()) {
        yield value;
      }
    } on Object catch (error, stackTrace) {
      debugPrint(
        'Firestore $operation failed; using the backend: $error\n$stackTrace',
      );
      yield* fallback();
    }
  }

  Future<T> _futureWithFallback<T>(
    String operation,
    Future<T> Function() primary,
    Future<T> Function() fallback,
  ) async {
    try {
      return await primary();
    } on Object catch (error, stackTrace) {
      debugPrint(
        'Firestore $operation failed; using the backend: $error\n$stackTrace',
      );
      return fallback();
    }
  }

  Future<void> _write(String operation, Future<void> Function() write) async {
    try {
      await write();
    } on Object catch (error, stackTrace) {
      debugPrint('Firestore $operation failed: $error\n$stackTrace');
      rethrow;
    }
  }

  @override
  Stream<List<TransitStation>> watchStations() async* {
    try {
      await for (final stations in _primary.watchStations()) {
        final master = await _fallback.fetchDataset();
        yield _mergeTransitStations(master.stations, stations);
      }
    } on Object catch (error, stackTrace) {
      debugPrint('Firestore station stream failed: $error\n$stackTrace');
      yield* _fallback.watchStations();
    }
  }

  @override
  Stream<List<Station>> watchPassengerStations() => watchStations().map(
    (stations) => stations.map(toNetworkStation).toList(),
  );

  @override
  Stream<List<TransitFare>> watchFares({bool includeDeleted = false}) =>
      _streamWithFallback(
        'fare stream',
        () => _primary.watchFares(includeDeleted: includeDeleted),
        () => _fallback.watchFares(includeDeleted: includeDeleted),
      );

  @override
  Stream<List<Map<String, dynamic>>> watchRoutes() => _streamWithFallback(
    'route stream',
    _primary.watchRoutes,
    _fallback.watchRoutes,
  );

  @override
  Stream<List<Map<String, dynamic>>> watchSchedules() => _streamWithFallback(
    'schedule stream',
    _primary.watchSchedules,
    _fallback.watchSchedules,
  );

  @override
  Stream<TransitDataset> watchDataset() async* {
    final master = await _fallback.fetchDataset();
    try {
      await for (final dataset in _primary.watchDataset()) {
        yield _mergeTransitDatasets(master, dataset);
      }
    } on Object catch (error, stackTrace) {
      debugPrint('Firestore dataset stream failed: $error\n$stackTrace');
      yield master;
    }
  }

  @override
  Future<TransitDataset> fetchDataset() async {
    final master = await _fallback.fetchDataset();
    final firestore = await _futureWithFallback(
      'dataset request',
      _primary.fetchDataset,
      () async => master,
    );
    return _mergeTransitDatasets(master, firestore);
  }

  @override
  Future<List<BackendTrip>> getTrips(TripQuery query) => _futureWithFallback(
    'trip request',
    () => _primary.getTrips(query),
    () => _fallback.getTrips(query),
  );

  @override
  Future<void> saveStation({
    required String? id,
    required Map<String, Object?> fields,
    required String changedBy,
  }) => _write(
    'station save',
    () => _primary.saveStation(id: id, fields: fields, changedBy: changedBy),
  );

  @override
  Future<void> hideStation({required String id, required String changedBy}) =>
      _write(
        'station hide',
        () => _primary.hideStation(id: id, changedBy: changedBy),
      );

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
  }) => _write(
    'fare save',
    () => _primary.saveFare(
      id: id,
      fromGovernorateId: fromGovernorateId,
      toGovernorateId: toGovernorateId,
      fromNameAr: fromNameAr,
      toNameAr: toNameAr,
      mode: mode,
      grade: grade,
      price: price,
      fareDate: fareDate,
      sourceUrl: sourceUrl,
      changedBy: changedBy,
    ),
  );

  @override
  Future<void> deleteFare({required String id, required String changedBy}) =>
      _write(
        'fare delete',
        () => _primary.deleteFare(id: id, changedBy: changedBy),
      );
}

List<TransitStation> _mergeTransitStations(
  Iterable<TransitStation> master,
  Iterable<TransitStation> updates,
) {
  final stationsById = {for (final station in master) station.id: station};
  for (final station in updates) {
    stationsById[station.id] = station;
  }
  return stationsById.values.toList(growable: false);
}

TransitDataset _mergeTransitDatasets(
  TransitDataset master,
  TransitDataset updates,
) {
  final stations = _mergeTransitStations(master.stations, updates.stations);
  final meta = master.meta;
  return TransitDataset(
    meta: meta == null
        ? null
        : TransitMeta(
            schemaVersion: meta.schemaVersion,
            datasetId: meta.datasetId,
            generatedAt: meta.generatedAt,
            sources: meta.sources,
            stationCount: stations.length,
            lineCount: master.lines.length,
            routeCount: updates.routes.isEmpty
                ? master.routes.length
                : updates.routes.length,
          ),
    stations: stations,
    lines: master.lines,
    routes: updates.routes.isEmpty ? master.routes : updates.routes,
  );
}
