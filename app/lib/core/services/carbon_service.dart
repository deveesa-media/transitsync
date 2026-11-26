import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import '../config/emission_factors.dart';
import '../models/trip.dart';

@immutable
class CarbonEstimate {
  const CarbonEstimate({
    required this.distanceMeters,
    required this.privateCarKgCo2e,
    required this.transitKgCo2e,
  });

  final double distanceMeters;
  final double privateCarKgCo2e;
  final double transitKgCo2e;

  double get netSavingsKgCo2e => privateCarKgCo2e - transitKgCo2e;

  double get treeYearsEquivalent => netSavingsKgCo2e > 0
      ? netSavingsKgCo2e / EmissionFactors.urbanTreeKgCo2PerYear
      : 0;
}

class CarbonService {
  const CarbonService();

  /// Returns null unless every leg has sourced route geometry and a supported
  /// emission factor. Straight-line station distances are never substituted.
  CarbonEstimate? estimate(Trip trip) {
    if (trip.legs.isEmpty) return null;

    var distanceMeters = 0.0;
    var transitKgCo2e = 0.0;
    for (final leg in trip.legs) {
      final geometry = leg.geometry;
      final factor = EmissionFactors.forMode(leg.mode);
      if (geometry == null || geometry.length < 2 || factor == null) {
        return null;
      }

      var legDistanceMeters = 0.0;
      for (var index = 1; index < geometry.length; index++) {
        final from = geometry[index - 1];
        final to = geometry[index];
        if (!from.isValid || !to.isValid) return null;
        legDistanceMeters += _distanceMeters(from, to);
      }
      distanceMeters += legDistanceMeters;
      transitKgCo2e += legDistanceMeters / 1000 * factor;
    }

    return CarbonEstimate(
      distanceMeters: distanceMeters,
      privateCarKgCo2e:
          distanceMeters / 1000 * EmissionFactors.privateCarKgCo2ePerKm,
      transitKgCo2e: transitKgCo2e,
    );
  }

  double _distanceMeters(TripCoordinate from, TripCoordinate to) {
    const earthRadiusMeters = 6371000.0;
    final latitudeDelta = _radians(to.latitude - from.latitude);
    final longitudeDelta = _radians(to.longitude - from.longitude);
    final haversine =
        math.pow(math.sin(latitudeDelta / 2), 2) +
        math.cos(_radians(from.latitude)) *
            math.cos(_radians(to.latitude)) *
            math.pow(math.sin(longitudeDelta / 2), 2);
    return earthRadiusMeters * 2 * math.asin(math.sqrt(haversine));
  }

  double _radians(double degrees) => degrees * math.pi / 180;
}
