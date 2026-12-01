import 'package:shared_preferences/shared_preferences.dart';

class TrainDelayScenario {
  const TrainDelayScenario({
    required this.delayMinutes,
    required this.scheduledDeparture,
    required this.leaveAt,
    required this.canReach,
  });

  final int delayMinutes;
  final DateTime scheduledDeparture;
  final DateTime leaveAt;
  final bool canReach;
}

TrainDelayScenario evaluateTrainDelayScenario({
  required DateTime scheduledDeparture,
  required DateTime now,
  required double walkingMinutes,
  required int delayMinutes,
}) {
  if (walkingMinutes.isFinite == false || walkingMinutes < 0) {
    return TrainDelayScenario(
      delayMinutes: delayMinutes,
      scheduledDeparture: scheduledDeparture,
      leaveAt: now,
      canReach: false,
    );
  }
  final adjustedScheduled = scheduledDeparture.add(
    Duration(minutes: delayMinutes),
  );
  final leaveAt = scheduledDeparture
      .subtract(Duration(minutes: walkingMinutes.ceil()))
      .subtract(Duration(minutes: delayMinutes));
  final latestReach = scheduledDeparture.add(Duration(minutes: delayMinutes));
  return TrainDelayScenario(
    delayMinutes: delayMinutes,
    scheduledDeparture: adjustedScheduled,
    leaveAt: leaveAt,
    canReach: !now.isAfter(latestReach),
  );
}

double estimateCarbonSavedKg({required double? distanceKm}) {
  if (distanceKm == null || !distanceKm.isFinite || distanceKm < 0) {
    return -1;
  }
  return (distanceKm * 0.041) - (distanceKm * 0.014);
}

class OsmCoverage {
  const OsmCoverage({required this.percentage, required this.thresholdN});

  final double percentage;
  final int thresholdN;
}

OsmCoverage? calculateOsmCoverage({
  required Map<String, int> osmStationsByGovernorate,
  required int totalGovernorates,
  int thresholdN = 5,
}) {
  if (totalGovernorates <= 0 ||
      thresholdN <= 0 ||
      osmStationsByGovernorate.isEmpty) {
    return null;
  }
  final low = osmStationsByGovernorate.values
      .where((count) => count < thresholdN)
      .length;
  final percentage = low * 100 / totalGovernorates;
  if (!percentage.isFinite || percentage < 0 || percentage > 100) {
    return null;
  }
  return OsmCoverage(percentage: percentage, thresholdN: thresholdN);
}

class HonestFeaturePreferences {
  const HonestFeaturePreferences(this._preferences);

  final SharedPreferences _preferences;

  static const delayKey = 'transitsync.delay_scenario_minutes';

  int get delayMinutes {
    final value = _preferences.getInt(delayKey);
    return const [5, 10, 15, 30].contains(value) ? value! : 15;
  }

  Future<void> setDelayMinutes(int value) =>
      _preferences.setInt(delayKey, value);
}
