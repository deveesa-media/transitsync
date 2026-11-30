import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../utils/formatters.dart';

@immutable
class BackendTrip {
  const BackendTrip({
    required this.fromCode,
    required this.fromNameAr,
    required this.toCode,
    required this.toNameAr,
    required this.line,
    required this.durationMin,
    required this.transfers,
    this.departureTime,
  });

  factory BackendTrip.fromJson(Map<String, dynamic> json) {
    return BackendTrip(
      fromCode: json['from_code'] as String,
      fromNameAr: json['from_name_ar'] as String,
      toCode: json['to_code'] as String,
      toNameAr: json['to_name_ar'] as String,
      line: json['line'] as String,
      durationMin: json['duration_min'] as int,
      transfers: json['transfers'] as int,
      departureTime: json['departure_time'] as String?,
    );
  }

  final String fromCode;
  final String fromNameAr;
  final String toCode;
  final String toNameAr;
  final String line;
  final int durationMin;
  final int transfers;
  final String? departureTime;

  int? get departureMinuteOfDay =>
      departureTime == null ? null : parseClock(departureTime!);

  String get favoriteId => jsonEncode([
    fromCode,
    toCode,
    line,
    departureTime,
    durationMin,
    transfers,
  ]);

  Map<String, Object> toJson() => {
    'from_code': fromCode,
    'from_name_ar': fromNameAr,
    'to_code': toCode,
    'to_name_ar': toNameAr,
    'line': line,
    'duration_min': durationMin,
    'transfers': transfers,
    'departure_time': ?departureTime,
  };
}
