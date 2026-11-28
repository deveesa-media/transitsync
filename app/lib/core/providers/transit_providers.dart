import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/json_transit_repository.dart';
import '../data/transit_repository.dart';
import '../models/analytics.dart';
import '../models/enums.dart';
import '../models/governorate.dart';
import '../models/network.dart';
import '../models/trip.dart';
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

final localNearbyStationsProvider = FutureProvider<List<Station>>((ref) async {
  final dataset = await ref.watch(localTransitDatasetProvider.future);
  final repository = JsonTransitRepository(dataset: dataset);
  final stations = await repository.getStations();
  const supportedModes = {
    TransitMode.metro,
    TransitMode.train,
    TransitMode.tram,
  };
  return stations
      .where((station) => station.modes.any(supportedModes.contains))
      .toList(growable: false);
});

final tripSearchProvider = FutureProvider.autoDispose
    .family<List<Trip>, TripQuery>(
      (ref, query) => ref.watch(transitRepositoryProvider).searchTrips(query),
    );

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
