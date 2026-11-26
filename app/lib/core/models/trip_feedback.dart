import 'package:flutter/foundation.dart';

enum FeedbackIssue {
  crowded,
  recklessDriver,
  airConditioning,
  darkStation,
  newRoute,
}

enum DriverFeedback { good, no, notApplicable }

@immutable
class TripFeedback {
  const TripFeedback({
    required this.id,
    required this.fromStationId,
    required this.toStationId,
    required this.stationId,
    required this.regionId,
    required this.rating,
    required this.driverFeedback,
    required this.issue,
    required this.createdAt,
    this.lineId,
    this.note,
  });

  factory TripFeedback.fromJson(Map<String, Object?> json) {
    final issueValue = json['issue'];
    final driverFeedbackValue = json['driver_feedback'];
    final createdAtValue = json['created_at'];
    final ratingValue = json['rating'];
    if (json['id'] is! String ||
        json['from_station_id'] is! String ||
        json['to_station_id'] is! String ||
        json['station_id'] is! String ||
        json['region_id'] is! String ||
        ratingValue is! int ||
        ratingValue < 1 ||
        ratingValue > 5 ||
        issueValue is! String ||
        driverFeedbackValue is! String ||
        createdAtValue is! String ||
        DateTime.tryParse(createdAtValue) == null ||
        (json['line_id'] != null && json['line_id'] is! String) ||
        (json['note'] != null && json['note'] is! String)) {
      throw const FormatException('Invalid trip feedback record.');
    }

    final issue = FeedbackIssue.values.where(
      (value) => value.name == issueValue,
    );
    final driverFeedback = DriverFeedback.values.where(
      (value) => value.name == driverFeedbackValue,
    );
    if (issue.isEmpty || driverFeedback.isEmpty) {
      throw const FormatException('Invalid trip feedback category.');
    }
    return TripFeedback(
      id: json['id'] as String,
      fromStationId: json['from_station_id'] as String,
      toStationId: json['to_station_id'] as String,
      stationId: json['station_id'] as String,
      regionId: json['region_id'] as String,
      lineId: json['line_id'] as String?,
      rating: ratingValue,
      driverFeedback: driverFeedback.first,
      issue: issue.first,
      note: json['note'] as String?,
      createdAt: DateTime.parse(createdAtValue),
    );
  }

  final String id;
  final String fromStationId;
  final String toStationId;
  final String stationId;
  final String regionId;
  final String? lineId;
  final int rating;
  final DriverFeedback driverFeedback;
  final FeedbackIssue issue;
  final String? note;
  final DateTime createdAt;

  Map<String, Object?> toJson() => {
    'id': id,
    'from_station_id': fromStationId,
    'to_station_id': toStationId,
    'station_id': stationId,
    'region_id': regionId,
    'line_id': lineId,
    'rating': rating,
    'driver_feedback': driverFeedback.name,
    'issue': issue.name,
    'note': note,
    'created_at': createdAt.toIso8601String(),
  };
}
