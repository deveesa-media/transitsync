import 'package:latlong2/latlong.dart';

import '../config/app_config.dart';
import '../models/network.dart';
import '../models/transit_data.dart';
import '../models/trip.dart';
import 'nearest_station_service.dart';

enum SafetyFactorKind { walkingDistance, timeOfDay, stationSource, lighting }

enum SafetyConfidence { high, medium, low }

class SafetyFactorResult {
  const SafetyFactorResult({
    required this.kind,
    required this.score,
    this.distanceMeters,
    this.isDaytime,
    this.stationSources = const [],
    this.isLit,
  });

  final SafetyFactorKind kind;
  final int? score;
  final int? distanceMeters;
  final bool? isDaytime;
  final List<DataSource> stationSources;
  final bool? isLit;
}

class SafetyScoreResult {
  const SafetyScoreResult({
    required this.score,
    required this.confidence,
    required this.coverage,
    required this.factors,
  });

  final int? score;
  final SafetyConfidence confidence;
  final double coverage;
  final List<SafetyFactorResult> factors;
}

class SafetyScoredTrip {
  const SafetyScoredTrip({required this.trip, required this.result});

  final Trip trip;
  final SafetyScoreResult result;
}

class SafetyScoringService {
  const SafetyScoringService();

  SafetyScoreResult scoreTrip({
    required Trip trip,
    required Iterable<Station> stations,
    required Station? originStation,
    required Station? destinationStation,
    required double walkingSpeedKmh,
  }) {
    if (!walkingSpeedKmh.isFinite || walkingSpeedKmh <= 0) {
      throw ArgumentError.value(walkingSpeedKmh, 'walkingSpeedKmh');
    }
    final stationList = stations.toList();
    final factors = [
      _walkingDistanceFactor(
        stations: stationList,
        originStation: originStation,
        walkingSpeedKmh: walkingSpeedKmh,
      ),
      _timeOfDayFactor(trip.departureMinuteOfDay),
      _stationSourceFactor(originStation, destinationStation),
      _lightingFactor(originStation, destinationStation),
    ];

    var weightedScore = 0.0;
    var knownWeight = 0.0;
    for (final factor in factors) {
      final weight = _weightFor(factor.kind);
      if (factor.score == null) continue;
      weightedScore += factor.score! * weight;
      knownWeight += weight;
    }

    final totalWeight =
        AppConfig.safetyWalkingDistanceWeight +
        AppConfig.safetyTimeOfDayWeight +
        AppConfig.safetyStationSourceWeight +
        AppConfig.safetyLightingWeight;
    final coverage = knownWeight / totalWeight;
    final score = knownWeight == 0
        ? null
        : (weightedScore / knownWeight).round().clamp(0, 100).toInt();
    final confidence = coverage >= AppConfig.safetyConfidenceHighThreshold
        ? SafetyConfidence.high
        : coverage >= AppConfig.safetyConfidenceMediumThreshold
        ? SafetyConfidence.medium
        : SafetyConfidence.low;

    return SafetyScoreResult(
      score: score,
      confidence: confidence,
      coverage: coverage,
      factors: factors,
    );
  }

  List<SafetyScoredTrip> rankTrips({
    required Iterable<Trip> trips,
    required Iterable<Station> stations,
    required Station? originStation,
    required Station? destinationStation,
    required double walkingSpeedKmh,
  }) {
    final stationList = stations.toList();
    final ranked = [
      for (final trip in trips)
        SafetyScoredTrip(
          trip: trip,
          result: scoreTrip(
            trip: trip,
            stations: stationList,
            originStation: originStation,
            destinationStation: destinationStation,
            walkingSpeedKmh: walkingSpeedKmh,
          ),
        ),
    ];
    ranked.sort((first, second) {
      final firstScore = first.result.score;
      final secondScore = second.result.score;
      if (firstScore != secondScore) {
        if (firstScore == null) return 1;
        if (secondScore == null) return -1;
        return secondScore.compareTo(firstScore);
      }
      final durationOrder = first.trip.totalMinutes.compareTo(
        second.trip.totalMinutes,
      );
      if (durationOrder != 0) return durationOrder;
      return first.trip.id.compareTo(second.trip.id);
    });
    return ranked;
  }

  SafetyFactorResult _walkingDistanceFactor({
    required List<Station> stations,
    required Station? originStation,
    required double walkingSpeedKmh,
  }) {
    if (originStation == null || !_hasCoordinates(originStation)) {
      return const SafetyFactorResult(
        kind: SafetyFactorKind.walkingDistance,
        score: null,
      );
    }
    final validStations = stations.where(_hasCoordinates).toList();
    if (validStations.isEmpty) {
      return const SafetyFactorResult(
        kind: SafetyFactorKind.walkingDistance,
        score: null,
      );
    }
    final nearest = NearestStationService().findNearest(
      stations: validStations,
      origin: LatLng(originStation.latitude, originStation.longitude),
      walkingSpeedKmh: walkingSpeedKmh,
      maxWalkingDistanceMeters: AppConfig.safetyWalkingDistanceScoreRangeMeters,
      limit: 1,
    );
    if (nearest.isEmpty) {
      return const SafetyFactorResult(
        kind: SafetyFactorKind.walkingDistance,
        score: null,
      );
    }
    final distanceMeters = nearest.first.distanceMeters.round();
    final score =
        (100 *
                (1 -
                    distanceMeters /
                        AppConfig.safetyWalkingDistanceScoreRangeMeters))
            .round()
            .clamp(0, 100)
            .toInt();
    return SafetyFactorResult(
      kind: SafetyFactorKind.walkingDistance,
      score: score,
      distanceMeters: distanceMeters,
    );
  }

  SafetyFactorResult _timeOfDayFactor(int minuteOfDay) {
    if (minuteOfDay < 0 || minuteOfDay >= 1440) {
      return const SafetyFactorResult(
        kind: SafetyFactorKind.timeOfDay,
        score: null,
      );
    }
    final isDaytime =
        minuteOfDay >= AppConfig.safetyDaylightStartMinute &&
        minuteOfDay < AppConfig.safetyNightStartMinute;
    return SafetyFactorResult(
      kind: SafetyFactorKind.timeOfDay,
      score: isDaytime
          ? AppConfig.safetyDaylightScore
          : AppConfig.safetyNightScore,
      isDaytime: isDaytime,
    );
  }

  SafetyFactorResult _stationSourceFactor(
    Station? originStation,
    Station? destinationStation,
  ) {
    if (originStation == null || destinationStation == null) {
      return const SafetyFactorResult(
        kind: SafetyFactorKind.stationSource,
        score: null,
      );
    }
    final sources = {originStation.source, destinationStation.source}.toList();
    final knownScores = sources.map(_sourceScore).toList();
    if (knownScores.any((score) => score == null)) {
      return const SafetyFactorResult(
        kind: SafetyFactorKind.stationSource,
        score: null,
      );
    }
    final score =
        knownScores.cast<int>().reduce((first, second) => first + second) /
        knownScores.length;
    return SafetyFactorResult(
      kind: SafetyFactorKind.stationSource,
      score: score.round(),
      stationSources: sources,
    );
  }

  SafetyFactorResult _lightingFactor(
    Station? originStation,
    Station? destinationStation,
  ) {
    if (originStation?.lit == null || destinationStation?.lit == null) {
      return const SafetyFactorResult(
        kind: SafetyFactorKind.lighting,
        score: null,
      );
    }
    final isLit = originStation!.lit! && destinationStation!.lit!;
    return SafetyFactorResult(
      kind: SafetyFactorKind.lighting,
      score: isLit
          ? AppConfig.safetyLitStationScore
          : AppConfig.safetyUnlitStationScore,
      isLit: isLit,
    );
  }

  double _weightFor(SafetyFactorKind kind) => switch (kind) {
    SafetyFactorKind.walkingDistance => AppConfig.safetyWalkingDistanceWeight,
    SafetyFactorKind.timeOfDay => AppConfig.safetyTimeOfDayWeight,
    SafetyFactorKind.stationSource => AppConfig.safetyStationSourceWeight,
    SafetyFactorKind.lighting => AppConfig.safetyLightingWeight,
  };

  int? _sourceScore(DataSource source) => switch (source) {
    DataSource.official => AppConfig.safetyOfficialStationScore,
    DataSource.googleMaps => AppConfig.safetyOpenDataStationScore,
    DataSource.openData => AppConfig.safetyOpenDataStationScore,
    DataSource.osm => AppConfig.safetyOsmStationScore,
    DataSource.unknown => null,
  };

  bool _hasCoordinates(Station station) =>
      station.hasCoordinates &&
      station.latitude.isFinite &&
      station.longitude.isFinite &&
      station.latitude >= -90 &&
      station.latitude <= 90 &&
      station.longitude >= -180 &&
      station.longitude <= 180 &&
      !(station.latitude == 0 && station.longitude == 0);
}
