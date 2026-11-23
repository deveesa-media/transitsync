import 'package:flutter/material.dart';

/// Brand palette: "Street Signs" (taxi yellow + charcoal + sign green).
abstract final class AppPalette {
  // Day
  static const yellow = Color(0xFFFFC400);
  static const ink = Color(0xFF1C1B1F);
  static const paper = Color(0xFFFAF7F0);
  static const signGreen = Color(0xFF0B6E4F);
  static const mutedDay = Color(0xFF55514A);

  // Night
  static const nightBackground = Color(0xFF141311);
  static const nightSurface = Color(0xFF1F1E1B);
  static const nightText = Color(0xFFF5F1E6);
  static const nightMuted = Color(0xFFC9C4B6);
  static const nightGreen = Color(0xFF4CC38A);
}

/// Colors that carry meaning in this product (crowd level, transport mode).
/// Crowd level is never shown by color alone: it always has an icon + a word.
@immutable
class TransitColors extends ThemeExtension<TransitColors> {
  const TransitColors({
    required this.crowdLow,
    required this.crowdMedium,
    required this.crowdHigh,
    required this.metro,
    required this.train,
    required this.bus,
    required this.microbus,
    required this.walk,
    required this.outline,
    required this.hardShadow,
  });

  final Color crowdLow;
  final Color crowdMedium;
  final Color crowdHigh;
  final Color metro;
  final Color train;
  final Color bus;
  final Color microbus;
  final Color walk;
  final Color outline;
  final Color hardShadow;

  static const light = TransitColors(
    crowdLow: Color(0xFF1B7F46),
    crowdMedium: Color(0xFFB45309),
    crowdHigh: Color(0xFFC62828),
    metro: Color(0xFF3B3A8F),
    train: Color(0xFF8C3B12),
    bus: Color(0xFF0B6E4F),
    microbus: Color(0xFF8A5A00),
    walk: Color(0xFF55514A),
    outline: AppPalette.ink,
    hardShadow: AppPalette.ink,
  );

  static const dark = TransitColors(
    crowdLow: Color(0xFF4CC38A),
    crowdMedium: Color(0xFFF5A524),
    crowdHigh: Color(0xFFFF6B6B),
    metro: Color(0xFF9C9AF5),
    train: Color(0xFFF29B6B),
    bus: Color(0xFF4CC38A),
    microbus: Color(0xFFE0A94A),
    walk: Color(0xFFC9C4B6),
    outline: AppPalette.nightText,
    hardShadow: Color(0xFF000000),
  );

  @override
  TransitColors copyWith({
    Color? crowdLow,
    Color? crowdMedium,
    Color? crowdHigh,
    Color? metro,
    Color? train,
    Color? bus,
    Color? microbus,
    Color? walk,
    Color? outline,
    Color? hardShadow,
  }) {
    return TransitColors(
      crowdLow: crowdLow ?? this.crowdLow,
      crowdMedium: crowdMedium ?? this.crowdMedium,
      crowdHigh: crowdHigh ?? this.crowdHigh,
      metro: metro ?? this.metro,
      train: train ?? this.train,
      bus: bus ?? this.bus,
      microbus: microbus ?? this.microbus,
      walk: walk ?? this.walk,
      outline: outline ?? this.outline,
      hardShadow: hardShadow ?? this.hardShadow,
    );
  }

  @override
  TransitColors lerp(ThemeExtension<TransitColors>? other, double t) {
    if (other is! TransitColors) return this;
    return TransitColors(
      crowdLow: Color.lerp(crowdLow, other.crowdLow, t)!,
      crowdMedium: Color.lerp(crowdMedium, other.crowdMedium, t)!,
      crowdHigh: Color.lerp(crowdHigh, other.crowdHigh, t)!,
      metro: Color.lerp(metro, other.metro, t)!,
      train: Color.lerp(train, other.train, t)!,
      bus: Color.lerp(bus, other.bus, t)!,
      microbus: Color.lerp(microbus, other.microbus, t)!,
      walk: Color.lerp(walk, other.walk, t)!,
      outline: Color.lerp(outline, other.outline, t)!,
      hardShadow: Color.lerp(hardShadow, other.hardShadow, t)!,
    );
  }
}
