import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

import '../data/json_transit_repository.dart';
import '../data/demo_transit_stations.dart';
import '../data/transit_repository.dart';
import '../models/analytics.dart';
import '../models/backend_trip.dart';
import '../models/governorate.dart';
import '../models/network.dart';
import '../models/trip.dart';
import '../services/passenger_schedule_live_service.dart';
import '../services/station_rating_service.dart';
import '../services/trips_api_service.dart';
import '../utils/metro_station_utils.dart';
import 'connectivity_provider.dart';
import 'settings_provider.dart';
import 'transit_data_provider.dart';

/// Screen-facing repository provider; [ApiService] selects bundled JSON or API.
final transitRepositoryProvider = Provider<TransitRepository>(
  (ref) => JsonTransitRepository(apiService: ref.watch(apiServiceProvider)),
);

final governoratesProvider = FutureProvider<List<Governorate>>(
  (ref) => ref.watch(transitRepositoryProvider).getGovernorates(),
);

final stationsProvider = FutureProvider<List<Station>>(
  (ref) => ref.watch(transitRepositoryProvider).getStations(),
);

final metroStationsProvider = FutureProvider<List<Station>>((ref) async {
  final stations = await ref.watch(stationsProvider.future);
  final gtfsStations = await ref.watch(gtfsMetroStationsProvider.future);
  return metroStationsOnly(
    stations.where(
      (station) =>
          station.isMetro &&
          matchGtfsMetroStation(station, gtfsStations) != null,
    ),
  );
});

final planTripStationsProvider = FutureProvider<List<Station>>((ref) async {
  final dataset = await ref.watch(localTransitDatasetProvider.future);
  final stations = await JsonTransitRepository(dataset: dataset).getStations();
  final metroStations = await ref.watch(metroStationsProvider.future);
  return withDemoPlanTripStations([
    ...stations.where((station) => !station.isMetro),
    ...metroStations,
  ]);
});

final localNearbyStationsProvider = FutureProvider<List<Station>>((ref) async {
  final dataset = await ref.watch(localTransitDatasetProvider.future);
  final repository = JsonTransitRepository(dataset: dataset);
  return repository.getStations();
});

final tripSearchProvider = FutureProvider.autoDispose
    .family<List<Trip>, TripQuery>(
      (ref, query) => ref.watch(transitRepositoryProvider).searchTrips(query),
    );

final tripsApiClientProvider = Provider<http.Client>((ref) {
  final client = http.Client();
  ref.onDispose(client.close);
  return client;
});

final tripsApiServiceProvider = Provider<TripsApiService>((ref) {
  return TripsApiService(
    client: ref.watch(tripsApiClientProvider),
    preferences: ref.watch(sharedPreferencesProvider),
    onCacheWritten: () => ref
        .read(offlineCacheUpdatedAtProvider.notifier)
        .recordUpdate(DateTime.now()),
  );
});

final passengerScheduleLiveServiceProvider =
    Provider<PassengerScheduleLiveService>((ref) {
      return PassengerScheduleLiveService();
    });

final passengerScheduleEventsProvider = StreamProvider<int>(
  (ref) => ref.watch(passengerScheduleLiveServiceProvider).watchChanges(),
  retry: (_, error) {
    if (error is FormatException) return null;
    return const Duration(seconds: 5);
  },
);

final stationRatingServiceProvider = Provider<StationRatingService>(
  (ref) => StationRatingService(client: ref.watch(tripsApiClientProvider)),
);

final stationRatingsProvider =
    FutureProvider.autoDispose<Map<String, StationRatingSummary>>((ref) {
      ref.listen(connectivityProvider, (previous, next) {
        if (previous?.asData?.value == false && next.asData?.value == true) {
          ref.invalidateSelf();
        }
      });
      return ref.watch(stationRatingServiceProvider).getStationRatings();
    }, retry: (_, _) => null);

final backendTripsProvider = FutureProvider.autoDispose
    .family<List<BackendTrip>, TripQuery>((ref, query) {
      ref.watch(passengerScheduleEventsProvider);
      ref.listen(connectivityProvider, (previous, next) {
        if (previous?.asData?.value == false && next.asData?.value == true) {
          ref.invalidateSelf();
        }
      });
      return ref.watch(tripsApiServiceProvider).getTrips(query);
    }, retry: (_, _) => null);

final tripDetailProvider = FutureProvider.autoDispose.family<Trip?, String>(
  (ref, id) => ref.watch(transitRepositoryProvider).getTrip(id),
);

final overviewProvider = FutureProvider.autoDispose<OverviewStats>(
  (ref) => ref.watch(transitRepositoryProvider).getOverview(),
);

final demandProvider = FutureProvider.autoDispose<List<LineDemand>>(
  (ref) => ref.watch(transitRepositoryProvider).getDemandForecast(),
);

final lineStatusProvider = FutureProvider.autoDispose<List<LineStatus>>(
  (ref) => ref.watch(transitRepositoryProvider).getLineStatuses(),
);

final fleetProvider = FutureProvider.autoDispose<List<FleetAllocation>>(
  (ref) => ref.watch(transitRepositoryProvider).getFleetAllocation(),
);

final performanceProvider = FutureProvider.autoDispose<List<PerformanceMetric>>(
  (ref) => ref.watch(transitRepositoryProvider).getPerformance(),
);
