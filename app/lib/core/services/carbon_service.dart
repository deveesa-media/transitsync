import 'dart:math' as math;

import '../../ai/savings.dart';
import '../models/enums.dart';
import '../models/trip.dart';
import 'journey_planner.dart';

class CarbonService {
  const CarbonService();

  double? estimatedLegCo2SavingsKg(JourneyLeg leg) {
    final modeFactor = switch (leg.route.mode) {
      'train' => EmissionFactors2024.train,
      'metro' => EmissionFactors2024.metro,
      'bus_brt' => EmissionFactors2024.bus,
      _ => null,
    };
    final distanceKm = _straightLineDistanceKm(
      leg.fromStation.lat,
      leg.fromStation.lng,
      leg.toStation.lat,
      leg.toStation.lng,
      hasFromCoordinates: leg.fromStation.hasCoordinates,
      hasToCoordinates: leg.toStation.hasCoordinates,
    );
    if (distanceKm == null) return null;

    return calculateSavings(
      km: distanceKm,
      carFactor: EmissionFactors2024.car,
      modeFactor: modeFactor,
    ).savedCo2Kg;
  }

  double? estimatedJourneyCo2SavingsKg(JourneyPlan plan) {
    if (plan.legs.isEmpty) return null;
    var total = 0.0;
    for (final leg in plan.legs) {
      final savedKg = estimatedLegCo2SavingsKg(leg);
      if (savedKg == null) return null;
      total += savedKg;
    }
    return total;
  }

  double? co2SavedKg({required Trip trip, required double actualDistanceKm}) {
    if (!actualDistanceKm.isFinite ||
        actualDistanceKm <= 0 ||
        trip.legs.isEmpty ||
        trip.modes.length != 1) {
      return null;
    }

    final modeFactor = switch (trip.modes.single) {
      TransitMode.train => EmissionFactors2024.train,
      TransitMode.metro => EmissionFactors2024.metro,
      TransitMode.bus => EmissionFactors2024.bus,
      _ => null,
    };
    final result = calculateSavings(
      km: actualDistanceKm,
      carFactor: EmissionFactors2024.car,
      modeFactor: modeFactor,
    );
    return result.savedCo2Kg;
  }

  double? _straightLineDistanceKm(
    double fromLatitude,
    double fromLongitude,
    double toLatitude,
    double toLongitude, {
    required bool hasFromCoordinates,
    required bool hasToCoordinates,
  }) {
    if (!hasFromCoordinates ||
        !hasToCoordinates ||
        ![
          fromLatitude,
          fromLongitude,
          toLatitude,
          toLongitude,
        ].every((value) => value.isFinite) ||
        fromLatitude < -90 ||
        fromLatitude > 90 ||
        toLatitude < -90 ||
        toLatitude > 90 ||
        fromLongitude < -180 ||
        fromLongitude > 180 ||
        toLongitude < -180 ||
        toLongitude > 180) {
      return null;
    }

    const earthRadiusKm = 6371.0088;
    final latitudeDelta = _radians(toLatitude - fromLatitude);
    final longitudeDelta = _radians(toLongitude - fromLongitude);
    final haversine =
        math.pow(math.sin(latitudeDelta / 2), 2) +
        math.cos(_radians(fromLatitude)) *
            math.cos(_radians(toLatitude)) *
            math.pow(math.sin(longitudeDelta / 2), 2);
    final boundedHaversine = haversine.clamp(0.0, 1.0);
    return 2 *
        earthRadiusKm *
        math.atan2(
          math.sqrt(boundedHaversine),
          math.sqrt(1 - boundedHaversine),
        );
  }

  double _radians(double degrees) => degrees * math.pi / 180;
}
