import 'package:latlong2/latlong.dart';

import '../models/network.dart';
import 'nearest_station_service.dart';

class MeetingPointSuggestion {
  const MeetingPointSuggestion({
    required this.station,
    required this.firstArrival,
    required this.secondArrival,
    required this.firstWalkingMinutes,
    required this.secondWalkingMinutes,
  });

  final Station station;
  final DateTime firstArrival;
  final DateTime secondArrival;
  final int firstWalkingMinutes;
  final int secondWalkingMinutes;

  DateTime get latestArrival =>
      firstArrival.isAfter(secondArrival) ? firstArrival : secondArrival;

  int get waitingDifferenceMinutes =>
      (firstWalkingMinutes - secondWalkingMinutes).abs();
}

class MeetingPointMapData {
  const MeetingPointMapData({
    required this.firstLocation,
    required this.secondLocation,
    required this.suggestion,
  });

  final LatLng firstLocation;
  final LatLng secondLocation;
  final MeetingPointSuggestion suggestion;
}

class MeetingPointService {
  const MeetingPointService();

  static const _locationCodePrefix = 'TSM1:';

  List<MeetingPointSuggestion> findSuggestions({
    required Iterable<Station> stations,
    required LatLng firstLocation,
    required LatLng secondLocation,
    required double walkingSpeedKmh,
    required DateTime departureTime,
    int limit = 3,
  }) {
    NearestStationService.distanceMeters(
      firstLocation.latitude,
      firstLocation.longitude,
      secondLocation.latitude,
      secondLocation.longitude,
    );
    if (!walkingSpeedKmh.isFinite || walkingSpeedKmh <= 0) {
      throw ArgumentError.value(walkingSpeedKmh, 'walkingSpeedKmh');
    }
    if (limit < 1) throw ArgumentError.value(limit, 'limit');

    final suggestions = <MeetingPointSuggestion>[];
    for (final station in stations) {
      if (!_hasCoordinates(station)) continue;
      final firstMinutes = _walkingMinutes(
        NearestStationService.distanceMeters(
          firstLocation.latitude,
          firstLocation.longitude,
          station.latitude,
          station.longitude,
        ),
        walkingSpeedKmh,
      );
      final secondMinutes = _walkingMinutes(
        NearestStationService.distanceMeters(
          secondLocation.latitude,
          secondLocation.longitude,
          station.latitude,
          station.longitude,
        ),
        walkingSpeedKmh,
      );
      suggestions.add(
        MeetingPointSuggestion(
          station: station,
          firstWalkingMinutes: firstMinutes,
          secondWalkingMinutes: secondMinutes,
          firstArrival: departureTime.add(Duration(minutes: firstMinutes)),
          secondArrival: departureTime.add(Duration(minutes: secondMinutes)),
        ),
      );
    }

    suggestions.sort((first, second) {
      final latestArrivalOrder = first.latestArrival.compareTo(
        second.latestArrival,
      );
      if (latestArrivalOrder != 0) return latestArrivalOrder;
      final waitingOrder = first.waitingDifferenceMinutes.compareTo(
        second.waitingDifferenceMinutes,
      );
      if (waitingOrder != 0) return waitingOrder;
      return first.station.id.compareTo(second.station.id);
    });
    return suggestions.take(limit).toList();
  }

  String encodeLocationCode(LatLng location) {
    _validateLocation(location);
    return '$_locationCodePrefix'
        '${location.latitude.toStringAsFixed(5)},'
        '${location.longitude.toStringAsFixed(5)}';
  }

  LatLng decodeLocationCode(String code) {
    final normalized = code.trim();
    if (!normalized.startsWith(_locationCodePrefix)) {
      throw const FormatException('Unknown meeting-point location code.');
    }
    final coordinates = normalized.substring(_locationCodePrefix.length);
    final parts = coordinates.split(',');
    if (parts.length != 2) {
      throw const FormatException('Invalid meeting-point location code.');
    }
    final latitude = double.tryParse(parts[0]);
    final longitude = double.tryParse(parts[1]);
    if (latitude == null || longitude == null) {
      throw const FormatException('Invalid meeting-point location code.');
    }
    final location = LatLng(latitude, longitude);
    _validateLocation(location);
    return location;
  }

  static int _walkingMinutes(double distanceMeters, double speedKmh) =>
      (distanceMeters / (speedKmh * 1000 / 60)).ceil();

  static bool _hasCoordinates(Station station) =>
      station.hasCoordinates &&
      station.latitude.isFinite &&
      station.longitude.isFinite &&
      station.latitude >= -90 &&
      station.latitude <= 90 &&
      station.longitude >= -180 &&
      station.longitude <= 180 &&
      !(station.latitude == 0 && station.longitude == 0);

  static void _validateLocation(LatLng location) {
    NearestStationService.distanceMeters(
      location.latitude,
      location.longitude,
      location.latitude,
      location.longitude,
    );
  }
}
