import 'package:latlong2/latlong.dart';

import '../config/app_config.dart';
import '../models/trip_feedback.dart';
import 'nearest_station_service.dart';

class FeedbackAlert {
  const FeedbackAlert({
    required this.issue,
    required this.regionId,
    required this.lineId,
    required this.count,
    required this.center,
    required this.feedbackIds,
  });

  final FeedbackIssue issue;
  final String regionId;
  final String? lineId;
  final int count;
  final LatLng center;
  final List<String> feedbackIds;
}

class FeedbackAlertService {
  const FeedbackAlertService();

  List<FeedbackAlert> findRepeatedIssues({
    required Iterable<TripFeedback> feedback,
    required Map<String, LatLng> stationLocations,
    int minimumReports = AppConfig.feedbackAlertMinimumReports,
    int maximumDiameterMeters = AppConfig.feedbackAlertMaximumDiameterMeters,
  }) {
    if (minimumReports < 2) {
      throw ArgumentError.value(minimumReports, 'minimumReports');
    }
    if (maximumDiameterMeters <= 0) {
      throw ArgumentError.value(maximumDiameterMeters, 'maximumDiameterMeters');
    }

    final groups = <(FeedbackIssue, String, String?), List<TripFeedback>>{};
    for (final item in feedback) {
      if (!stationLocations.containsKey(item.stationId)) continue;
      groups
          .putIfAbsent((item.issue, item.regionId, item.lineId), () => [])
          .add(item);
    }

    final alerts = <FeedbackAlert>[];
    for (final entry in groups.entries) {
      final remaining = [...entry.value]
        ..sort((first, second) => first.createdAt.compareTo(second.createdAt));
      while (remaining.isNotEmpty) {
        final anchor = remaining.removeAt(0);
        final anchorLocation = stationLocations[anchor.stationId]!;
        final cluster = [anchor];
        for (final candidate in [...remaining]) {
          final candidateLocation = stationLocations[candidate.stationId]!;
          final withinDiameter = cluster.every((member) {
            final memberLocation = stationLocations[member.stationId]!;
            return NearestStationService.distanceMeters(
                  memberLocation.latitude,
                  memberLocation.longitude,
                  candidateLocation.latitude,
                  candidateLocation.longitude,
                ) <=
                maximumDiameterMeters;
          });
          if (withinDiameter) cluster.add(candidate);
        }
        remaining.removeWhere(cluster.contains);
        if (cluster.length < minimumReports) continue;

        final locations = [
          for (final item in cluster) stationLocations[item.stationId]!,
        ];
        alerts.add(
          FeedbackAlert(
            issue: entry.key.$1,
            regionId: entry.key.$2,
            lineId: entry.key.$3,
            count: cluster.length,
            center: LatLng(
              locations
                      .map((location) => location.latitude)
                      .reduce((first, second) => first + second) /
                  locations.length,
              locations
                      .map((location) => location.longitude)
                      .reduce((first, second) => first + second) /
                  locations.length,
            ),
            feedbackIds: cluster.map((item) => item.id).toList(),
          ),
        );
      }
    }
    alerts.sort((first, second) => second.count.compareTo(first.count));
    return alerts;
  }
}
