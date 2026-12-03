import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

abstract final class AppColors {
  static const background = Color(0xFFF5F7FA);
  static const darkBackground = Color(0xFF0B1626);
  static const surface = Color(0xFFFFFFFF);
  static const surfaceVariant = Color(0xFFE8EDF3);
  static const surfaceDark = Color(0xFF1A2A44);
  static const surfaceVariantDark = Color(0xFF22354F);
  static const primary = Color(0xFFFFB300);
  static const primaryAction = primary;
  static const onPrimary = Color(0xFF0B1626);
  static const primaryActionText = onPrimary;
  static const onBackground = Color(0xFFFFFFFF);
  static const onSurface = Color(0xFFFFFFFF);
  static const onSurfaceVariant = Color(0xFFCBD5E1);
  static const outline = Color(0xFF334155);
  static const outlineLight = Color(0xFFCBD5E1);
  static const error = Color(0xFFFF6B6B);
  static const errorLight = Color(0xFFDC2626);
  static const onError = Color(0xFFFFFFFF);
  static const success = Color(0xFF2ED3A3);
  static const successLight = Color(0xFF00B386);
  static const transparent = Color(0x00000000);

  static const appOrange = primary;
  static const tealColor = darkBackground;
  static const cardLight = surface;
  static const card = cardLight;
  static const scaffoldLight = background;
  static const bgLight = scaffoldLight;
  static const scaffoldDark = darkBackground;
  static const cardDark = surfaceDark;
  static const bottomSheetDark = surfaceVariantDark;
  static const textOnScaffoldLight = Color(0xFF0B1626);
  static const textOnScaffoldDark = Color(0xFFFFFFFF);
  static const bodyOnScaffoldDark = onSurface;
  static const mutedOnScaffoldDark = onSurfaceVariant;
  static const textOnCard = textOnScaffoldLight;
  static const mutedOnCard = Color(0xFF475569);
  static const textOnCardDark = Color(0xFFFFFFFF);
  static const mutedOnCardDark = onSurfaceVariant;
  static const hintLight = mutedOnCard;
  static const hintDark = onSurfaceVariant;
  static const listRowDark = cardDark;
  static const subtitleOnCard = mutedOnCard;
  static const primaryButtonBorder = primary;
  static const fieldBorder = outlineLight;
  static const buttonShadow = Color(0x00000000);
  static const accentLight = appOrange;
  static const accentDark = appOrange;
  static const teal = tealColor;
  static const border = outlineLight;
  static const borderDark = outline;
  static const cardSelected = surfaceVariantDark;
  static const navBar = surfaceDark;
  static const navSelected = primary;
  static const navUnselected = onSurfaceVariant;
  static const textOnDark = onPrimary;
  static const textSecondary = mutedOnCard;
  static const textSecondaryOnDark = mutedOnCardDark;
  static const mapTilePlaceholder = surfaceVariant;
  static const beige = scaffoldLight;
  static const black = textOnCard;
  static const tealDark = tealColor;
  static const white = surface;
  static const subtext = mutedOnCard;
  static const darkText = textOnScaffoldLight;
  static const text = textOnCard;
  static const progressBackground = scaffoldLight;
  static const successLegacy = successLight;
  static const dangerLegacy = errorLight;
  static const danger = errorLight;

  static String get tealHex =>
      '#${tealColor.toARGB32().toRadixString(16).substring(2).toUpperCase()}';

  static Color accent(Brightness _) => primary;
}

// Splash-only exception requested by the owner. Do not use elsewhere.
const splashBackground = Color(0xFF0B1626);
const splashAccent = Color(0xFFFFB300);
const splashText = Colors.white;

abstract final class AppTextStyles {
  static TextStyle appBarTitle({Color? color}) => GoogleFonts.cairo(
    fontSize: 20,
    fontWeight: FontWeight.w700,
    color: color,
  );

  static TextStyle sectionHeader({Color? color}) => GoogleFonts.cairo(
    fontSize: 13,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.3,
    color: color,
  );

  static TextStyle listRowTitle({Color? color}) => GoogleFonts.cairo(
    fontSize: 15,
    fontWeight: FontWeight.w600,
    color: color,
  );

  static TextStyle listRowSubtitle({Color? color}) => GoogleFonts.cairo(
    fontSize: 14,
    fontWeight: FontWeight.w400,
    color: color,
  );

  static TextStyle cardTitle({Color? color}) => GoogleFonts.cairo(
    fontSize: 15,
    fontWeight: FontWeight.w700,
    color: color,
  );

  static TextStyle cardBody({Color? color}) => GoogleFonts.cairo(
    fontSize: 13,
    fontWeight: FontWeight.w400,
    height: 1.5,
    color: color,
  );

  static TextStyle caption({Color? color}) => GoogleFonts.cairo(
    fontSize: 12,
    fontWeight: FontWeight.w400,
    height: 1.6,
    color: color,
  );

  static TextStyle button({Color? color}) => GoogleFonts.cairo(
    fontSize: 16,
    fontWeight: FontWeight.w700,
    height: 1.0,
    color: color,
  );

  static TextStyle navLabel({Color? color}) => GoogleFonts.cairo(
    fontSize: 11,
    fontWeight: FontWeight.w600,
    color: color,
  );
}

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
    crowdLow: AppColors.mutedOnCard,
    crowdMedium: AppColors.mutedOnCard,
    crowdHigh: AppColors.mutedOnCard,
    metro: AppColors.primary,
    train: AppColors.primary,
    bus: AppColors.primary,
    microbus: AppColors.primary,
    walk: AppColors.mutedOnCard,
    outline: AppColors.border,
    hardShadow: AppColors.border,
  );

  static const dark = TransitColors(
    crowdLow: AppColors.mutedOnCardDark,
    crowdMedium: AppColors.mutedOnCardDark,
    crowdHigh: AppColors.mutedOnCardDark,
    metro: AppColors.primary,
    train: AppColors.primary,
    bus: AppColors.primary,
    microbus: AppColors.primary,
    walk: AppColors.mutedOnCardDark,
    outline: AppColors.borderDark,
    hardShadow: AppColors.borderDark,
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
