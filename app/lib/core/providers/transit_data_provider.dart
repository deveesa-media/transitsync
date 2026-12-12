import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/firestore_transit_service.dart';
import '../models/gtfs_metro_station.dart';
import '../models/transit_data.dart';
import '../services/api_service.dart';
import '../services/station_service.dart';
import '../utils/non_fatal_error.dart';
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

final firestoreTransitServiceProvider = Provider<TransitFirestoreSource>((ref) {
  if (Firebase.apps.isEmpty) {
    throw StateError('Firebase must be initialized to load transit data.');
  }
  return FirestoreTransitService(FirebaseFirestore.instance);
});

/// Loads the bundled FINAL dataset without requiring an API server.
final stationDatasetProvider = FutureProvider<TransitDataset>((ref) async {
  try {
    return _passengerVisibleDataset(
      await ref.watch(apiServiceProvider).fetchDataset(),
    );
  } on Object catch (error) {
    reportNonFatalError(error, operation: 'Loading the station dataset');
    return _passengerVisibleDataset(
      TransitDataset(stations: const [], lines: const [], routes: const []),
    );
  }
});

bool _isPassengerTransportType(TransportType type) =>
    type != TransportType.cta &&
    type != TransportType.tram &&
    type != TransportType.ferry;

TransitDataset _passengerVisibleDataset(TransitDataset dataset) {
  final stations = dataset.stations
      .where(
        (station) =>
            station.isActive &&
            !station.types.any((type) => !_isPassengerTransportType(type)),
      )
      .toList(growable: false);
  final stationIds = stations.map((station) => station.id).toSet();
  final lines = dataset.lines
      .where(
        (line) =>
            _isPassengerTransportType(line.transportType) &&
            line.stationIds.length >= 2 &&
            line.stationIds.every(stationIds.contains),
      )
      .toList(growable: false);
  final routes = dataset.routes
      .where(
        (route) =>
            _isPassengerTransportType(route.transportType) &&
            stationIds.contains(route.fromStationId) &&
            stationIds.contains(route.toStationId),
      )
      .toList(growable: false);
  return TransitDataset(
    meta: dataset.meta,
    stations: stations,
    lines: lines,
    routes: routes,
  );
}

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

final passengerHomeDatasetProvider = FutureProvider<TransitDataset>((
  ref,
) async {
  try {
    final dataset = _passengerVisibleDataset(
      await ref.watch(firestoreTransitServiceProvider).fetchDataset(),
    );
    if (dataset.stations.isNotEmpty) return dataset;
  } on Object catch (_) {
    // Firebase can be unavailable; continue with the bundled dataset.
  }
  return ref.watch(localTransitDatasetProvider.future);
}, retry: (_, _) => null);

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
