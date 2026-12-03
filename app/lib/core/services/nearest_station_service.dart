import 'dart:math' as math;

import 'package:latlong2/latlong.dart';

import '../models/enums.dart';
import '../models/network.dart';

class NearestStation {
  const NearestStation({
    required this.station,
    required this.distanceMeters,
    required this.walkingMinutes,
    required this.exceedsWalkingLimit,
    this.locationAvailable = true,
  });

  final Station station;
  final double distanceMeters;
  final int walkingMinutes;
  final bool exceedsWalkingLimit;
  final bool locationAvailable;
}

class NearestStationService {
  static const earthRadiusMeters = 6371000.0;
  static const _initialRadiusMeters = 1000.0;
  static const _maximumRadiusMeters = math.pi * earthRadiusMeters;

  List<NearestStation> findNearest({
    required Iterable<Station> stations,
    required LatLng origin,
    required double walkingSpeedKmh,
    required int maxWalkingDistanceMeters,
    TransitMode? mode,
    int limit = 20,
    double? maxDistanceMeters,
  }) {
    _validateCoordinate(origin.latitude, origin.longitude);
    if (!walkingSpeedKmh.isFinite || walkingSpeedKmh <= 0) {
      throw ArgumentError.value(walkingSpeedKmh, 'walkingSpeedKmh');
    }
    if (maxWalkingDistanceMeters < 0) {
      throw ArgumentError.value(
        maxWalkingDistanceMeters,
        'maxWalkingDistanceMeters',
      );
    }
    if (limit < 1) throw ArgumentError.value(limit, 'limit');
    if (maxDistanceMeters != null &&
        (!maxDistanceMeters.isFinite || maxDistanceMeters < 0)) {
      throw ArgumentError.value(maxDistanceMeters, 'maxDistanceMeters');
    }

    final candidates = <String, Station>{
      for (final station in stations)
        if (station.hasCoordinates &&
            (mode == null || station.modes.contains(mode)))
          station.id: station,
    }.values.toList();
    if (candidates.isEmpty) return const [];

    var radius = _initialRadiusMeters;
    while (true) {
      final searchRadius = maxDistanceMeters == null
          ? radius
          : math.min(radius, maxDistanceMeters);
      final inBounds = _insideBoundingBox(candidates, origin, searchRadius);
      final ranked = inBounds.map((station) {
        final distance = distanceMeters(
          origin.latitude,
          origin.longitude,
          station.latitude,
          station.longitude,
        );
        final metersPerMinute = walkingSpeedKmh * 1000 / 60;
        return NearestStation(
          station: station,
          distanceMeters: distance,
          walkingMinutes: (distance / metersPerMinute).ceil(),
          exceedsWalkingLimit: distance > maxWalkingDistanceMeters,
        );
      }).toList()..sort((a, b) => a.distanceMeters.compareTo(b.distanceMeters));

      final withinRadius = ranked.where(
        (result) =>
            maxDistanceMeters == null ||
            result.distanceMeters <= maxDistanceMeters,
      );
      final enoughInsideRadius = ranked
              .where((result) => result.distanceMeters <= searchRadius)
              .length >=
          limit;
      if (enoughInsideRadius ||
          searchRadius >= (maxDistanceMeters ?? _maximumRadiusMeters)) {
        return withinRadius.take(limit).toList();
      }
      radius = math.min(
        radius * 2,
        maxDistanceMeters ?? _maximumRadiusMeters,
      );
    }
  }

  static double distanceMeters(
    double latitude1,
    double longitude1,
    double latitude2,
    double longitude2,
  ) {
    _validateCoordinate(latitude1, longitude1);
    _validateCoordinate(latitude2, longitude2);
    final lat1 = _radians(latitude1);
    final lat2 = _radians(latitude2);
    final deltaLat = _radians(latitude2 - latitude1);
    final deltaLon = _radians(longitude2 - longitude1);
    final a =
        math.pow(math.sin(deltaLat / 2), 2) +
        math.cos(lat1) * math.cos(lat2) * math.pow(math.sin(deltaLon / 2), 2);
    final normalizedHaversine = a.clamp(0.0, 1.0).toDouble();
    final angularDistance =
        2 *
        math.atan2(
          math.sqrt(normalizedHaversine),
          math.sqrt(1 - normalizedHaversine),
        );
    return earthRadiusMeters * angularDistance;
  }

  List<Station> _insideBoundingBox(
    List<Station> stations,
    LatLng origin,
    double radiusMeters,
  ) {
    final latitudeDelta = radiusMeters / earthRadiusMeters * 180 / math.pi;
    final minLatitude = math.max(-90.0, origin.latitude - latitudeDelta);
    final maxLatitude = math.min(90.0, origin.latitude + latitudeDelta);
    final longitudeScale = math.cos(_radians(origin.latitude)).abs();
    final longitudeDelta = longitudeScale < 0.000001
        ? 180.0
        : math.min(180.0, latitudeDelta / longitudeScale);
    return stations.where((station) {
      final longitudeDistance =
          ((station.longitude - origin.longitude + 540) % 360) - 180;
      return station.latitude >= minLatitude &&
          station.latitude <= maxLatitude &&
          longitudeDistance.abs() <= longitudeDelta;
    }).toList();
  }

  static double _radians(double degrees) => degrees * math.pi / 180;

  static void _validateCoordinate(double latitude, double longitude) {
    if (!latitude.isFinite ||
        !longitude.isFinite ||
        latitude < -90 ||
        latitude > 90 ||
        longitude < -180 ||
        longitude > 180) {
      throw ArgumentError('Coordinates must be valid WGS84 values');
    }
  }
}
