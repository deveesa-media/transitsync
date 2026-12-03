enum LeaveState { tooEarly, prepare, leaveNow, probablyMissed, invalid }

class LeaveNowResult {
  const LeaveNowResult({
    required this.state,
    required this.shouldAlert,
    this.leaveBy,
    this.scheduledDeparture,
    this.travelMinutes,
  });

  final LeaveState state;
  final bool shouldAlert;
  final DateTime? leaveBy;
  final DateTime? scheduledDeparture;
  final double? travelMinutes;
}

LeaveNowResult shouldLeaveNow({
  required num? distanceMeters,
  required DateTime? scheduledDeparture,
  required DateTime now,
  required num? walkingSpeedMetersPerMin,
  num? predictedDelay,
}) {
  if (distanceMeters == null ||
      !distanceMeters.isFinite ||
      distanceMeters < 0 ||
      scheduledDeparture == null ||
      walkingSpeedMetersPerMin == null ||
      !walkingSpeedMetersPerMin.isFinite ||
      walkingSpeedMetersPerMin <= 0) {
    return const LeaveNowResult(state: LeaveState.invalid, shouldAlert: false);
  }

  final travel =
      (distanceMeters.toDouble() * 1.3 / walkingSpeedMetersPerMin.toDouble()) +
      5;
  final travelCeil = travel.ceil();
  final leaveBy = scheduledDeparture.subtract(Duration(minutes: travelCeil));

  final state = now.isBefore(leaveBy.subtract(const Duration(minutes: 10)))
      ? LeaveState.tooEarly
      : now.isBefore(leaveBy)
      ? LeaveState.prepare
      : now.isBefore(scheduledDeparture.subtract(Duration(minutes: travelCeil)))
      ? LeaveState.leaveNow
      : now.isAfter(scheduledDeparture) ||
            now.isAfter(
              scheduledDeparture.subtract(Duration(minutes: travelCeil)),
            )
      ? LeaveState.probablyMissed
      : LeaveState.leaveNow;

  return LeaveNowResult(
    state: state,
    shouldAlert: state == LeaveState.prepare || state == LeaveState.leaveNow,
    leaveBy: leaveBy,
    scheduledDeparture: scheduledDeparture,
    travelMinutes: travel,
  );
}
