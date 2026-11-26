import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import '../config/emission_factors.dart';
import '../models/localized_text.dart';
import '../models/network.dart';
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

  /// Uses exact, unique station-name matches from the sourced station dataset.
  CarbonEstimate? estimate(Trip trip, {required List<Station> stations}) {
    if (trip.legs.isEmpty) return null;

    var distanceMeters = 0.0;
    var transitKgCo2e = 0.0;
    for (final leg in trip.legs) {
      final factor = EmissionFactors.forMode(leg.mode);
      if (factor == null) return null;
      final from = _findStation(leg.from, stations);
      final to = _findStation(leg.to, stations);
      if (from == null || to == null) return null;
      final fromCoordinate = TripCoordinate(
        latitude: from.latitude,
        longitude: from.longitude,
      );
      final toCoordinate = TripCoordinate(
        latitude: to.latitude,
        longitude: to.longitude,
      );
      if (!_hasStationCoordinates(fromCoordinate) ||
          !_hasStationCoordinates(toCoordinate)) {
        return null;
      }

      final legDistanceMeters = _distanceMeters(fromCoordinate, toCoordinate);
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

  Station? _findStation(LocalizedText name, List<Station> stations) {
    final matches = stations
        .where((station) => _namesMatch(name, station.name))
        .toList();
    return matches.length == 1 ? matches.single : null;
  }

  bool _namesMatch(LocalizedText first, LocalizedText second) {
    for (final entry in first.values.entries) {
      final otherName = second.values[entry.key];
      if (otherName != null &&
          entry.value.trim().isNotEmpty &&
          entry.value.trim() == otherName.trim()) {
        return true;
      }
    }
    return false;
  }

  bool _hasStationCoordinates(TripCoordinate coordinate) =>
      coordinate.isValid &&
      (coordinate.latitude != 0 || coordinate.longitude != 0);

  double _distanceMeters(TripCoordinate from, TripCoordinate to) {
    const earthRadiusMeters = 6371000.0;
    final latitudeDelta = _radians(to.latitude - from.latitude);
    final longitudeDelta = _radians(to.longitude - from.longitude);
    final haversine =
        math.pow(math.sin(latitudeDelta / 2), 2) +
        math.cos(_radians(from.latitude)) *
            math.cos(_radians(to.latitude)) *
            math.pow(math.sin(longitudeDelta / 2), 2);
    return earthRadiusMeters *
        2 *
        math.asin(math.sqrt(haversine.clamp(0.0, 1.0)));
  }

  double _radians(double degrees) => degrees * math.pi / 180;
}
