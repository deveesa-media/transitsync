import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'journey_planner.dart';

class OnDeviceTransitAiService {
  OnDeviceTransitAiService(this._preferences);

  static const _preferenceCountsKey = 'on_device_ai.preference_counts.v1';
  static const _routeHistoryKey = 'on_device_ai.route_history.v1';
  static const _maximumHistoryEntries = 100;

  final SharedPreferences _preferences;

  JourneyParetoCategory? get preferredCategory {
    final counts = _readPreferenceCounts();
    if (counts.isEmpty) return null;
    final maximum = counts.values.reduce((first, second) {
      return first > second ? first : second;
    });
    final leaders = counts.entries
        .where((entry) => entry.value == maximum)
        .map((entry) => entry.key)
        .toList();
    return leaders.length == 1 ? leaders.single : null;
  }

  Future<void> recordRouteChoice(JourneyParetoCategory category) async {
    final counts = _readPreferenceCounts();
    counts[category] = (counts[category] ?? 0) + 1;
    final saved = await _preferences.setString(
      _preferenceCountsKey,
      jsonEncode({
        for (final entry in counts.entries) entry.key.name: entry.value,
      }),
    );
    if (!saved) throw StateError('Could not save the route preference.');
  }

  Future<void> recordStartedJourney({
    required String fromId,
    required String toId,
    required String? regionId,
    required int plannedMinutes,
    required JourneyParetoCategory category,
    DateTime? startedAt,
  }) async {
    _validateJourney(fromId, toId, plannedMinutes);
    await recordRouteChoice(category);

    final history = _readRouteHistory();
    history.add(
      _RouteDurationObservation(
        routeKey: _routeKey(fromId, toId, regionId),
        plannedMinutes: plannedMinutes,
        recordedAt: (startedAt ?? DateTime.now()).toIso8601String(),
      ),
    );
    if (history.length > _maximumHistoryEntries) {
      history.removeRange(0, history.length - _maximumHistoryEntries);
    }
    final saved = await _preferences.setString(
      _routeHistoryKey,
      jsonEncode(history.map((entry) => entry.toJson()).toList()),
    );
    if (!saved) throw StateError('Could not save the local route history.');
  }

  int? predictDurationMinutes({
    required String fromId,
    required String toId,
    required String? regionId,
    required int minuteOfDay,
  }) {
    _validateJourney(fromId, toId, 1);
    if (minuteOfDay < 0 || minuteOfDay >= 1440) {
      throw RangeError.range(minuteOfDay, 0, 1439, 'minuteOfDay');
    }
    final key = _routeKey(fromId, toId, regionId);
    final durations = _readRouteHistory()
        .where((entry) => entry.routeKey == key)
        .map((entry) => entry.plannedMinutes)
        .toList();
    if (durations.isEmpty) return null;

    final average =
        durations.reduce((first, second) => first + second) / durations.length;
    final hour = minuteOfDay ~/ 60;
    final timeOfDayFactor = hour >= 6 && hour < 10
        ? 1.15
        : hour >= 22 || hour < 6
        ? 0.9
        : 1.0;
    return (average * timeOfDayFactor).round();
  }

  Map<JourneyParetoCategory, int> _readPreferenceCounts() {
    final raw = _preferences.getString(_preferenceCountsKey);
    if (raw == null) return {};
    final decoded = jsonDecode(raw);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException(
        'Route preference history must be an object.',
      );
    }
    final counts = <JourneyParetoCategory, int>{};
    for (final entry in decoded.entries) {
      final category = JourneyParetoCategory.values
          .where((value) => value.name == entry.key)
          .firstOrNull;
      if (category == null || entry.value is! int || (entry.value as int) < 1) {
        throw FormatException(
          'Invalid route preference history entry "${entry.key}".',
        );
      }
      counts[category] = entry.value as int;
    }
    return counts;
  }

  List<_RouteDurationObservation> _readRouteHistory() {
    final raw = _preferences.getString(_routeHistoryKey);
    if (raw == null) return [];
    final decoded = jsonDecode(raw);
    if (decoded is! List) {
      throw const FormatException('Route duration history must be a list.');
    }
    return decoded.map((item) {
      if (item is! Map<String, dynamic>) {
        throw const FormatException(
          'A route duration history entry must be an object.',
        );
      }
      return _RouteDurationObservation.fromJson(item);
    }).toList();
  }

  static String _routeKey(String fromId, String toId, String? regionId) =>
      jsonEncode([regionId ?? '', fromId, toId]);

  static void _validateJourney(String fromId, String toId, int minutes) {
    if (fromId.trim().isEmpty || toId.trim().isEmpty || fromId == toId) {
      throw ArgumentError('A valid origin and destination are required.');
    }
    if (minutes < 1) {
      throw RangeError.value(minutes, 'plannedMinutes', 'Must be positive.');
    }
  }
}

class _RouteDurationObservation {
  const _RouteDurationObservation({
    required this.routeKey,
    required this.plannedMinutes,
    required this.recordedAt,
  });

  factory _RouteDurationObservation.fromJson(Map<String, dynamic> json) {
    final routeKey = json['routeKey'];
    final plannedMinutes = json['plannedMinutes'];
    final recordedAt = json['recordedAt'];
    if (routeKey is! String ||
        routeKey.isEmpty ||
        plannedMinutes is! int ||
        plannedMinutes < 1 ||
        recordedAt is! String ||
        DateTime.tryParse(recordedAt) == null) {
      throw const FormatException('Invalid route duration history entry.');
    }
    return _RouteDurationObservation(
      routeKey: routeKey,
      plannedMinutes: plannedMinutes,
      recordedAt: recordedAt,
    );
  }

  final String routeKey;
  final int plannedMinutes;
  final String recordedAt;

  Map<String, Object> toJson() => {
    'routeKey': routeKey,
    'plannedMinutes': plannedMinutes,
    'recordedAt': recordedAt,
  };
}
