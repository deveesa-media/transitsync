import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/transit_data.dart';
import '../services/nearest_station_service.dart';
import '../services/api_service.dart';
import 'settings_provider.dart';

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
    },
  );
});

/// The whole dataset (stations, lines, official routes). Loaded once.
final transitDatasetProvider = FutureProvider<TransitDataset>(
  (ref) => ref.watch(apiServiceProvider).fetchDataset(),
);

final localTransitDatasetProvider = FutureProvider<TransitDataset>((ref) async {
  final datasets = await Future.wait([
    ApiService(source: AssetTransitDataSource()).fetchDataset(),
    ApiService(
      source: AssetTransitDataSource(path: 'assets/data/stations.json'),
    ).fetchDataset(),
  ]);
  final routesDataset = datasets[0];
  final stationsDataset = datasets[1];
  return TransitDataset(
    meta: routesDataset.meta,
    stations: stationsDataset.stations,
    lines: routesDataset.lines,
    routes: routesDataset.routes,
  );
});

final homeNearestStationsProvider = FutureProvider<List<TransitStation>>((
  ref,
) async {
  final dataset = await ref.watch(localTransitDatasetProvider.future);
  final stations = dataset.stations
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
