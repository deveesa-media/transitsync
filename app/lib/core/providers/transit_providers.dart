import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/mock_transit_repository.dart';
import '../data/transit_repository.dart';
import '../models/analytics.dart';
import '../models/governorate.dart';
import '../models/network.dart';
import '../models/trip.dart';

/// Single switch point between mock data and the real backend.
/// TODO(api): when the backend is ready, return an `ApiTransitRepository`
/// here if `AppConfig.useMock` is false.
final transitRepositoryProvider = Provider<TransitRepository>(
  (ref) => MockTransitRepository(),
);

final governoratesProvider = FutureProvider<List<Governorate>>(
  (ref) => ref.watch(transitRepositoryProvider).getGovernorates(),
);

final stationsProvider = FutureProvider<List<Station>>(
  (ref) => ref.watch(transitRepositoryProvider).getStations(),
);

final tripSearchProvider =
    FutureProvider.autoDispose.family<List<Trip>, TripQuery>(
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

final performanceProvider =
    FutureProvider.autoDispose<List<PerformanceMetric>>(
  (ref) => ref.watch(transitRepositoryProvider).getPerformance(),
);
