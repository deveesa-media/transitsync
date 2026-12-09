import 'package:flutter/foundation.dart';

import '../utils/formatters.dart';
import 'enums.dart';
import 'localized_text.dart';

@immutable
class TripLeg {
  const TripLeg({
    required this.mode,
    required this.lineCode,
    required this.from,
    required this.to,
    required this.minutes,
    this.geometry,
  });

  factory TripLeg.fromJson(Map<String, dynamic> json) {
    List<TripCoordinate>? geometry;
    if (json.containsKey('geometry')) {
      final points = json['geometry'];
      if (points is! List || points.length < 2) {
        throw const FormatException(
          'trip.leg.geometry: expected at least two points',
        );
      }
      geometry = points.map((point) {
        if (point is! List ||
            point.length != 2 ||
            point.any((coordinate) => coordinate is! num)) {
          throw const FormatException(
            'trip.leg.geometry: expected [latitude, longitude]',
          );
        }
        return TripCoordinate(
          latitude: (point[0] as num).toDouble(),
          longitude: (point[1] as num).toDouble(),
        );
      }).toList();
      if (geometry.any((point) => !point.isValid)) {
        throw const FormatException('trip.leg.geometry: invalid coordinates');
      }
    }
    return TripLeg(
      mode: TransitMode.values.byName(json['mode'] as String),
      lineCode: (json['line'] as String?) ?? '',
      from: LocalizedText.fromJson(json['from'] as Map<String, dynamic>),
      to: LocalizedText.fromJson(json['to'] as Map<String, dynamic>),
      minutes: json['minutes'] as int,
      geometry: geometry,
    );
  }

  final TransitMode mode;
  final String lineCode;
  final LocalizedText from;
  final LocalizedText to;
  final int minutes;
  final List<TripCoordinate>? geometry;

  Map<String, Object> toJson() => {
    'mode': mode.name,
    'line': lineCode,
    'from': from.values,
    'to': to.values,
    'minutes': minutes,
    if (geometry != null)
      'geometry': geometry!
          .map((point) => [point.latitude, point.longitude])
          .toList(),
  };
}

@immutable
class TripCoordinate {
  const TripCoordinate({required this.latitude, required this.longitude});

  final double latitude;
  final double longitude;

  bool get isValid =>
      latitude.isFinite &&
      longitude.isFinite &&
      latitude >= -90 &&
      latitude <= 90 &&
      longitude >= -180 &&
      longitude <= 180;

  @override
  bool operator ==(Object other) =>
      other is TripCoordinate &&
      other.latitude == latitude &&
      other.longitude == longitude;

  @override
  int get hashCode => Object.hash(latitude, longitude);
}

@immutable
class Trip {
  const Trip({
    required this.id,
    required this.departureMinuteOfDay,
    required this.totalMinutes,
    required this.waitMinutes,
    required this.transfers,
    required this.crowd,
    required this.crowdSource,
    required this.isLive,
    required this.legs,
  });

  factory Trip.fromJson(Map<String, dynamic> json) {
    return Trip(
      id: json['id'] as String,
      departureMinuteOfDay: parseClock(json['departure'] as String),
      totalMinutes: json['totalMinutes'] as int,
      waitMinutes: json['waitMinutes'] as int,
      transfers: json['transfers'] as int,
      crowd: CrowdLevel.values.byName(json['crowdLevel'] as String),
      crowdSource: CrowdSource.values.byName(json['crowdSource'] as String),
      isLive: json['isLive'] as bool,
      legs: (json['legs'] as List<dynamic>)
          .map((e) => TripLeg.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  final String id;
  final int departureMinuteOfDay;
  final int totalMinutes;
  final int waitMinutes;
  final int transfers;
  final CrowdLevel crowd;
  final CrowdSource crowdSource;
  final bool isLive;
  final List<TripLeg> legs;

  int get arrivalMinuteOfDay => (departureMinuteOfDay + totalMinutes) % 1440;

  Set<TransitMode> get modes => legs.map((leg) => leg.mode).toSet();

  Map<String, Object> toJson() => {
    'id': id,
    'departure': formatClock(departureMinuteOfDay),
    'totalMinutes': totalMinutes,
    'waitMinutes': waitMinutes,
    'transfers': transfers,
    'crowdLevel': crowd.name,
    'crowdSource': crowdSource.name,
    'isLive': isLive,
    'legs': legs.map((leg) => leg.toJson()).toList(),
  };
}

@immutable
class TripQuery {
  const TripQuery({
    required this.fromId,
    required this.toId,
    this.departMinuteOfDay,
    this.regionId,
  });

  final String fromId;
  final String toId;

  /// Minutes since midnight. `null` means "leave now".
  final int? departMinuteOfDay;
  final String? regionId;

  @override
  bool operator ==(Object other) =>
      other is TripQuery &&
      other.fromId == fromId &&
      other.toId == toId &&
      other.departMinuteOfDay == departMinuteOfDay &&
      other.regionId == regionId;

  @override
  int get hashCode => Object.hash(fromId, toId, departMinuteOfDay, regionId);
}
