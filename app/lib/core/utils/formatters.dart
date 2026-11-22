/// Minutes since midnight -> "08:35". Always Latin digits so times stay
/// readable and consistent in every language.
String formatClock(int minuteOfDay) {
  final m = ((minuteOfDay % 1440) + 1440) % 1440;
  final hours = (m ~/ 60).toString().padLeft(2, '0');
  final minutes = (m % 60).toString().padLeft(2, '0');
  return '$hours:$minutes';
}

/// "08:35" -> 515
int parseClock(String value) {
  final parts = value.split(':');
  if (parts.length < 2) {
    throw FormatException('Expected HH:mm', value);
  }
  return int.parse(parts[0]) * 60 + int.parse(parts[1]);
}
