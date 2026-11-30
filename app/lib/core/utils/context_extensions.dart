import 'package:flutter/material.dart';

import '../../l10n/generated/app_localizations.dart';
import '../theme/app_colors.dart';

export '../../l10n/generated/app_localizations.dart' show AppLocalizations;

extension BuildContextX on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
  String get langCode => Localizations.localeOf(this).languageCode;
  String localizeDigits(String value) {
    if (langCode != 'ar') return value;
    const arabicDigits = '٠١٢٣٤٥٦٧٨٩';
    return value
        .replaceAllMapped(
          RegExp(r'[0-9]'),
          (match) => arabicDigits[int.parse(match[0]!)],
        )
        .replaceAll('.', '٫');
  }

  double scaleIcon(double baseSize) {
    final factor = MediaQuery.textScalerOf(this)
        .scale(1)
        .clamp(0.8, 1.3)
        .toDouble();
    return baseSize * factor;
  }

  TransitColors get transit => Theme.of(this).extension<TransitColors>()!;
  TextTheme get text {
    final theme = Theme.of(this).textTheme;
    TextStyle? withoutColor(TextStyle? style) {
      if (style == null) return null;
      return TextStyle(
        inherit: style.inherit,
        backgroundColor: style.backgroundColor,
        fontSize: style.fontSize,
        fontWeight: style.fontWeight,
        fontStyle: style.fontStyle,
        letterSpacing: style.letterSpacing,
        wordSpacing: style.wordSpacing,
        textBaseline: style.textBaseline,
        height: style.height,
        leadingDistribution: style.leadingDistribution,
        locale: style.locale,
        background: style.background,
        shadows: style.shadows,
        fontFeatures: style.fontFeatures,
        fontVariations: style.fontVariations,
        decoration: style.decoration,
        decorationColor: style.decorationColor,
        decorationStyle: style.decorationStyle,
        decorationThickness: style.decorationThickness,
        debugLabel: style.debugLabel,
        fontFamily: style.fontFamily,
        fontFamilyFallback: style.fontFamilyFallback,
        overflow: style.overflow,
      );
    }

    return TextTheme(
      displayLarge: withoutColor(theme.displayLarge),
      displayMedium: withoutColor(theme.displayMedium),
      displaySmall: withoutColor(theme.displaySmall),
      headlineLarge: withoutColor(theme.headlineLarge),
      headlineMedium: withoutColor(theme.headlineMedium),
      headlineSmall: withoutColor(theme.headlineSmall),
      titleLarge: withoutColor(theme.titleLarge),
      titleMedium: withoutColor(theme.titleMedium),
      titleSmall: withoutColor(theme.titleSmall),
      bodyLarge: withoutColor(theme.bodyLarge),
      bodyMedium: withoutColor(theme.bodyMedium),
      bodySmall: withoutColor(theme.bodySmall),
      labelLarge: withoutColor(theme.labelLarge),
      labelMedium: withoutColor(theme.labelMedium),
      labelSmall: withoutColor(theme.labelSmall),
    );
  }

  ColorScheme get colors => Theme.of(this).colorScheme;
}
