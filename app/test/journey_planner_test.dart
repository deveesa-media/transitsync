import 'dart:convert';

import 'package:app/core/data/plan_trip_regions.dart';
import 'package:app/core/data/firestore_transit_service.dart';
import 'package:app/core/models/trip.dart';
import 'package:app/core/models/transit_data.dart';
import 'package:app/core/providers/journey_planner_provider.dart';
import 'package:app/core/services/api_service.dart';
import 'package:app/core/services/journey_planner.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late JourneyPlanner planner;
  late Map<String, dynamic> finalMaster;

  setUpAll(() async {
    final body = await rootBundle.loadString(ApiConfig.assetPath);
    finalMaster = jsonDecode(body) as Map<String, dynamic>;
    final finalData = parseFinalTransitDataset(body);
    planner = JourneyPlanner.fromMaster(
      finalMaster,
      datasetOverride: transitDatasetFromFinal(finalData),
    );
  });

  test('journey planner uses the FINAL station and trip dataset', () {
    expect(planner.dataset.stations, hasLength(415));
    expect(planner.dataset.lines, isNotEmpty);
    expect(planner.dataset.routes, hasLength(912));
    expect(
      planner.dataset.routes.every(
        (route) =>
            route.source == DataSource.official &&
            route.departure.isNotEmpty &&
            route.arrival.isNotEmpty,
      ),
      isTrue,
    );
  });

  test('Minya to Assiut route is available from bundled data offline', () {
    final minya = planner.dataset.stations.singleWhere(
      (station) => station.nameAr == 'المنيا',
    );
    final assiut = planner.dataset.stations.singleWhere(
      (station) => station.nameAr == 'اسيوط',
    );
    final plan = planner.findRoute(
      TripQuery(fromId: minya.id, toId: assiut.id, departMinuteOfDay: 8 * 60),
    );

    expect(plan, isNotNull);
    expect(plan!.legs, isNotEmpty);
  });

  test('journey fares come from matching FINAL train trips', () {
    final from = planner.dataset.stations.singleWhere(
      (station) => station.nameAr == 'القاهرة',
    );
    final to = planner.dataset.stations.singleWhere(
      (station) => station.nameAr == 'طنطا',
    );
    final quote = planner.fareQuoteFor(TripQuery(fromId: from.id, toId: to.id));

    expect(quote, isNotNull);
    expect(quote!.legs.single.priceFirstEgp, 130);
    expect(quote.legs.single.priceSecondEgp, 110);
  });

  test('journey display prices require a matching Firestore fare', () {
    final route = planner.routes.first;
    final noPublishedFare = planner.priceFromFares(route.id, const []);
    expect(noPublishedFare.price, isNull);

    final now = DateTime.utc(2026, 12, 1);
    final liveFare = TransitFare(
      id: route.id,
      fromGovernorateId: 'minya',
      toGovernorateId: 'cairo',
      fromNameAr: 'المنيا',
      toNameAr: 'القاهرة',
      mode: 'train',
      grade: 'First',
      price: 37,
      fareDate: now,
      sourceUrl: 'https://example.com/fare',
      updatedBy: 'admin',
      updatedAt: now,
    );
    final currentPrice = planner.priceFromFares(route.id, [liveFare]);
    expect(currentPrice.price, 37);
    expect(currentPrice.isOverride, isTrue);
  });

  test('direct journey price matches its train fare in FINAL', () {
    TransitStation station(String name) => planner.dataset.stations.singleWhere(
      (candidate) => candidate.nameAr == name,
    );

    final from = station('القاهرة');
    final to = station('الجيزة');
    final plan = planner.findRoute(TripQuery(fromId: from.id, toId: to.id));

    expect(plan, isNotNull);
    final route = plan!.legs.single.route;
    final trainNumber = RegExp(r'^Train\s+(.+)$')
        .firstMatch(route.line)
        ?.group(1);
    expect(trainNumber, isNotNull);

    final trips = (finalMaster['trips'] as List).cast<Map<String, dynamic>>();
    final trip = trips.singleWhere(
      (candidate) =>
          candidate['from'] == from.nameAr &&
          candidate['to'] == to.nameAr &&
          candidate['trainNumber'].toString() == trainNumber,
    );
    final prices = (trip['fares'] as List)
        .whereType<Map<String, dynamic>>()
        .map((fare) => fare['price'])
        .whereType<num>()
        .where((price) => price > 0)
        .map((price) => price.toDouble())
        .toList();

    expect(prices, isNotEmpty);
    expect(route.priceEgp, prices.reduce((a, b) => a < b ? a : b));
    expect(
      trips
          .where(
            (candidate) =>
                candidate['from'] == from.nameAr &&
                candidate['to'] == to.nameAr,
          )
          .map((candidate) => candidate['fares'])
          .whereType<List>()
          .expand((fares) => fares)
          .whereType<Map<String, dynamic>>()
          .map((fare) => fare['price'])
          .whereType<num>()
          .toSet()
          .length,
      greaterThan(1),
    );
  });

  test('A* matches Dijkstra cost and benchmarks ten Cairo-Minya searches', () {
    final cairo = planner.dataset.stations.singleWhere(
      (station) => station.nameAr == 'القاهرة',
    );
    final giza = planner.dataset.stations.singleWhere(
      (station) => station.nameAr == 'الجيزة',
    );
    final dijkstra = planner.findRoute(
      TripQuery(fromId: cairo.id, toId: giza.id, departMinuteOfDay: 9 * 60),
    );
    final aStar = planner.aStarSearch(cairo.id, giza.id, '09:00');

    expect(dijkstra, isNotNull);
    expect(aStar, isNotNull);
    expect(aStar!.totalMinutes, dijkstra!.totalMinutes);
    expect(aStar.totalPriceEgp, dijkstra.totalPriceEgp);

    final minya = planner.dataset.stations.singleWhere(
      (station) => station.nameAr == 'المنيا',
    );
    final minyaDijkstra = planner.findRoute(
      TripQuery(fromId: cairo.id, toId: minya.id, departMinuteOfDay: 9 * 60),
    );
    final minyaAStar = planner.aStarSearch(cairo.id, minya.id, '09:00');
    expect(minyaDijkstra, isNotNull);
    expect(minyaAStar, isNotNull);
    expect(minyaAStar!.totalMinutes, minyaDijkstra!.totalMinutes);
    expect(minyaAStar.totalPriceEgp, minyaDijkstra.totalPriceEgp);

    final benchmark = planner.runBenchmark();

    expect(benchmark.iterations, 10);
    expect(benchmark.sameOptimalCost, isTrue);
    expect(benchmark.dijkstraMeanExpandedNodes, greaterThan(0));
    expect(benchmark.aStarMeanExpandedNodes, greaterThan(0));
  });

  test('Cairo-Minya returns at most five non-dominated Pareto routes', () {
    final cairo = planner.dataset.stations.singleWhere(
      (station) => station.nameAr == 'القاهرة',
    );
    final minya = planner.dataset.stations.singleWhere(
      (station) => station.nameAr == 'المنيا',
    );
    final routes = planner.findParetoRoutes(
      TripQuery(fromId: cairo.id, toId: minya.id, departMinuteOfDay: 9 * 60),
    );

    expect(routes.length, inInclusiveRange(2, 5));

    bool dominates(JourneyParetoOption first, JourneyParetoOption second) {
      final firstPrice = first.plan.totalPriceEgp!;
      final secondPrice = second.plan.totalPriceEgp!;
      final noWorse =
          first.plan.totalMinutes <= second.plan.totalMinutes &&
          firstPrice <= secondPrice &&
          first.transfers <= second.transfers;
      final strictlyBetter =
          first.plan.totalMinutes < second.plan.totalMinutes ||
          firstPrice < secondPrice ||
          first.transfers < second.transfers;
      return noWorse && strictlyBetter;
    }

    for (var first = 0; first < routes.length; first++) {
      for (var second = 0; second < routes.length; second++) {
        if (first == second) continue;
        expect(dominates(routes[first], routes[second]), isFalse);
      }
    }
  });

  test(
    'Alexandria loads only on demand and preserves Cairo-Minya journeys',
    () async {
      final bundle = _TrackingAssetBundle(rootBundle);
      final container = ProviderContainer(
        overrides: [regionalAssetBundleProvider.overrideWithValue(bundle)],
      );
      addTearDown(container.dispose);

      expect(bundle.loadedPaths, isEmpty);
      expect(
        planTripRegionById('alexandria')?.transitDatasetAssetPath,
        alexandriaTransitDatasetPath,
      );

      final alexandriaPlanner = await container.read(
        regionalJourneyPlannerProvider('alexandria').future,
      );
      expect(bundle.loadedPaths, [alexandriaTransitDatasetPath]);
      expect(
        alexandriaPlanner.routes.map((route) => route.mode),
        containsAll(['tram_ferry', 'bus_brt']),
      );
      expect(
        alexandriaPlanner.routes.map((route) => route.mode),
        isNot(contains('train')),
      );

      final cairo = planner.dataset.stations.singleWhere(
        (station) => station.nameAr == 'القاهرة',
      );
      final minya = planner.dataset.stations.singleWhere(
        (station) => station.nameAr == 'المنيا',
      );
      expect(
        planner.findRoute(TripQuery(fromId: cairo.id, toId: minya.id)),
        isNotNull,
      );

      final mansheya = alexandriaPlanner.dataset.stations.singleWhere(
        (station) => station.nameAr == 'المنشية',
      );
      final sidiGaber = alexandriaPlanner.dataset.stations.singleWhere(
        (station) => station.nameAr == 'سيدي جابر',
      );
      final alexandriaRoutes = alexandriaPlanner.findParetoRoutes(
        TripQuery(fromId: mansheya.id, toId: sidiGaber.id),
      );
      expect(alexandriaRoutes, isNotEmpty);
      expect(
        alexandriaRoutes.every((option) => option.plan.isEstimated),
        isTrue,
      );
    },
  );

  test(
    'effective journey price falls back to FINAL without Firebase',
    () async {
      final cairo = planner.dataset.stations.singleWhere(
        (station) => station.nameAr == 'القاهرة',
      );
      final giza = planner.dataset.stations.singleWhere(
        (station) => station.nameAr == 'الجيزة',
      );
      final plan = planner.findRoute(
        TripQuery(fromId: cairo.id, toId: giza.id),
      );
      final route = plan!.legs.single.route;

      final effectivePrice = await planner.getEffectivePrice(
        route.id,
        route.priceEgp,
      );

      expect(effectivePrice.price, route.priceEgp);
      expect(effectivePrice.isOverride, isFalse);
      expect(effectivePrice.isOffline, isTrue);
    },
  );

  test('missing FINAL fare prices remain unavailable', () async {
    final body = await rootBundle.loadString(ApiConfig.assetPath);
    final master = jsonDecode(body) as Map<String, dynamic>;
    final trips = master['trips'] as List;
    for (var index = 0; index < trips.length; index++) {
      final trip = Map<String, dynamic>.from(trips[index] as Map);
      if (trip['from'] != 'القاهرة' || trip['to'] != 'طنطا') continue;
      trip['fares'] = [
        {'class': 'AC1', 'price': null},
        {'class': 'AC2', 'price': null},
      ];
      trips[index] = trip;
    }
    final missingFarePlanner = JourneyPlanner.fromMaster(
      master,
      datasetOverride: planner.dataset,
    );
    final from = planner.dataset.stations.singleWhere(
      (station) => station.nameAr == 'القاهرة',
    );
    final to = planner.dataset.stations.singleWhere(
      (station) => station.nameAr == 'طنطا',
    );

    final quote = missingFarePlanner.fareQuoteFor(
      TripQuery(fromId: from.id, toId: to.id),
    );

    expect(quote, isNotNull);
    expect(quote!.legs.single.priceFirstEgp, isNull);
    expect(quote.legs.single.priceSecondEgp, isNull);
  });

  test('unknown station IDs do not create journeys', () {
    expect(
      planner.findRoute(
        const TripQuery(fromId: 'missing-from', toId: 'missing-to'),
      ),
      isNull,
    );
  });

  test('FINAL station-name pairs resolve in either recorded direction', () {
    TransitStation station(String name) => planner.dataset.stations.singleWhere(
      (candidate) => candidate.nameAr == name,
    );

    final cairo = station('القاهرة');
    final giza = station('الجيزة');
    final cairoToGiza = planner.findRoute(
      TripQuery(fromId: cairo.id, toId: giza.id),
    );
    final gizaToCairo = planner.findRoute(
      TripQuery(fromId: giza.id, toId: cairo.id),
    );

    expect(cairoToGiza, isNotNull);
    expect(cairoToGiza!.legs.single.route.isEstimated, isFalse);
    expect(gizaToCairo, isNotNull);
    expect(gizaToCairo!.legs.single.fromStation.id, giza.id);
    expect(gizaToCairo.legs.single.toStation.id, cairo.id);
    expect(gizaToCairo.isEstimated, isTrue);
  });

  test('station-picker pairs preserve only directed FINAL trips', () async {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final pairs = await container.read(finalTripStationPairsProvider.future);

    TransitStation station(String name) => planner.dataset.stations.singleWhere(
      (candidate) => candidate.nameAr == name,
    );
    final cairo = station('القاهرة');
    final giza = station('الجيزة');
    final samalut = station('سمالوط');
    final minya = station('المنيا');

    expect(pairs, contains((fromId: cairo.id, toId: giza.id)));
    expect(pairs, isNot(contains((fromId: giza.id, toId: cairo.id))));
    expect(pairs, isNot(contains((fromId: samalut.id, toId: minya.id))));
  });

  test('FINAL pairs without a recorded connection remain unavailable', () {
    TransitStation station(String name) => planner.dataset.stations.singleWhere(
      (candidate) => candidate.nameAr == name,
    );

    final assiut = station('اسيوط');
    final abuHammad = station('ابو حماد');
    final samalut = station('سمالوط');
    final minya = station('المنيا');

    expect(
      planner.findRoute(TripQuery(fromId: assiut.id, toId: abuHammad.id)),
      isNull,
    );
    expect(
      planner.findRoute(TripQuery(fromId: samalut.id, toId: minya.id)),
      isNull,
    );
  });
}

class _TrackingAssetBundle extends CachingAssetBundle {
  _TrackingAssetBundle(this._delegate);

  final AssetBundle _delegate;
  final loadedPaths = <String>[];

  @override
  Future<ByteData> load(String key) => _delegate.load(key);

  @override
  Future<String> loadString(String key, {bool cache = true}) {
    loadedPaths.add(key);
    return _delegate.loadString(key, cache: cache);
  }
}
