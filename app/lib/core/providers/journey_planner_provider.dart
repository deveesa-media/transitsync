import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/plan_trip_regions.dart';
import '../models/trip.dart';
import '../services/journey_planner.dart';
import '../services/regional_journey_planner_source.dart';
import '../services/api_service.dart';
import '../utils/arabic_normalize.dart';
import 'firestore_fares_provider.dart';
import 'transit_data_provider.dart' show apiServiceProvider;

typedef FinalTripStationPair = ({String fromId, String toId});
typedef EffectiveJourneyRouteQuery = ({
  String routeId,
  double? finalPrice,
  String? regionId,
});

final finalTripStationPairsProvider = FutureProvider<Set<FinalTripStationPair>>(
  (ref) async {
    final finalData = await ref.watch(apiServiceProvider).fetchFinalDataset();
    final stationsByName = {
      for (final station in transitDatasetFromFinal(finalData).stations)
        normalizeArabic(station.nameAr): station.id,
    };
    final pairs = <FinalTripStationPair>{};
    for (final trip in finalData.trips) {
      final fromName = trip['from'];
      final toName = trip['to'];
      if (fromName is! String || toName is! String) continue;
      final fromId = stationsByName[normalizeArabic(fromName)];
      final toId = stationsByName[normalizeArabic(toName)];
      if (fromId == null || toId == null || fromId == toId) continue;
      pairs.add((fromId: fromId, toId: toId));
    }
    return Set.unmodifiable(pairs);
  },
  retry: (_, _) => null,
);

final journeyPlannerProvider = FutureProvider<JourneyPlanner>((ref) async {
  final finalData = await ref.watch(apiServiceProvider).fetchFinalDataset();
  return JourneyPlanner.fromMaster(
    finalData.toJson(),
    datasetOverride: transitDatasetFromFinal(finalData),
  );
});

final regionalAssetBundleProvider = Provider<AssetBundle>((ref) => rootBundle);

final regionalJourneyPlannerProvider =
    FutureProvider.family<JourneyPlanner, String>((ref, governorateId) async {
      final region = planTripRegionById(governorateId);
      final assetPath = region?.transitDatasetAssetPath;
      if (assetPath == null) {
        throw ArgumentError.value(
          governorateId,
          'governorateId',
          'No regional transit dataset is configured.',
        );
      }
      return RegionalJourneyPlannerSource(
        assetPath: assetPath,
        governorateId: governorateId,
        bundle: ref.watch(regionalAssetBundleProvider),
      ).load();
    });

final journeyPlanProvider = FutureProvider.autoDispose
    .family<JourneyPlan?, TripQuery>((ref, query) async {
      final planner = query.regionId == null
          ? await ref.watch(journeyPlannerProvider.future)
          : await ref.watch(
              regionalJourneyPlannerProvider(query.regionId!).future,
            );
      return planner.findRoute(query);
    });

final journeyParetoRoutesProvider = FutureProvider.autoDispose
    .family<List<JourneyParetoOption>, TripQuery>((ref, query) async {
      final planner = query.regionId == null
          ? await ref.watch(journeyPlannerProvider.future)
          : await ref.watch(
              regionalJourneyPlannerProvider(query.regionId!).future,
            );
      return planner.findParetoRoutes(query);
    });

final effectiveJourneyRoutePriceProvider = FutureProvider.autoDispose
    .family<EffectiveJourneyPrice, EffectiveJourneyRouteQuery>((
      ref,
      query,
    ) async {
      final fareState = ref.watch(passengerTransitFaresProvider);
      final fares =
          fareState.asData?.value ??
          await ref.watch(passengerTransitFaresProvider.future) ??
          (throw StateError('Passenger fare stream produced no data.'));
      final planner = query.regionId == null
          ? await ref.watch(journeyPlannerProvider.future)
          : await ref.watch(
              regionalJourneyPlannerProvider(query.regionId!).future,
            );
      return planner.priceFromFares(query.routeId, fares);
    });

final effectiveJourneyPricesProvider = FutureProvider.autoDispose
    .family<List<EffectiveJourneyPrice>, TripQuery>((ref, query) async {
      final fareState = ref.watch(passengerTransitFaresProvider);
      final fares =
          fareState.asData?.value ??
          await ref.watch(passengerTransitFaresProvider.future) ??
          (throw StateError('Passenger fare stream produced no data.'));
      final planner = query.regionId == null
          ? await ref.watch(journeyPlannerProvider.future)
          : await ref.watch(
              regionalJourneyPlannerProvider(query.regionId!).future,
            );
      final plan = planner.findRoute(query);
      if (plan == null) return const <EffectiveJourneyPrice>[];
      return plan.legs
          .map((leg) => planner.priceFromFares(leg.route.id, fares))
          .toList(growable: false);
    });

final journeyFareQuoteProvider = FutureProvider.autoDispose
    .family<JourneyFareQuote?, TripQuery>((ref, query) async {
      final fareState = ref.watch(passengerTransitFaresProvider);
      final fares =
          fareState.asData?.value ??
          await ref.watch(passengerTransitFaresProvider.future) ??
          (throw StateError('Passenger fare stream produced no data.'));
      final planner = query.regionId == null
          ? await ref.watch(journeyPlannerProvider.future)
          : await ref.watch(
              regionalJourneyPlannerProvider(query.regionId!).future,
            );
      return planner.fareQuoteFromFares(query, fares);
    });
