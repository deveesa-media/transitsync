import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/gtfs_metro_station.dart';
import '../models/transit_data.dart';
import '../services/api_service.dart';
import '../services/nearest_station_service.dart';
import '../services/station_service.dart';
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
  final preferences = ref.watch(sharedPreferencesProvider);
  return ApiService(
    readCache: () async => preferences.getString('transitsync.api_cache.v1'),
    writeCache: (body) async {
      final saved = await preferences.setString(
        'transitsync.api_cache.v1',
        body,
      );
      if (!saved) throw StateError('Could not cache the transit dataset');
      await ref
          .read(offlineCacheUpdatedAtProvider.notifier)
          .recordUpdate(DateTime.now());
    },
  );
});

final stationServiceProvider = Provider<StationService>(
  (ref) => StationService(),
);

/// One cached station dataset shared by all passenger screens.
final stationDatasetProvider = FutureProvider<TransitDataset>(
  (ref) => ref.watch(stationServiceProvider).load(),
);

/// Compatibility providers for existing consumers, backed by the shared cache.
final transitDatasetProvider = FutureProvider<TransitDataset>(
  (ref) => ref.watch(stationDatasetProvider.future),
);
final localTransitDatasetProvider = FutureProvider<TransitDataset>(
  (ref) => ref.watch(stationDatasetProvider.future),
);

final gtfsMetroStationsProvider = FutureProvider<List<GtfsMetroStation>>((
  ref,
) async {
  final content = await rootBundle.loadString(
    'assets/data/metro_gtfs_stations.json',
  );
  final decoded = jsonDecode(content);
  if (decoded is! Map<String, dynamic> || decoded['stations'] is! List) {
    throw const FormatException('Invalid GTFS metro station asset');
  }
  final stations = (decoded['stations'] as List)
      .map(GtfsMetroStation.fromJson)
      .toList(growable: false);
  if (stations.isEmpty ||
      stations.map((station) => station.id).toSet().length != stations.length) {
    throw const FormatException('GTFS metro station asset is empty or invalid');
  }
  return stations;
});

final homeNearestStationsProvider = FutureProvider<List<TransitStation>>((
  ref,
) async {
  final dataset = await ref.watch(localTransitDatasetProvider.future);
  final stations = dataset.stations
      .where((station) => station.types.contains(TransportType.train))
      .where(
        (station) =>
            station.lat != 0 &&
            station.lng != 0 &&
            station.lat.isFinite &&
            station.lng.isFinite,
      )
      .toList();
  stations.sort((first, second) {
    final firstDistance = NearestStationService.distanceMeters(
      28.65,
      30.84,
      first.lat,
      first.lng,
    );
    final secondDistance = NearestStationService.distanceMeters(
      28.65,
      30.84,
      second.lat,
      second.lng,
    );
    final distanceOrder = firstDistance.compareTo(secondDistance);
    return distanceOrder != 0 ? distanceOrder : first.id.compareTo(second.id);
  });
  return stations.take(5).toList(growable: false);
});
