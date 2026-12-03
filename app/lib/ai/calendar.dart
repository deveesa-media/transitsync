enum DayKey { sat, sun, mon, tue, wed, thu, fri }

enum HourSlot { earlyMorning, morning, midday, afternoon, evening, night }

DayKey dayKeyFromWeekday(int weekday) {
  switch (weekday) {
    case DateTime.monday:
      return DayKey.mon;
    case DateTime.tuesday:
      return DayKey.tue;
    case DateTime.wednesday:
      return DayKey.wed;
    case DateTime.thursday:
      return DayKey.thu;
    case DateTime.friday:
      return DayKey.fri;
    case DateTime.saturday:
      return DayKey.sat;
    case DateTime.sunday:
      return DayKey.sun;
  }
  throw ArgumentError.value(weekday, 'weekday');
}

HourSlot hourSlotAt(int hour) {
  if (hour < 0 || hour > 23) throw ArgumentError.value(hour, 'hour');
  if (hour < 6) return HourSlot.earlyMorning;
  if (hour < 10) return HourSlot.morning;
  if (hour < 14) return HourSlot.midday;
  if (hour < 18) return HourSlot.afternoon;
  if (hour < 22) return HourSlot.evening;
  return HourSlot.night;
}

String? holidayStatus({required DateTime date}) {
  return 'unknown';
}
