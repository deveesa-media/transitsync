import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

import '../data/firestore_transit_service.dart';
import '../data/json_transit_repository.dart';
import '../data/transit_repository.dart';
import '../data/egypt_governorates.dart';
import '../models/analytics.dart';
import '../models/backend_trip.dart';
import '../models/governorate.dart';
import '../models/network.dart';
import '../models/trip.dart';
import '../models/transit_data.dart';
import '../services/passenger_schedule_live_service.dart';
import '../services/station_rating_service.dart';
import '../services/trips_api_service.dart';
import 'connectivity_provider.dart';
import 'settings_provider.dart';
import 'transit_data_provider.dart';

/// Screen-facing repository provider; [ApiService] selects bundled JSON or API.
final transitRepositoryProvider = Provider<TransitRepository>((ref) {
  final dataset = ref.watch(stationDatasetProvider.future);
  return JsonTransitRepository(datasetLoader: () => dataset);
});

final governoratesProvider = FutureProvider<List<Governorate>>((ref) async {
  return List.unmodifiable(egyptGovernorates);
}, retry: (_, _) => null);

final stationsProvider = FutureProvider<List<Station>>((ref) async {
  final dataset = await ref.watch(stationDatasetProvider.future);
  return dataset.stations.map(toNetworkStation).toList(growable: false);
}, retry: (_, _) => null);

final mapTransitDatasetProvider = FutureProvider<TransitDataset>((ref) async {
  return ref.watch(stationDatasetProvider.future);
}, retry: (_, _) => null);

final passengerFinalStationsProvider = StreamProvider<List<Station>>((
  ref,
) async* {
  yield await ref.watch(stationsProvider.future);
});

final metroStationsProvider = FutureProvider<List<Station>>((ref) async {
  final stations = await ref.watch(stationsProvider.future);
  return stations.where((station) => station.isMetro).toList(growable: false);
}, retry: (_, _) => null);

final planTripStationsProvider = FutureProvider<List<Station>>(
  (ref) => ref.watch(stationsProvider.future),
  retry: (_, _) => null,
);

final localNearbyStationsProvider = FutureProvider<List<Station>>(
  (ref) => ref.watch(stationsProvider.future),
);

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
      ref.watch(firestoreRoutesProvider);
      ref.watch(firestoreSchedulesProvider);
      return ref.watch(firestoreTransitServiceProvider).getTrips(query);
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
