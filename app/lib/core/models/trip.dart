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
  });

  factory TripLeg.fromJson(Map<String, dynamic> json) {
    return TripLeg(
      mode: TransitMode.values.byName(json['mode'] as String),
      lineCode: (json['line'] as String?) ?? '',
      from: LocalizedText.fromJson(json['from'] as Map<String, dynamic>),
      to: LocalizedText.fromJson(json['to'] as Map<String, dynamic>),
      minutes: json['minutes'] as int,
    );
  }

  final TransitMode mode;
  final String lineCode;
  final LocalizedText from;
  final LocalizedText to;
  final int minutes;

  Map<String, Object> toJson() => {
    'mode': mode.name,
    'line': lineCode,
    'from': from.values,
    'to': to.values,
    'minutes': minutes,
  };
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
  });

  final String fromId;
  final String toId;

  /// Minutes since midnight. `null` means "leave now".
  final int? departMinuteOfDay;

  @override
  bool operator ==(Object other) =>
      other is TripQuery &&
      other.fromId == fromId &&
      other.toId == toId &&
      other.departMinuteOfDay == departMinuteOfDay;

  @override
  int get hashCode => Object.hash(fromId, toId, departMinuteOfDay);
}
