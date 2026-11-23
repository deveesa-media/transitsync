import 'package:flutter/foundation.dart';

import 'localized_text.dart';

/// One of Egypt's 27 governorates.
@immutable
class Governorate {
  const Governorate({
    required this.id,
    required this.name,
    required this.latitude,
    required this.longitude,
    this.hasOpenData = false,
  });

  final String id;
  final LocalizedText name;

  /// Approximate location of the governorate capital. Used only by the
  /// simulation to estimate travel time between governorates.
  final double latitude;
  final double longitude;

  /// `true` where open GTFS data exists (Cairo, Giza, Alexandria), so a real
  /// import is possible. It does not mean the app already uses it.
  final bool hasOpenData;
}
