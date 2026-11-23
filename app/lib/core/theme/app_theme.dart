import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';
import 'app_spacing.dart';

abstract final class AppTheme {
  static final ThemeData light = _build(Brightness.light);
  static final ThemeData dark = _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final text = isDark ? AppPalette.nightText : AppPalette.ink;
    final muted = isDark ? AppPalette.nightMuted : AppPalette.mutedDay;
    final background = isDark ? AppPalette.nightBackground : AppPalette.paper;
    final surface = isDark ? AppPalette.nightSurface : Colors.white;
    final accent = isDark ? AppPalette.nightGreen : AppPalette.signGreen;
    final outline = isDark ? AppPalette.nightText : AppPalette.ink;

    final scheme = ColorScheme(
      brightness: brightness,
      primary: AppPalette.yellow,
      onPrimary: AppPalette.ink,
      secondary: accent,
      onSecondary: isDark ? AppPalette.ink : Colors.white,
      error: isDark ? const Color(0xFFFF6B6B) : const Color(0xFFC62828),
      onError: isDark ? AppPalette.ink : Colors.white,
      surface: surface,
      onSurface: text,
      onSurfaceVariant: muted,
      outline: outline,
      outlineVariant:
          isDark ? const Color(0xFF3A382F) : const Color(0xFFD9D3C3),
      surfaceContainerHighest:
          isDark ? const Color(0xFF2A2925) : const Color(0xFFEFE9DA),
    );

    // Cairo covers Arabic and Latin scripts in one family.
    final base = ThemeData(brightness: brightness)
        .textTheme
        .apply(bodyColor: text, displayColor: text);

    TextStyle? cairo(
      TextStyle? style, {
      double? size,
      FontWeight? weight,
      double? height,
    }) {
      if (style == null) return null;
      return GoogleFonts.cairo(
        textStyle: style.copyWith(
          fontSize: size,
          fontWeight: weight,
          height: height,
        ),
      );
    }

    final textTheme = TextTheme(
      displayLarge: cairo(base.displayLarge),
      displayMedium: cairo(base.displayMedium),
      displaySmall: cairo(base.displaySmall),
      headlineLarge: cairo(base.headlineLarge, weight: FontWeight.w700),
      headlineMedium:
          cairo(base.headlineMedium, weight: FontWeight.w700, height: 1.25),
      headlineSmall:
          cairo(base.headlineSmall, weight: FontWeight.w700, height: 1.3),
      titleLarge: cairo(base.titleLarge, weight: FontWeight.w700),
      titleMedium: cairo(base.titleMedium, size: 18, weight: FontWeight.w700),
      titleSmall: cairo(base.titleSmall),
      bodyLarge: cairo(base.bodyLarge, size: 18, height: 1.5),
      bodyMedium: cairo(base.bodyMedium, size: 16, height: 1.5),
      bodySmall: cairo(base.bodySmall),
      labelLarge: cairo(base.labelLarge, size: 18, weight: FontWeight.w700),
      labelMedium: cairo(base.labelMedium),
      labelSmall: cairo(base.labelSmall),
    );

    final buttonShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppSizes.radius),
      side: BorderSide(color: outline, width: AppSizes.border),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: background,
      textTheme: textTheme,
      extensions: <ThemeExtension<dynamic>>[
        isDark ? TransitColors.dark : TransitColors.light,
      ],
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(64, AppSizes.tapTarget),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          shape: buttonShape,
          textStyle: textTheme.labelLarge,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(64, AppSizes.tapTarget),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          foregroundColor: text,
          shape: buttonShape,
          side: BorderSide(color: outline, width: AppSizes.border),
          textStyle: textTheme.labelLarge,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: const Size(64, AppSizes.tapTarget),
          textStyle: textTheme.labelLarge,
        ),
      ),
      dividerTheme: DividerThemeData(
        color: scheme.outlineVariant,
        thickness: 1.5,
        space: 1.5,
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: surface,
        indicatorColor: AppPalette.yellow,
        selectedIconTheme: const IconThemeData(color: AppPalette.ink),
        unselectedIconTheme: IconThemeData(color: muted),
        selectedLabelTextStyle:
            textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700),
        unselectedLabelTextStyle:
            textTheme.bodyMedium?.copyWith(color: muted),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: surface,
        indicatorColor: AppPalette.yellow,
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(color: selected ? AppPalette.ink : muted);
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return textTheme.bodyMedium?.copyWith(
            fontWeight: selected ? FontWeight.w700 : FontWeight.w400,
          );
        }),
      ),
    );
  }
}

/// Big, tabular numbers: the "departure board" look of the product.
abstract final class AppNumbers {
  static TextStyle display(
    BuildContext context, {
    double size = 48,
    Color? color,
  }) {
    return GoogleFonts.spaceGrotesk(
      fontSize: size,
      fontWeight: FontWeight.w700,
      height: 1.0,
      color: color ?? Theme.of(context).colorScheme.onSurface,
    );
  }
}

InputDecoration appInputDecoration(BuildContext context, String label) {
  final scheme = Theme.of(context).colorScheme;
  OutlineInputBorder border(Color color, double width) => OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppSizes.radius),
        borderSide: BorderSide(color: color, width: width),
      );
  return InputDecoration(
    labelText: label,
    filled: true,
    fillColor: scheme.surface,
    contentPadding: const EdgeInsets.all(16),
    border: border(scheme.outline, 2),
    enabledBorder: border(scheme.outline, 2),
    focusedBorder: border(scheme.secondary, 3),
    errorBorder: border(scheme.error, 2),
    focusedErrorBorder: border(scheme.error, 3),
  );
}
