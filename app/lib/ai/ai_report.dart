import 'calendar.dart';

class AiReport {
  const AiReport({
    required this.trainId,
    required this.createdAt,
    required this.reportedDelay,
    this.crowding,
  });

  final String trainId;
  final DateTime createdAt;
  final int reportedDelay;
  final String? crowding;

  DayKey get dayKey => dayKeyFromWeekday(createdAt.weekday);
  HourSlot get hourSlot => hourSlotAt(createdAt.hour);

  Map<String, Object?> toJson() => {
    'trainId': trainId,
    'dayKey': dayKey.name,
    'hourSlot': hourSlot.name,
    'reportedDelay': reportedDelay,
    'crowding': crowding,
    'createdAt': createdAt.toUtc().toIso8601String(),
  };
}
