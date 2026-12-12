import 'dart:math' as math;

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

import '../data/egypt_governorates.dart';
import '../data/firestore_transit_service.dart' show TransitFare;
import '../models/trip.dart';
import '../models/transit_data.dart';
import '../utils/arabic_normalize.dart';

// Dijkstra and A* prioritize travel time, then fare, then edge count. Pareto alternatives are filtered separately.
const journeyModes = {
  'train',
  'metro',
  'monorail_lrt',
  'bus_brt',
  'tram_ferry',
};

typedef EffectiveJourneyPrice = ({
  double? price,
  bool isOverride,
  bool isOffline,
});

class JourneySearchBenchmark {
  const JourneySearchBenchmark({
    required this.iterations,
    required this.dijkstraMeanExpandedNodes,
    required this.dijkstraAverageMilliseconds,
    required this.aStarMeanExpandedNodes,
    required this.aStarAverageMilliseconds,
    required this.sameOptimalCost,
  });

  final int iterations;
  final double dijkstraMeanExpandedNodes;
  final double dijkstraAverageMilliseconds;
  final double aStarMeanExpandedNodes;
  final double aStarAverageMilliseconds;
  final bool sameOptimalCost;
}

bool _isJourneyClock(Object? value) {
  if (value is! String || !RegExp(r'^\d{2}:\d{2}$').hasMatch(value)) {
    return false;
  }
  final parts = value.split(':');
  final hour = int.tryParse(parts[0]);
  final minute = int.tryParse(parts[1]);
  return hour != null &&
      hour >= 0 &&
      hour < 24 &&
      minute != null &&
      minute >= 0 &&
      minute < 60;
}

int? _journeyMinuteOfDay(String value) {
  if (!_isJourneyClock(value)) return null;
  final parts = value.split(':');
  return int.parse(parts[0]) * 60 + int.parse(parts[1]);
}

String? _governorateId(String? value) {
  if (value == null) return null;
  final normalized = value.trim().toLowerCase();
  return egyptGovernorates
      .where(
        (governorate) =>
            governorate.id.toLowerCase() == normalized ||
            governorate.name.of('en').toLowerCase() == normalized ||
            normalizeArabic(governorate.name.of('ar')) ==
                normalizeArabic(value),
      )
      .firstOrNull
      ?.id;
}

class JourneyRoute {
  const JourneyRoute({
    required this.id,
    required this.fromStationId,
    required this.toStationId,
    required this.mode,
    required this.line,
    required this.priceEgp,
    required this.durationMinutes,
    required this.firstTrip,
    required this.lastTrip,
    required this.frequencyMinutes,
    required this.isEstimated,
    required this.sourceRef,
  });

  factory JourneyRoute.fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    final from = json['from_station_id'];
    final to = json['to_station_id'];
    final mode = json['mode'];
    final line = json['line'];
    final price = json['price_egp'];
    final duration = json['duration_minutes'];
    final firstTrip = json['first_trip'];
    final lastTrip = json['last_trip'];
    final frequency = json['frequency_minutes'];
    final status = json['verification_status'];
    final sourceRef = json['source_ref'];
    if (id is! String ||
        id.trim().isEmpty ||
        from is! String ||
        to is! String ||
        from == to ||
        mode is! String ||
        !journeyModes.contains(mode) ||
        line is! String ||
        line.trim().isEmpty ||
        price is! num ||
        !price.isFinite ||
        price < 0 ||
        duration is! int ||
        duration < 1 ||
        !_isJourneyClock(firstTrip) ||
        !_isJourneyClock(lastTrip) ||
        frequency is! int ||
        frequency < 1 ||
        status is! String ||
        sourceRef is! String ||
        sourceRef.trim().isEmpty) {
      throw FormatException('Journey route "${id ?? 'unknown'}" is invalid.');
    }
    return JourneyRoute(
      id: id,
      fromStationId: from,
      toStationId: to,
      mode: mode,
      line: line,
      priceEgp: price.toDouble(),
      durationMinutes: duration,
      firstTrip: firstTrip,
      lastTrip: lastTrip,
      frequencyMinutes: frequency,
      isEstimated: status != 'verified',
      sourceRef: sourceRef,
    );
  }

  final String id;
  final String fromStationId;
  final String toStationId;
  final String mode;
  final String line;
  final double? priceEgp;
  final int durationMinutes;
  final String firstTrip;
  final String lastTrip;
  final int frequencyMinutes;
  final bool isEstimated;
  final String sourceRef;
}

class JourneyLeg {
  const JourneyLeg({
    required this.route,
    required this.fromStation,
    required this.toStation,
    required this.durationMinutes,
  });

  final JourneyRoute route;
  final TransitStation fromStation;
  final TransitStation toStation;
  final int durationMinutes;

  JourneyLeg withDestinationAndAdditionalTransferMinutes(
    TransitStation station,
    int minutes,
  ) => JourneyLeg(
    route: route,
    fromStation: fromStation,
    toStation: station,
    durationMinutes: durationMinutes + minutes,
  );
}

class JourneyPlan {
  const JourneyPlan({
    required this.legs,
    required this.totalPriceEgp,
    required this.totalMinutes,
  });

  final List<JourneyLeg> legs;
  final double? totalPriceEgp;
  final int totalMinutes;

  bool get isEstimated => legs.any((leg) => leg.route.isEstimated);
}

enum JourneyParetoCategory { fastest, cheapest, fewestTransfers, balanced }

class JourneyParetoOption {
  const JourneyParetoOption({
    required this.plan,
    required this.transfers,
    required this.category,
  });

  final JourneyPlan plan;
  final int transfers;
  final JourneyParetoCategory category;
}

class JourneyFareLeg {
  const JourneyFareLeg({
    required this.fromStationId,
    required this.toStationId,
    required this.fromNameAr,
    required this.fromNameEn,
    required this.toNameAr,
    required this.toNameEn,
    required this.priceFirstEgp,
    required this.priceSecondEgp,
    required this.reason,
  });

  final String fromStationId;
  final String toStationId;
  final String fromNameAr;
  final String fromNameEn;
  final String toNameAr;
  final String toNameEn;
  final double? priceFirstEgp;
  final double? priceSecondEgp;
  final String reason;
}

class JourneyFareQuote {
  const JourneyFareQuote({
    required this.legs,
    required this.noDirectTrain,
    required this.reason,
  });

  final List<JourneyFareLeg> legs;
  final bool noDirectTrain;
  final String reason;

  double? get totalFirstClassEgp => _totalFor((leg) => leg.priceFirstEgp);

  double? get totalSecondClassEgp => _totalFor((leg) => leg.priceSecondEgp);

  bool get requiresBookingCheck =>
      totalFirstClassEgp == null || totalSecondClassEgp == null;

  double? _totalFor(double? Function(JourneyFareLeg) fareForLeg) {
    var total = 0.0;
    for (final leg in legs) {
      final fare = fareForLeg(leg);
      if (fare == null) return null;
      total += fare;
    }
    return total;
  }
}

class JourneyPlanner {
  JourneyPlanner._({
    required this.dataset,
    required this.routes,
    required this._transfers,
    required this._fareMatrix,
    required this._finalTripFareQuotes,
  });

  factory JourneyPlanner.fromMaster(
    Map<String, dynamic> master, {
    TransitDataset? datasetOverride,
    Iterable<Map<String, dynamic>> firestoreRoutes = const [],
  }) {
    final dataset = datasetOverride ?? TransitDataset.fromJson(master);
    final rawRoutes = master['journey_routes'] ?? const [];
    final rawTransfers = master['journey_transfers'] ?? const [];
    if (rawRoutes is! List || rawTransfers is! List) {
      throw const FormatException(
        'Journey routes and transfers must be lists when provided.',
      );
    }
    final rawFareMatrix = master['enr_fare_matrix'];
    final fareMatrix = rawFareMatrix == null
        ? null
        : _EnrFareMatrix.fromJson(_matrixObject(rawFareMatrix));
    final finalTripFareQuotes = _buildFinalTripFareQuotes(
      master['trips'],
      dataset,
    );
    final routes = <JourneyRoute>[];
    for (final raw in rawRoutes) {
      if (raw is! Map<String, dynamic>) {
        throw const FormatException('Invalid journey route entry.');
      }
      if (raw['route_only'] == true ||
          raw['price_egp'] == null ||
          raw['duration_minutes'] == null ||
          raw['first_trip'] == null ||
          raw['last_trip'] == null ||
          raw['frequency_minutes'] == null) {
        continue;
      }
      routes.add(JourneyRoute.fromJson(raw));
    }
    routes.addAll(_finalTripJourneyRoutes(master['trips'], dataset));
    routes.addAll(_firestoreJourneyRoutes(firestoreRoutes, dataset));
    final stationIds = dataset.stations.map((station) => station.id).toSet();
    final transfers = <_JourneyTransfer>[];
    for (final raw in rawTransfers) {
      if (raw is! Map<String, dynamic>) {
        throw const FormatException('Invalid journey transfer entry.');
      }
      if (raw['duration_minutes'] == null) {
        continue;
      }
      final transfer = _JourneyTransfer.fromJson(raw);
      if (!stationIds.contains(transfer.fromStationId) ||
          !stationIds.contains(transfer.toStationId)) {
        throw FormatException(
          'Transfer "${transfer.id}" references an unknown station.',
        );
      }
      transfers.add(transfer);
    }
    for (final route in routes) {
      if (!stationIds.contains(route.fromStationId) ||
          !stationIds.contains(route.toStationId)) {
        throw FormatException(
          'Route "${route.id}" references an unknown station.',
        );
      }
    }
    return JourneyPlanner._(
      dataset: dataset,
      routes: List.unmodifiable(routes),
      transfers: List.unmodifiable(transfers),
      fareMatrix: fareMatrix,
      finalTripFareQuotes: Map.unmodifiable(finalTripFareQuotes),
    );
  }

  final TransitDataset dataset;
  final List<JourneyRoute> routes;
  final List<_JourneyTransfer> _transfers;
  final _EnrFareMatrix? _fareMatrix;
  final Map<String, JourneyFareQuote> _finalTripFareQuotes;

  TransitStation? station(String id) => dataset.station(id);

  JourneyFareQuote? fareQuoteFor(TripQuery query) =>
      _fareMatrix?.quote(query.fromId, query.toId) ??
      _finalTripFareQuotes['${query.fromId}|${query.toId}'];

  EffectiveJourneyPrice priceFromFares(
    String routeId,
    Iterable<TransitFare> fares,
  ) {
    final activeFares = fares.toList(growable: false);
    final directFare = activeFares
        .where((fare) => fare.id == routeId)
        .firstOrNull;
    if (directFare != null) {
      return (
        price: directFare.price,
        isOverride: true,
        isOffline: directFare.isFromCache,
      );
    }

    final route = routes.where((item) => item.id == routeId).firstOrNull;
    if (route == null) {
      return (price: null, isOverride: false, isOffline: false);
    }
    final from = dataset.station(route.fromStationId);
    final to = dataset.station(route.toStationId);
    final fromGovernorateId = _governorateId(from?.governorate);
    final toGovernorateId = _governorateId(to?.governorate);
    if (fromGovernorateId == null || toGovernorateId == null) {
      return (price: null, isOverride: false, isOffline: false);
    }

    final supportedModes = switch (route.mode) {
      'monorail_lrt' => {'monorail', 'lrt', 'monorail_lrt'},
      'bus_brt' => {'bus', 'brt', 'bus_brt'},
      'tram_ferry' => {'tram', 'ferry', 'tram_ferry'},
      _ => {route.mode},
    };
    final matchingFares = activeFares.where(
      (fare) =>
          fare.fromGovernorateId == fromGovernorateId &&
          fare.toGovernorateId == toGovernorateId &&
          supportedModes.contains(fare.mode),
    );
    final fare = matchingFares.isEmpty
        ? null
        : matchingFares.reduce(
            (first, second) => first.price <= second.price ? first : second,
          );
    return (
      price: fare?.price,
      isOverride: fare != null,
      isOffline: fare?.isFromCache ?? false,
    );
  }

  JourneyFareQuote? fareQuoteFromFares(
    TripQuery query,
    Iterable<TransitFare> fares,
  ) {
    final from = dataset.station(query.fromId);
    final to = dataset.station(query.toId);
    final fromGovernorateId = _governorateId(from?.governorate);
    final toGovernorateId = _governorateId(to?.governorate);
    if (from == null ||
        to == null ||
        fromGovernorateId == null ||
        toGovernorateId == null) {
      return null;
    }

    double? firstClass;
    double? secondClass;
    for (final fare in fares) {
      if (fare.fromGovernorateId != fromGovernorateId ||
          fare.toGovernorateId != toGovernorateId ||
          fare.mode != 'train') {
        continue;
      }
      final grade = fare.grade.trim().toLowerCase();
      if (grade.contains('first') || grade == 'ac1') {
        firstClass = fare.price;
      } else if (grade.contains('second') || grade == 'ac2') {
        secondClass = fare.price;
      }
    }
    if (firstClass == null && secondClass == null) return null;

    return JourneyFareQuote(
      legs: [
        JourneyFareLeg(
          fromStationId: from.id,
          toStationId: to.id,
          fromNameAr: from.nameAr,
          fromNameEn: from.nameEn,
          toNameAr: to.nameAr,
          toNameEn: to.nameEn,
          priceFirstEgp: firstClass,
          priceSecondEgp: secondClass,
          reason: 'Firestore fare record',
        ),
      ],
      noDirectTrain: true,
      reason: 'Firestore fare record',
    );
  }

  Future<EffectiveJourneyPrice> getEffectivePrice(
    String tripId,
    double? finalPrice, {
    @visibleForTesting FirebaseFirestore? firestore,
  }) async {
    double? overridePrice;
    var isOffline = firestore == null && Firebase.apps.isEmpty;

    if (firestore != null || Firebase.apps.isNotEmpty) {
      try {
        final prices = (firestore ?? FirebaseFirestore.instance).collection(
          'prices',
        );
        final tripDocument = await prices
            .doc(tripId)
            .get(const GetOptions(source: Source.serverAndCache))
            .timeout(const Duration(seconds: 5));
        isOffline = tripDocument.metadata.isFromCache;
        final tripData = tripDocument.data();
        final tripPrice = tripData?['price'];
        if (tripDocument.exists &&
            tripData?['is_deleted'] != true &&
            tripPrice is num &&
            tripPrice.isFinite &&
            tripPrice >= 0) {
          overridePrice = tripPrice.toDouble();
        }

        if (overridePrice == null) {
          final route = routes.where((item) => item.id == tripId).firstOrNull;
          final fromStation = route == null
              ? null
              : dataset.station(route.fromStationId);
          final toStation = route == null
              ? null
              : dataset.station(route.toStationId);
          final governorateIds = [fromStation, toStation].map((station) {
            if (station == null) return null;
            final name = station.governorate.trim();
            return egyptGovernorates
                .where(
                  (governorate) =>
                      governorate.id.toLowerCase() == name.toLowerCase() ||
                      governorate.name.of('en').toLowerCase() ==
                          name.toLowerCase() ||
                      normalizeArabic(governorate.name.of('ar')) ==
                          normalizeArabic(name),
                )
                .firstOrNull
                ?.id;
          }).toList();

          if (route != null &&
              governorateIds.length == 2 &&
              governorateIds[0] != null &&
              governorateIds[1] != null) {
            final matchingFares = await prices
                .where('from_governorate_id', isEqualTo: governorateIds[0])
                .where('to_governorate_id', isEqualTo: governorateIds[1])
                .get(const GetOptions(source: Source.serverAndCache))
                .timeout(const Duration(seconds: 5));
            isOffline = matchingFares.metadata.isFromCache;
            final supportedModes = switch (route.mode) {
              'monorail_lrt' => {'monorail', 'lrt', 'monorail_lrt'},
              'bus_brt' => {'bus', 'brt', 'bus_brt'},
              'tram_ferry' => {'tram', 'ferry', 'tram_ferry'},
              _ => {route.mode},
            };
            for (final document in matchingFares.docs) {
              final data = document.data();
              final price = data['price'];
              if (data['is_deleted'] == true ||
                  !supportedModes.contains(data['mode']) ||
                  price is! num ||
                  !price.isFinite ||
                  price < 0) {
                continue;
              }
              final fare = price.toDouble();
              if (overridePrice == null || fare < overridePrice) {
                overridePrice = fare;
              }
            }
          }
        }
      } on Object catch (_) {
        isOffline = true;
      }
    }

    if (overridePrice != null) {
      return (price: overridePrice, isOverride: true, isOffline: isOffline);
    }

    return (price: finalPrice, isOverride: false, isOffline: isOffline);
  }

  JourneyPlan? findRoute(TripQuery query) =>
      _findRoute(query, preferPrice: false);

  JourneyPlan? findCheapestRoute(TripQuery query) =>
      _findRoute(query, preferPrice: true);

  JourneyPlan? aStarSearch(
    String origin,
    String destination,
    String departureTime,
  ) {
    final departureMinute = _journeyMinuteOfDay(departureTime);
    if (departureMinute == null) {
      throw FormatException(
        'Departure time "$departureTime" must use HH:mm format.',
      );
    }
    return _aStarRoute(
      TripQuery(
        fromId: origin,
        toId: destination,
        departMinuteOfDay: departureMinute,
      ),
    );
  }

  List<JourneyParetoOption> findParetoRoutes(TripQuery query) {
    final candidates = <_ParetoCandidate>[];
    final candidatesBySignature = <String, _ParetoCandidate>{};

    void addCandidate(JourneyPlan? plan, {int? transfers}) {
      if (plan == null || plan.totalPriceEgp == null || plan.legs.isEmpty) {
        return;
      }
      final transferCount = transfers ?? plan.legs.length - 1;
      final signature =
          '$transferCount:${plan.legs.map((leg) => leg.route.id).join('|')}';
      if (candidatesBySignature.containsKey(signature)) return;
      final candidate = _ParetoCandidate(
        plan: plan,
        transfers: transferCount,
        signature: signature,
      );
      candidatesBySignature[signature] = candidate;
      candidates.add(candidate);
    }

    addCandidate(findRoute(query));
    addCandidate(findCheapestRoute(query));
    addCandidate(_aStarRoute(query));

    if (query.fromId == query.toId ||
        dataset.station(query.fromId) == null ||
        dataset.station(query.toId) == null) {
      return const [];
    }

    final adjacency = <String, List<_JourneyConnection>>{};
    for (final route in routes) {
      if (route.priceEgp == null) continue;
      adjacency
          .putIfAbsent(route.fromStationId, () => [])
          .add(_JourneyConnection.route(route));
    }
    for (final transfer in _transfers) {
      adjacency
          .putIfAbsent(transfer.fromStationId, () => [])
          .add(_JourneyConnection.transfer(transfer));
    }

    final labelsByStation = <String, List<_ParetoLabel>>{
      query.fromId: [
        _ParetoLabel(
          stationId: query.fromId,
          minutes: 0,
          price: 0,
          transfers: 0,
          connections: const [],
        ),
      ],
    };
    final pending = List<_ParetoLabel>.of(labelsByStation[query.fromId]!);

    while (pending.isNotEmpty) {
      var selectedIndex = 0;
      for (var index = 1; index < pending.length; index++) {
        if (pending[index].compareTo(pending[selectedIndex]) < 0) {
          selectedIndex = index;
        }
      }
      final current = pending.removeAt(selectedIndex);
      if (!(labelsByStation[current.stationId]?.contains(current) ?? false)) {
        continue;
      }
      if (current.stationId == query.toId) {
        addCandidate(
          _planForParetoLabel(current, query.toId),
          transfers: current.transfers,
        );
        continue;
      }

      for (final connection
          in adjacency[current.stationId] ?? const <_JourneyConnection>[]) {
        final next = _ParetoLabel(
          stationId: connection.toStationId,
          minutes: current.minutes + connection.durationMinutes,
          price: current.price + connection.priceEgp,
          transfers: current.transfers + (connection.route == null ? 1 : 0),
          connections: [...current.connections, connection],
        );
        final atStation = labelsByStation.putIfAbsent(next.stationId, () => []);
        if (atStation.any((existing) => existing.dominates(next))) continue;
        atStation.removeWhere(next.dominates);
        atStation.add(next);
        pending.add(next);
      }
    }

    final pareto = candidates
        .where(
          (candidate) => !candidates.any((other) => other.dominates(candidate)),
        )
        .toList();
    if (pareto.isEmpty) return const [];

    final selected = <_ParetoCandidate>[];
    final options = <JourneyParetoOption>[];
    void selectBy(
      JourneyParetoCategory category,
      int Function(_ParetoCandidate, _ParetoCandidate) compare,
    ) {
      final sorted = List<_ParetoCandidate>.of(pareto)..sort(compare);
      final candidate = sorted.firstWhere(
        (item) => !selected.any((chosen) => chosen.signature == item.signature),
        orElse: () => sorted.first,
      );
      if (selected.any((item) => item.signature == candidate.signature)) {
        return;
      }
      selected.add(candidate);
      options.add(
        JourneyParetoOption(
          plan: candidate.plan,
          transfers: candidate.transfers,
          category: category,
        ),
      );
    }

    int compareByMinutes(_ParetoCandidate first, _ParetoCandidate second) {
      final time = first.plan.totalMinutes.compareTo(second.plan.totalMinutes);
      if (time != 0) return time;
      final price = first.plan.totalPriceEgp!.compareTo(
        second.plan.totalPriceEgp!,
      );
      return price != 0 ? price : first.transfers.compareTo(second.transfers);
    }

    int compareByPrice(_ParetoCandidate first, _ParetoCandidate second) {
      final price = first.plan.totalPriceEgp!.compareTo(
        second.plan.totalPriceEgp!,
      );
      if (price != 0) return price;
      final time = first.plan.totalMinutes.compareTo(second.plan.totalMinutes);
      return time != 0 ? time : first.transfers.compareTo(second.transfers);
    }

    int compareByTransfers(_ParetoCandidate first, _ParetoCandidate second) {
      final transferCount = first.transfers.compareTo(second.transfers);
      if (transferCount != 0) return transferCount;
      final time = first.plan.totalMinutes.compareTo(second.plan.totalMinutes);
      return time != 0
          ? time
          : first.plan.totalPriceEgp!.compareTo(second.plan.totalPriceEgp!);
    }

    selectBy(JourneyParetoCategory.fastest, compareByMinutes);
    selectBy(JourneyParetoCategory.cheapest, compareByPrice);
    selectBy(JourneyParetoCategory.fewestTransfers, compareByTransfers);

    final minimumMinutes = pareto
        .map((candidate) => candidate.plan.totalMinutes)
        .reduce(math.min);
    final maximumMinutes = pareto
        .map((candidate) => candidate.plan.totalMinutes)
        .reduce(math.max);
    final minimumPrice = pareto
        .map((candidate) => candidate.plan.totalPriceEgp!)
        .reduce(math.min);
    final maximumPrice = pareto
        .map((candidate) => candidate.plan.totalPriceEgp!)
        .reduce(math.max);
    final minimumTransfers = pareto
        .map((candidate) => candidate.transfers)
        .reduce(math.min);
    final maximumTransfers = pareto
        .map((candidate) => candidate.transfers)
        .reduce(math.max);

    double normalized(num value, num minimum, num maximum) =>
        maximum == minimum ? 0 : (value - minimum) / (maximum - minimum);

    final balanced =
        pareto
            .where(
              (candidate) => !selected.any(
                (chosen) => chosen.signature == candidate.signature,
              ),
            )
            .toList()
          ..sort((first, second) {
            double score(_ParetoCandidate candidate) =>
                normalized(
                  candidate.plan.totalMinutes,
                  minimumMinutes,
                  maximumMinutes,
                ) +
                normalized(
                  candidate.plan.totalPriceEgp!,
                  minimumPrice,
                  maximumPrice,
                ) +
                normalized(
                  candidate.transfers,
                  minimumTransfers,
                  maximumTransfers,
                );
            final scoreOrder = score(first).compareTo(score(second));
            return scoreOrder != 0
                ? scoreOrder
                : compareByMinutes(first, second);
          });
    for (final candidate in balanced.take(2)) {
      selected.add(candidate);
      options.add(
        JourneyParetoOption(
          plan: candidate.plan,
          transfers: candidate.transfers,
          category: JourneyParetoCategory.balanced,
        ),
      );
    }
    return List.unmodifiable(options);
  }

  JourneyPlan _planForParetoLabel(_ParetoLabel label, String destinationId) {
    final legs = <JourneyLeg>[];
    var pendingTransferMinutes = 0;
    for (final connection in label.connections) {
      final route = connection.route;
      if (route == null) {
        pendingTransferMinutes += connection.durationMinutes;
        continue;
      }
      final fromStation = dataset.station(route.fromStationId);
      final toStation = dataset.station(route.toStationId);
      if (fromStation == null || toStation == null) {
        throw StateError(
          'A validated journey route lost its station reference.',
        );
      }
      legs.add(
        JourneyLeg(
          route: route,
          fromStation: fromStation,
          toStation: toStation,
          durationMinutes: route.durationMinutes + pendingTransferMinutes,
        ),
      );
      pendingTransferMinutes = 0;
    }
    if (pendingTransferMinutes > 0 && legs.isNotEmpty) {
      final destination = dataset.station(destinationId);
      if (destination == null) {
        throw StateError('A validated journey destination disappeared.');
      }
      legs[legs.length - 1] = legs.last
          .withDestinationAndAdditionalTransferMinutes(
            destination,
            pendingTransferMinutes,
          );
    }
    return JourneyPlan(
      legs: List.unmodifiable(legs),
      totalPriceEgp: label.price,
      totalMinutes: label.minutes,
    );
  }

  JourneySearchBenchmark benchmarkAStarVsDijkstra(
    String origin,
    String destination,
    String departureTime,
  ) {
    final departureMinute = _journeyMinuteOfDay(departureTime);
    if (departureMinute == null) {
      throw FormatException(
        'Departure time "$departureTime" must use HH:mm format.',
      );
    }
    final query = TripQuery(
      fromId: origin,
      toId: destination,
      departMinuteOfDay: departureMinute,
    );
    const iterations = 10;

    var dijkstraExpandedNodes = 0;
    var dijkstraElapsedMilliseconds = 0.0;
    _RouteCost? dijkstraCost;
    for (var iteration = 0; iteration < iterations; iteration++) {
      final metrics = _SearchMetrics();
      final stopwatch = Stopwatch()..start();
      final plan = _findRoute(query, preferPrice: false, metrics: metrics);
      stopwatch.stop();
      metrics.elapsedMilliseconds = stopwatch.elapsedMicroseconds / 1000;
      if (plan == null || metrics.finalCost == null) {
        throw StateError('Dijkstra found no route for the benchmark query.');
      }
      if (dijkstraCost != null &&
          metrics.finalCost!.compareTo(dijkstraCost) != 0) {
        throw StateError('Dijkstra returned inconsistent benchmark costs.');
      }
      dijkstraCost = metrics.finalCost;
      dijkstraExpandedNodes += metrics.nodesExpanded;
      dijkstraElapsedMilliseconds += metrics.elapsedMilliseconds;
    }

    var aStarExpandedNodes = 0;
    var aStarElapsedMilliseconds = 0.0;
    _RouteCost? aStarCost;
    for (var iteration = 0; iteration < iterations; iteration++) {
      final metrics = _SearchMetrics();
      final stopwatch = Stopwatch()..start();
      final plan = _aStarRoute(query, metrics: metrics);
      stopwatch.stop();
      metrics.elapsedMilliseconds = stopwatch.elapsedMicroseconds / 1000;
      if (plan == null || metrics.finalCost == null) {
        throw StateError('A* found no route for the benchmark query.');
      }
      if (aStarCost != null && metrics.finalCost!.compareTo(aStarCost) != 0) {
        throw StateError('A* returned inconsistent benchmark costs.');
      }
      aStarCost = metrics.finalCost;
      aStarExpandedNodes += metrics.nodesExpanded;
      aStarElapsedMilliseconds += metrics.elapsedMilliseconds;
    }

    final sameOptimalCost = dijkstraCost!.compareTo(aStarCost!) == 0;
    final result = JourneySearchBenchmark(
      iterations: iterations,
      dijkstraMeanExpandedNodes: dijkstraExpandedNodes / iterations,
      dijkstraAverageMilliseconds: dijkstraElapsedMilliseconds / iterations,
      aStarMeanExpandedNodes: aStarExpandedNodes / iterations,
      aStarAverageMilliseconds: aStarElapsedMilliseconds / iterations,
      sameOptimalCost: sameOptimalCost,
    );
    if (!result.sameOptimalCost) {
      throw StateError('A* optimal cost does not match Dijkstra.');
    }
    return result;
  }

  JourneySearchBenchmark runBenchmark() {
    final origin = dataset.stations.singleWhere(
      (station) => station.nameAr == 'القاهرة',
    );
    final destination = dataset.stations.singleWhere(
      (station) => station.nameAr == 'المنيا',
    );
    final result = benchmarkAStarVsDijkstra(origin.id, destination.id, '09:00');
    return result;
  }

  JourneyPlan? _aStarRoute(TripQuery query, {_SearchMetrics? metrics}) {
    if (query.fromId == query.toId ||
        dataset.station(query.fromId) == null ||
        dataset.station(query.toId) == null) {
      return null;
    }
    final adjacency = <String, List<_JourneyConnection>>{};
    for (final route in routes) {
      adjacency
          .putIfAbsent(route.fromStationId, () => [])
          .add(_JourneyConnection.route(route));
    }
    for (final transfer in _transfers) {
      adjacency
          .putIfAbsent(transfer.fromStationId, () => [])
          .add(_JourneyConnection.transfer(transfer));
    }

    final maximumSpeedKmh = _maximumModeSpeedKmh();
    final costs = <String, _RouteCost>{
      query.fromId: const _RouteCost(
        minutes: 0,
        price: 0,
        edges: 0,
        preferPrice: false,
      ),
    };
    final previous = <String, _JourneyConnection>{};
    final open = <String>{query.fromId};
    _RouteCost? bestDestinationCost;

    while (open.isNotEmpty) {
      String? current;
      _AStarPriority? currentPriority;
      for (final stationId in open) {
        final cost = costs[stationId];
        if (cost == null) continue;
        final priority = _AStarPriority(
          cost,
          _heuristicMinutes(stationId, query.toId, maximumSpeedKmh),
        );
        if (currentPriority == null ||
            priority.compareTo(currentPriority) < 0) {
          current = stationId;
          currentPriority = priority;
        }
      }
      if (current == null || currentPriority == null) break;
      if (bestDestinationCost != null &&
          currentPriority.estimatedTotalMinutes > bestDestinationCost.minutes) {
        break;
      }

      final currentCost = costs[current]!;
      open.remove(current);
      if (metrics != null) metrics.nodesExpanded++;
      if (current == query.toId) {
        if (bestDestinationCost == null ||
            currentCost.compareTo(bestDestinationCost) < 0) {
          bestDestinationCost = currentCost;
        }
        continue;
      }

      for (final connection in adjacency[current] ?? const []) {
        final candidate = currentCost.add(connection);
        final existing = costs[connection.toStationId];
        if (existing == null || candidate.compareTo(existing) < 0) {
          costs[connection.toStationId] = candidate;
          previous[connection.toStationId] = connection;
          open.add(connection.toStationId);
        }
      }
    }

    if (bestDestinationCost == null) return null;
    if (metrics != null) metrics.finalCost = bestDestinationCost;
    final connections = <_JourneyConnection>[];
    var cursor = query.toId;
    while (cursor != query.fromId) {
      final connection = previous[cursor];
      if (connection == null) return null;
      connections.add(connection);
      cursor = connection.fromStationId;
    }
    final legs = <JourneyLeg>[];
    var pendingTransferMinutes = 0;
    for (final connection in connections.reversed) {
      final route = connection.route;
      if (route == null) {
        pendingTransferMinutes += connection.durationMinutes;
        continue;
      }
      final fromStation = dataset.station(route.fromStationId);
      final toStation = dataset.station(route.toStationId);
      if (fromStation == null || toStation == null) {
        throw StateError(
          'A validated journey route lost its station reference.',
        );
      }
      legs.add(
        JourneyLeg(
          route: route,
          fromStation: fromStation,
          toStation: toStation,
          durationMinutes: route.durationMinutes + pendingTransferMinutes,
        ),
      );
      pendingTransferMinutes = 0;
    }
    if (pendingTransferMinutes > 0 && legs.isNotEmpty) {
      final destination = dataset.station(query.toId);
      if (destination == null) {
        throw StateError('A validated journey destination disappeared.');
      }
      legs[legs.length - 1] = legs.last
          .withDestinationAndAdditionalTransferMinutes(
            destination,
            pendingTransferMinutes,
          );
    }
    return JourneyPlan(
      legs: List.unmodifiable(legs),
      totalPriceEgp: legs.any((leg) => leg.route.priceEgp == null)
          ? null
          : legs.fold<double>(0, (total, leg) => total + leg.route.priceEgp!),
      totalMinutes: legs.fold<int>(
        0,
        (totalMinutes, leg) => totalMinutes + leg.durationMinutes,
      ),
    );
  }

  // Observed edge speeds keep the configured mode-speed bound admissible.
  double _maximumModeSpeedKmh() {
    var maximumSpeed = 0.0;
    var hasUnlocatedConnection = false;
    for (final route in routes) {
      final speed = switch (route.mode) {
        'train' => 120.0,
        'metro' || 'monorail_lrt' => 80.0,
        'bus_brt' || 'tram_ferry' => 60.0,
        _ => 0.0,
      };
      if (speed > maximumSpeed) maximumSpeed = speed;
      final from = dataset.station(route.fromStationId);
      final to = dataset.station(route.toStationId);
      if (from == null ||
          to == null ||
          !from.hasCoordinates ||
          !to.hasCoordinates) {
        hasUnlocatedConnection = true;
        continue;
      }
      final observedSpeed =
          _haversineDistanceKm(from, to) * 60 / route.durationMinutes;
      if (observedSpeed > maximumSpeed) maximumSpeed = observedSpeed;
    }
    for (final transfer in _transfers) {
      final from = dataset.station(transfer.fromStationId);
      final to = dataset.station(transfer.toStationId);
      if (from == null ||
          to == null ||
          !from.hasCoordinates ||
          !to.hasCoordinates) {
        hasUnlocatedConnection = true;
        continue;
      }
      final distanceKm = _haversineDistanceKm(from, to);
      if (transfer.durationMinutes == 0) {
        if (distanceKm > 0) return double.infinity;
        continue;
      }
      final observedSpeed = distanceKm * 60 / transfer.durationMinutes;
      if (observedSpeed > maximumSpeed) maximumSpeed = observedSpeed;
    }
    if (hasUnlocatedConnection) return double.infinity;
    return maximumSpeed == 0 ? 120 : maximumSpeed;
  }

  double _heuristicMinutes(
    String stationId,
    String destinationId,
    double maximumSpeedKmh,
  ) {
    final station = dataset.station(stationId);
    final destination = dataset.station(destinationId);
    if (station == null ||
        destination == null ||
        !station.hasCoordinates ||
        !destination.hasCoordinates) {
      return 0;
    }
    final distanceKm = _haversineDistanceKm(station, destination);
    return math.max(0, distanceKm / maximumSpeedKmh * 60 - 1e-9).toDouble();
  }

  JourneyPlan? _findRoute(
    TripQuery query, {
    required bool preferPrice,
    _SearchMetrics? metrics,
  }) {
    if (query.fromId == query.toId ||
        dataset.station(query.fromId) == null ||
        dataset.station(query.toId) == null) {
      return null;
    }
    final adjacency = <String, List<_JourneyConnection>>{};
    for (final route in routes) {
      if (preferPrice && route.priceEgp == null) continue;
      adjacency
          .putIfAbsent(route.fromStationId, () => [])
          .add(_JourneyConnection.route(route));
    }
    for (final transfer in _transfers) {
      adjacency
          .putIfAbsent(transfer.fromStationId, () => [])
          .add(_JourneyConnection.transfer(transfer));
    }

    final costs = <String, _RouteCost>{
      query.fromId: _RouteCost(
        minutes: 0,
        price: 0,
        edges: 0,
        preferPrice: preferPrice,
      ),
    };
    final previous = <String, _JourneyConnection>{};
    final remaining = <String>{
      query.fromId,
      ...adjacency.keys,
      for (final edges in adjacency.values)
        for (final edge in edges) edge.toStationId,
      query.toId,
    };

    while (remaining.isNotEmpty) {
      String? current;
      _RouteCost? currentCost;
      for (final stationId in remaining) {
        final cost = costs[stationId];
        if (cost != null &&
            (currentCost == null || cost.compareTo(currentCost) < 0)) {
          current = stationId;
          currentCost = cost;
        }
      }
      if (current == null) break;
      if (metrics != null) metrics.nodesExpanded++;
      if (current == query.toId) {
        if (metrics != null) metrics.finalCost = currentCost;
        break;
      }
      remaining.remove(current);
      for (final connection in adjacency[current] ?? const []) {
        if (!remaining.contains(connection.toStationId)) continue;
        final candidate = currentCost!.add(connection);
        final existing = costs[connection.toStationId];
        if (existing == null || candidate.compareTo(existing) < 0) {
          costs[connection.toStationId] = candidate;
          previous[connection.toStationId] = connection;
        }
      }
    }

    final totalCost = costs[query.toId];
    if (totalCost == null) return null;
    final connections = <_JourneyConnection>[];
    var cursor = query.toId;
    while (cursor != query.fromId) {
      final connection = previous[cursor];
      if (connection == null) return null;
      connections.add(connection);
      cursor = connection.fromStationId;
    }
    final legs = <JourneyLeg>[];
    var pendingTransferMinutes = 0;
    for (final connection in connections.reversed) {
      final route = connection.route;
      if (route == null) {
        pendingTransferMinutes += connection.durationMinutes;
        continue;
      }
      final fromStation = dataset.station(route.fromStationId);
      final toStation = dataset.station(route.toStationId);
      if (fromStation == null || toStation == null) {
        throw StateError(
          'A validated journey route lost its station reference.',
        );
      }
      legs.add(
        JourneyLeg(
          route: route,
          fromStation: fromStation,
          toStation: toStation,
          durationMinutes: route.durationMinutes + pendingTransferMinutes,
        ),
      );
      pendingTransferMinutes = 0;
    }
    if (pendingTransferMinutes > 0 && legs.isNotEmpty) {
      final destination = dataset.station(query.toId);
      if (destination == null) {
        throw StateError('A validated journey destination disappeared.');
      }
      legs[legs.length - 1] = legs.last
          .withDestinationAndAdditionalTransferMinutes(
            destination,
            pendingTransferMinutes,
          );
    }
    return JourneyPlan(
      legs: List.unmodifiable(legs),
      totalPriceEgp: legs.any((leg) => leg.route.priceEgp == null)
          ? null
          : legs.fold<double>(0, (total, leg) => total + leg.route.priceEgp!),
      totalMinutes: legs.fold<int>(
        0,
        (totalMinutes, leg) => totalMinutes + leg.durationMinutes,
      ),
    );
  }
}

List<JourneyRoute> _finalTripJourneyRoutes(
  Object? rawTrips,
  TransitDataset dataset,
) {
  if (rawTrips is! List) return const [];

  final stationsByNormalizedName = {
    for (final station in dataset.stations)
      normalizeArabic(station.nameAr): station,
  };
  final routes = <JourneyRoute>[];
  for (final (index, raw) in rawTrips.indexed) {
    if (raw is! Map<String, dynamic>) continue;
    final fromName = raw['from'];
    final toName = raw['to'];
    final departure = raw['departure'];
    final arrival = raw['arrival'];
    final duration = raw['durationMin'];
    final sourceRef = raw['source_ref'];
    if (fromName is! String ||
        toName is! String ||
        departure is! String ||
        !_isJourneyClock(departure) ||
        arrival is! String ||
        duration is! int ||
        duration < 1 ||
        sourceRef is! String ||
        sourceRef.trim().isEmpty) {
      continue;
    }

    final from = stationsByNormalizedName[normalizeArabic(fromName)];
    final to = stationsByNormalizedName[normalizeArabic(toName)];
    if (from == null || to == null || from.id == to.id) continue;

    final fares = raw['fares'];
    final prices = fares is List
        ? fares
              .whereType<Map<String, dynamic>>()
              .map((fare) => fare['price'])
              .whereType<num>()
              .where((price) => price.isFinite && price > 0)
              .map((price) => price.toDouble())
              .toList()
        : <double>[];
    final trainNumber = raw['trainNumber']?.toString().trim();
    routes.add(
      JourneyRoute(
        id: 'final-trip-$index',
        fromStationId: from.id,
        toStationId: to.id,
        mode: 'train',
        line: trainNumber == null || trainNumber.isEmpty
            ? 'ENR'
            : 'Train $trainNumber',
        priceEgp: prices.isEmpty
            ? null
            : prices.reduce((a, b) => a < b ? a : b),
        durationMinutes: duration,
        firstTrip: departure,
        lastTrip: departure,
        frequencyMinutes: 1440,
        isEstimated: raw['is_estimated'] == true || raw['status'] != 'verified',
        sourceRef: sourceRef,
      ),
    );
  }
  final recordedPairs = {
    for (final route in routes) '${route.fromStationId}|${route.toStationId}',
  };
  for (final route in List<JourneyRoute>.of(routes)) {
    if (recordedPairs.contains('${route.toStationId}|${route.fromStationId}')) {
      continue;
    }
    routes.add(
      JourneyRoute(
        id: '${route.id}-reverse',
        fromStationId: route.toStationId,
        toStationId: route.fromStationId,
        mode: route.mode,
        line: route.line,
        priceEgp: route.priceEgp,
        durationMinutes: route.durationMinutes,
        firstTrip: route.firstTrip,
        lastTrip: route.lastTrip,
        frequencyMinutes: route.frequencyMinutes,
        isEstimated: true,
        sourceRef: route.sourceRef,
      ),
    );
  }
  return routes;
}

Map<String, JourneyFareQuote> _buildFinalTripFareQuotes(
  Object? rawTrips,
  TransitDataset dataset,
) {
  if (rawTrips is! List) return const {};

  final stationsByName = {
    for (final station in dataset.stations) station.nameAr: station,
  };
  final pricesByPair = <String, List<double?>>{};
  final stationsByPair = <String, (TransitStation, TransitStation)>{};

  for (final rawTrip in rawTrips) {
    if (rawTrip is! Map<String, dynamic>) continue;
    final fromName = rawTrip['from'];
    final toName = rawTrip['to'];
    if (fromName is! String || toName is! String) continue;
    final from = stationsByName[fromName];
    final to = stationsByName[toName];
    if (from == null || to == null || from.id == to.id) continue;

    final pairId = '${from.id}|${to.id}';
    final prices = pricesByPair.putIfAbsent(pairId, () => [null, null]);
    stationsByPair[pairId] = (from, to);
    final fares = rawTrip['fares'];
    if (fares is! List) continue;
    for (final rawFare in fares) {
      if (rawFare is! Map<String, dynamic>) continue;
      final price = rawFare['price'];
      if (price is! num || !price.isFinite || price <= 0) continue;
      final index = switch (rawFare['class']) {
        'AC1' => 0,
        'AC2' => 1,
        _ => null,
      };
      if (index == null) continue;
      final current = prices[index];
      if (current == null || price < current) {
        prices[index] = price.toDouble();
      }
    }
  }

  final quotes = <String, JourneyFareQuote>{};
  for (final entry in pricesByPair.entries) {
    final (from, to) = stationsByPair[entry.key]!;
    quotes[entry.key] = JourneyFareQuote(
      legs: [
        JourneyFareLeg(
          fromStationId: from.id,
          toStationId: to.id,
          fromNameAr: from.nameAr,
          fromNameEn: from.nameEn,
          toNameAr: to.nameAr,
          toNameEn: to.nameEn,
          priceFirstEgp: entry.value[0],
          priceSecondEgp: entry.value[1],
          reason: 'FINAL train fare',
        ),
      ],
      noDirectTrain: false,
      reason: 'FINAL train fare',
    );
  }
  return quotes;
}

Map<String, dynamic> _matrixObject(Object? value) {
  if (value is Map<String, dynamic>) return value;
  throw const FormatException('ENR fare matrix must be an object.');
}

class _EnrFareMatrix {
  _EnrFareMatrix({
    required this.stationsById,
    required this.stationIdByAlias,
    required this.pairsById,
  });

  factory _EnrFareMatrix.fromJson(Map<String, dynamic> json) {
    final stationCount = json['station_count'];
    final pairCount = json['pair_count'];
    final rawStations = json['stations'];
    final rawExternalStations = json['external_stations'] ?? const [];
    final rawPairs = json['pairs'];
    final rawExternalPairs = json['external_pairs'] ?? const [];
    if (stationCount is! int ||
        pairCount is! int ||
        rawStations is! List ||
        rawExternalStations is! List ||
        rawPairs is! List ||
        rawExternalPairs is! List ||
        rawStations.length != stationCount ||
        rawPairs.length != pairCount ||
        pairCount != stationCount * stationCount) {
      throw const FormatException('ENR fare matrix counts are inconsistent.');
    }

    final stationsById = <String, _FareMatrixStation>{};
    final stationIdByAlias = <String, String>{};
    for (final raw in [...rawStations, ...rawExternalStations]) {
      if (raw is! Map<String, dynamic>) {
        throw const FormatException('Invalid ENR fare matrix station.');
      }
      final station = _FareMatrixStation.fromJson(raw);
      if (stationsById.containsKey(station.id)) {
        throw FormatException('Duplicate fare matrix station "${station.id}".');
      }
      stationsById[station.id] = station;
      for (final alias in [station.id, ...station.aliases]) {
        if (stationIdByAlias.containsKey(alias)) {
          throw FormatException(
            'Duplicate fare matrix station alias "$alias".',
          );
        }
        stationIdByAlias[alias] = station.id;
      }
    }

    final pairsById = <String, _FareMatrixPair>{};
    for (final raw in [...rawPairs, ...rawExternalPairs]) {
      if (raw is! Map<String, dynamic>) {
        throw const FormatException('Invalid ENR fare matrix pair.');
      }
      final pair = _FareMatrixPair.fromJson(raw);
      if (!stationsById.containsKey(pair.fromStationId) ||
          !stationsById.containsKey(pair.toStationId) ||
          (pair.viaStationId != null &&
              !stationsById.containsKey(pair.viaStationId))) {
        throw FormatException(
          'Fare matrix pair "${pair.fromStationId} -> ${pair.toStationId}" '
          'references an unknown station.',
        );
      }
      final id = _pairId(pair.fromStationId, pair.toStationId);
      if (pairsById.containsKey(id)) {
        throw FormatException('Duplicate fare matrix pair "$id".');
      }
      pairsById[id] = pair;
    }
    return _EnrFareMatrix(
      stationsById: Map.unmodifiable(stationsById),
      stationIdByAlias: Map.unmodifiable(stationIdByAlias),
      pairsById: Map.unmodifiable(pairsById),
    );
  }

  final Map<String, _FareMatrixStation> stationsById;
  final Map<String, String> stationIdByAlias;
  final Map<String, _FareMatrixPair> pairsById;

  JourneyFareQuote? quote(String fromAlias, String toAlias) {
    final fromId = stationIdByAlias[fromAlias];
    final toId = stationIdByAlias[toAlias];
    if (fromId == null || toId == null || fromId == toId) return null;
    final pair = _pair(fromId, toId);
    if (pair == null) return null;
    if (!pair.noDirectTrain) {
      return JourneyFareQuote(
        legs: List.unmodifiable([_leg(pair)]),
        noDirectTrain: false,
        reason: pair.reason,
      );
    }
    final viaStationId = pair.viaStationId;
    if (viaStationId == null) return null;
    final firstLeg = _pair(fromId, viaStationId);
    final secondLeg = _pair(viaStationId, toId);
    if (firstLeg == null || secondLeg == null) return null;
    return JourneyFareQuote(
      legs: List.unmodifiable([_leg(firstLeg), _leg(secondLeg)]),
      noDirectTrain: true,
      reason: pair.reason,
    );
  }

  _FareMatrixPair? _pair(String fromId, String toId) =>
      pairsById[_pairId(fromId, toId)];

  JourneyFareLeg _leg(_FareMatrixPair pair) {
    final from = stationsById[pair.fromStationId]!;
    final to = stationsById[pair.toStationId]!;
    return JourneyFareLeg(
      fromStationId: from.id,
      toStationId: to.id,
      fromNameAr: from.nameAr,
      fromNameEn: from.nameEn,
      toNameAr: to.nameAr,
      toNameEn: to.nameEn,
      priceFirstEgp: pair.priceFirstEgp,
      priceSecondEgp: pair.priceSecondEgp,
      reason: pair.reason,
    );
  }

  static String _pairId(String fromId, String toId) => '$fromId|$toId';
}

class _FareMatrixStation {
  const _FareMatrixStation({
    required this.id,
    required this.aliases,
    required this.nameAr,
    required this.nameEn,
  });

  factory _FareMatrixStation.fromJson(Map<String, dynamic> json) {
    final id = json['station_id'];
    final aliases = json['alias_station_ids'] ?? const [];
    final nameAr = json['name_ar'];
    final nameEn = json['name_en'];
    final lat = json['lat'];
    final lng = json['lng'];
    if (id is! String ||
        id.isEmpty ||
        aliases is! List ||
        aliases.any((alias) => alias is! String || alias.isEmpty) ||
        nameAr is! String ||
        nameEn is! String ||
        nameAr.isEmpty ||
        nameEn.isEmpty ||
        lat is! num ||
        lng is! num ||
        !lat.isFinite ||
        !lng.isFinite ||
        lat < -90 ||
        lat > 90 ||
        lng < -180 ||
        lng > 180) {
      throw const FormatException('Invalid ENR fare matrix station fields.');
    }
    return _FareMatrixStation(
      id: id,
      aliases: List.unmodifiable(aliases.cast<String>()),
      nameAr: nameAr,
      nameEn: nameEn,
    );
  }

  final String id;
  final List<String> aliases;
  final String nameAr;
  final String nameEn;
}

class _FareMatrixPair {
  const _FareMatrixPair({
    required this.fromStationId,
    required this.toStationId,
    required this.priceFirstEgp,
    required this.priceSecondEgp,
    required this.noDirectTrain,
    required this.viaStationId,
    required this.reason,
  });

  factory _FareMatrixPair.fromJson(Map<String, dynamic> json) {
    final fromId = json['from_station_id'];
    final toId = json['to_station_id'];
    final firstPrice = json['price_first'];
    final secondPrice = json['price_second'];
    final noDirect = json['no_direct_train'];
    final via = json['via_station_id'];
    final reason = json['reason'];
    if (fromId is! String ||
        fromId.isEmpty ||
        toId is! String ||
        toId.isEmpty ||
        (firstPrice != null &&
            (firstPrice is! num || !firstPrice.isFinite || firstPrice < 0)) ||
        (secondPrice != null &&
            (secondPrice is! num ||
                !secondPrice.isFinite ||
                secondPrice < 0)) ||
        noDirect is! bool ||
        (via != null && via is! String) ||
        reason is! String ||
        reason.isEmpty) {
      throw const FormatException('Invalid ENR fare matrix pair fields.');
    }
    if (noDirect && (via is! String || via.isEmpty)) {
      throw const FormatException(
        'A no-direct-train pair requires a via station.',
      );
    }
    return _FareMatrixPair(
      fromStationId: fromId,
      toStationId: toId,
      priceFirstEgp: (firstPrice as num?)?.toDouble(),
      priceSecondEgp: (secondPrice as num?)?.toDouble(),
      noDirectTrain: noDirect,
      viaStationId: via as String?,
      reason: reason,
    );
  }

  final String fromStationId;
  final String toStationId;
  final double? priceFirstEgp;
  final double? priceSecondEgp;
  final bool noDirectTrain;
  final String? viaStationId;
  final String reason;
}

class _JourneyTransfer {
  const _JourneyTransfer({
    required this.id,
    required this.fromStationId,
    required this.toStationId,
    required this.durationMinutes,
  });

  factory _JourneyTransfer.fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    final from = json['from_station_id'];
    final to = json['to_station_id'];
    final duration = json['duration_minutes'];
    if (id is! String ||
        id.isEmpty ||
        from is! String ||
        to is! String ||
        from == to ||
        duration is! int ||
        duration < 0) {
      throw const FormatException('Invalid journey transfer fields.');
    }
    return _JourneyTransfer(
      id: id,
      fromStationId: from,
      toStationId: to,
      durationMinutes: duration,
    );
  }

  final String id;
  final String fromStationId;
  final String toStationId;
  final int durationMinutes;
}

class _JourneyConnection {
  const _JourneyConnection({
    required this.fromStationId,
    required this.toStationId,
    required this.durationMinutes,
    required this.priceEgp,
    this.route,
  });

  factory _JourneyConnection.route(JourneyRoute route) => _JourneyConnection(
    fromStationId: route.fromStationId,
    toStationId: route.toStationId,
    durationMinutes: route.durationMinutes,
    priceEgp: route.priceEgp ?? 0,
    route: route,
  );

  factory _JourneyConnection.transfer(_JourneyTransfer transfer) =>
      _JourneyConnection(
        fromStationId: transfer.fromStationId,
        toStationId: transfer.toStationId,
        durationMinutes: transfer.durationMinutes,
        priceEgp: 0,
      );

  final String fromStationId;
  final String toStationId;
  final int durationMinutes;
  final double priceEgp;
  final JourneyRoute? route;
}

class _RouteCost implements Comparable<_RouteCost> {
  const _RouteCost({
    required this.minutes,
    required this.price,
    required this.edges,
    required this.preferPrice,
  });

  final int minutes;
  final double price;
  final int edges;
  final bool preferPrice;

  _RouteCost add(_JourneyConnection connection) => _RouteCost(
    minutes: minutes + connection.durationMinutes,
    price: price + connection.priceEgp,
    edges: edges + 1,
    preferPrice: preferPrice,
  );

  @override
  int compareTo(_RouteCost other) {
    final primary = preferPrice
        ? price.compareTo(other.price)
        : minutes.compareTo(other.minutes);
    if (primary != 0) return primary;
    final secondary = preferPrice
        ? minutes.compareTo(other.minutes)
        : price.compareTo(other.price);
    return secondary != 0 ? secondary : edges.compareTo(other.edges);
  }
}

class _ParetoCandidate {
  const _ParetoCandidate({
    required this.plan,
    required this.transfers,
    required this.signature,
  });

  final JourneyPlan plan;
  final int transfers;
  final String signature;

  bool dominates(_ParetoCandidate other) {
    final timeNoWorse = plan.totalMinutes <= other.plan.totalMinutes;
    final priceNoWorse = plan.totalPriceEgp! <= other.plan.totalPriceEgp!;
    final transfersNoWorse = transfers <= other.transfers;
    return timeNoWorse &&
        priceNoWorse &&
        transfersNoWorse &&
        (plan.totalMinutes < other.plan.totalMinutes ||
            plan.totalPriceEgp! < other.plan.totalPriceEgp! ||
            transfers < other.transfers);
  }
}

class _ParetoLabel implements Comparable<_ParetoLabel> {
  const _ParetoLabel({
    required this.stationId,
    required this.minutes,
    required this.price,
    required this.transfers,
    required this.connections,
  });

  final String stationId;
  final int minutes;
  final double price;
  final int transfers;
  final List<_JourneyConnection> connections;

  bool dominates(_ParetoLabel other) {
    final timeNoWorse = minutes <= other.minutes;
    final priceNoWorse = price <= other.price;
    final transfersNoWorse = transfers <= other.transfers;
    return timeNoWorse &&
        priceNoWorse &&
        transfersNoWorse &&
        (minutes < other.minutes ||
            price < other.price ||
            transfers < other.transfers);
  }

  @override
  int compareTo(_ParetoLabel other) {
    final timeOrder = minutes.compareTo(other.minutes);
    if (timeOrder != 0) return timeOrder;
    final priceOrder = price.compareTo(other.price);
    return priceOrder != 0 ? priceOrder : transfers.compareTo(other.transfers);
  }
}

class _SearchMetrics {
  int nodesExpanded = 0;
  double elapsedMilliseconds = 0;
  _RouteCost? finalCost;
}

class _AStarPriority implements Comparable<_AStarPriority> {
  const _AStarPriority(this.cost, this.heuristicMinutes);

  final _RouteCost cost;
  final double heuristicMinutes;

  double get estimatedTotalMinutes => cost.minutes + heuristicMinutes;

  @override
  int compareTo(_AStarPriority other) {
    final timeOrder = estimatedTotalMinutes.compareTo(
      other.estimatedTotalMinutes,
    );
    if (timeOrder != 0) return timeOrder;
    final fareOrder = cost.price.compareTo(other.cost.price);
    return fareOrder != 0 ? fareOrder : cost.edges.compareTo(other.cost.edges);
  }
}

double _haversineDistanceKm(TransitStation from, TransitStation to) {
  const earthRadiusKm = 6371.0;
  final latitudeFrom = from.lat * math.pi / 180;
  final latitudeTo = to.lat * math.pi / 180;
  final latitudeDelta = latitudeTo - latitudeFrom;
  final longitudeDelta = (to.lng - from.lng) * math.pi / 180;
  final sinLatitude = math.sin(latitudeDelta / 2);
  final sinLongitude = math.sin(longitudeDelta / 2);
  final a =
      sinLatitude * sinLatitude +
      math.cos(latitudeFrom) *
          math.cos(latitudeTo) *
          sinLongitude *
          sinLongitude;
  final boundedA = a.clamp(0.0, 1.0);
  return 2 *
      earthRadiusKm *
      math.atan2(math.sqrt(boundedA), math.sqrt(1 - boundedA));
}

List<JourneyRoute> _firestoreJourneyRoutes(
  Iterable<Map<String, dynamic>> documents,
  TransitDataset dataset,
) {
  final stations = {
    for (final station in dataset.stations) station.id: station,
  };
  final result = <JourneyRoute>[];
  for (final document in documents) {
    final from = document['from_station_id'] ?? document['fromStationId'];
    final to = document['to_station_id'] ?? document['toStationId'];
    final mode = _journeyMode(
      document['mode'] ??
          document['transport_type'] ??
          document['transportType'],
    );
    if (from is! String || to is! String || mode == null) continue;
    final first = stations[from];
    final second = stations[to];
    if (first == null || second == null) {
      continue;
    }
    final rawPrice = document['price_egp'] ?? document['price'];
    final rawDuration =
        document['duration_minutes'] ??
        document['duration_min'] ??
        document['durationMin'];
    final rawFirst = document['first_trip'];
    final rawLast = document['last_trip'];
    final rawFrequency =
        document['frequency_minutes'] ?? document['headway_min'];
    final id = document['document_id'] ?? document['id'];
    final line = document['line'] ?? document['line_id'];
    final sourceRef = document['source_ref'];
    final sourceUrl =
        document['source_url'] ?? document['verification_source'] ?? sourceRef;
    final sourceUri = sourceUrl is String ? Uri.tryParse(sourceUrl) : null;
    if (document['verification_status'] != 'verified' ||
        document['needs_review'] == true ||
        document['route_only'] == true ||
        document['is_estimated'] == true ||
        id is! String ||
        id.trim().isEmpty ||
        line is! String ||
        line.trim().isEmpty ||
        rawPrice is! num ||
        !rawPrice.isFinite ||
        rawPrice < 0 ||
        rawDuration is! int ||
        rawDuration < 1 ||
        !_isJourneyClock(rawFirst) ||
        !_isJourneyClock(rawLast) ||
        rawFrequency is! int ||
        rawFrequency < 1 ||
        sourceRef is! String ||
        sourceRef.trim().isEmpty ||
        sourceUri == null ||
        sourceUri.scheme != 'https' ||
        !sourceUri.hasAuthority) {
      continue;
    }
    result.add(
      JourneyRoute.fromJson({
        'id': id,
        'from_station_id': from,
        'to_station_id': to,
        'mode': mode,
        'line': line,
        'price_egp': rawPrice,
        'duration_minutes': rawDuration,
        'first_trip': rawFirst,
        'last_trip': rawLast,
        'frequency_minutes': rawFrequency,
        'verification_status': 'verified',
        'source_ref': sourceRef,
      }),
    );
  }
  return result;
}

String? _journeyMode(Object? value) => switch (value) {
  'train' || 'rail' => 'train',
  'metro' || 'subway' => 'metro',
  'lrt' || 'electric_train' || 'monorail' => 'monorail_lrt',
  'brt' => 'bus_brt',
  'bus' => 'metro',
  'cta' || 'tram' || 'ferry' || 'tram_ferry' => null,
  _ => null,
};
