import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import '../core/theme/app_colors.dart' as splash_palette;

// ignore_for_file: prefer_const_constructors

abstract final class AppColors {
  static const splashBackground = splash_palette.splashBackground;
  static const splashText = splash_palette.splashText;
  static const appOrange = Color(0xFFE85D04);

  static const tealColor = Color(0xFF0E3A44);
  static String get tealHex =>
      '#${tealColor.toARGB32().toRadixString(16).substring(2).toUpperCase()}';
  static const card = Color(0xFFFFFFFF);
  static const scaffoldLight = Color(0xFFF5EBDD);
  static const bgLight = scaffoldLight;
  static const scaffoldDark = Color(0xFF0E2E38);
  static const cardDark = Color(0xFF17414F);
  static const bottomSheetDark = Color(0xFF1A4A5A);
  static const textOnScaffoldLight = Color(0xFF1A1A1A);
  static const textOnScaffoldDark = Color(0xFFFFFFFF);
  static const bodyOnScaffoldDark = Color(0xFFD9E6EA);
  static const mutedOnScaffoldDark = Color(0xFFA8C0C8);
  static const textOnCard = Color(0xFF1A1A1A);
  static const mutedOnCard = Color(0xFF5A5A5A);
  static const textOnCardDark = Color(0xFFFFFFFF);
  static const mutedOnCardDark = Color(0xFFA8C0C8);
  static const hintLight = mutedOnCard;
  static const hintDark = Color(0xFFA8C0C8);
  static const listRowDark = cardDark;
  static const subtitleOnCard = mutedOnCard;
  static const primary = appOrange;
  static const primaryAction = Color(0xFFB54708);
  static const primaryActionText = Color(0xFFFFFFFF);
  static const primaryButtonBorder = primaryAction;
  static const fieldBorder = Color(0xFFD9C9A8);
  static const buttonShadow = Color(0x33000000);
  static const accentLight = appOrange;
  static const accentDark = appOrange;
  static const teal = tealColor;
  static const border = Color(0xFFD9C9A8);
  static const borderDark = Color(0xFF2A5A6A);
  static const cardSelected = primaryAction;
  static const navBar = tealColor;
  static const navSelected = primaryAction;
  static const navUnselected = Color(0xB3FFFFFF);
  static const textOnDark = textOnScaffoldLight;
  static const textSecondary = mutedOnCard;
  static const textSecondaryOnDark = mutedOnCardDark;
  static const mapTilePlaceholder = Color(0xFFD8D2C0);

  static const beige = scaffoldLight;
  static const black = textOnCard;
  static const tealDark = tealColor;
  static const white = card;
  static const subtext = mutedOnCard;
  static const background = scaffoldLight;
  static const darkBackground = scaffoldDark;
  static const darkText = textOnScaffoldLight;
  static const text = textOnCard;
  static const success = mutedOnCard;
  static const danger = mutedOnCard;
  static const progressBackground = scaffoldLight;

  static Color accent(Brightness _) => primary;
}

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
    metro: AppColors.accentLight,
    train: AppColors.accentLight,
    bus: AppColors.accentLight,
    microbus: AppColors.accentLight,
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

abstract final class AppTheme {
  static final ThemeData lightTheme = _build(Brightness.light);
  static final ThemeData darkTheme = _build(Brightness.dark);

  static ThemeData get light => lightTheme;
  static ThemeData get dark => darkTheme;

  static ThemeData _build(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final background = isDark
        ? AppColors.scaffoldDark
        : AppColors.scaffoldLight;
    final titleText = isDark
        ? AppColors.textOnScaffoldDark
        : AppColors.textOnScaffoldLight;
    final bodyText = isDark
        ? AppColors.bodyOnScaffoldDark
        : AppColors.textOnScaffoldLight;
    final surface = isDark ? AppColors.cardDark : background;
    final cardSurface = isDark ? AppColors.cardDark : AppColors.card;
    final bottomSheetSurface = isDark
        ? AppColors.bottomSheetDark
        : AppColors.card;
    final cardText = isDark ? AppColors.textOnCardDark : AppColors.textOnCard;
    final cardSubtitle = isDark
        ? AppColors.mutedOnCardDark
        : AppColors.mutedOnCard;
    const primary = AppColors.primaryAction;
    final border = isDark ? AppColors.borderDark : AppColors.fieldBorder;
    const primaryText = AppColors.primaryActionText;
    final scheme = ColorScheme(
      brightness: brightness,
      primary: primary,
      onPrimary: primaryText,
      primaryContainer: primary,
      onPrimaryContainer: primaryText,
      primaryFixed: primary,
      primaryFixedDim: primary,
      onPrimaryFixed: primaryText,
      onPrimaryFixedVariant: primaryText,
      secondary: cardSurface,
      onSecondary: cardText,
      secondaryContainer: cardSurface,
      onSecondaryContainer: cardText,
      secondaryFixed: cardSurface,
      secondaryFixedDim: cardSurface,
      onSecondaryFixed: cardText,
      onSecondaryFixedVariant: cardText,
      tertiary: cardSurface,
      onTertiary: cardText,
      tertiaryContainer: cardSurface,
      onTertiaryContainer: cardText,
      tertiaryFixed: cardSurface,
      tertiaryFixedDim: cardSurface,
      onTertiaryFixed: cardText,
      onTertiaryFixedVariant: cardText,
      error: cardSubtitle,
      onError: cardSurface,
      errorContainer: cardSurface,
      onErrorContainer: cardText,
      surface: surface,
      onSurface: isDark ? Colors.white : AppColors.textOnScaffoldLight,
      surfaceDim: background,
      surfaceBright: cardSurface,
      surfaceContainerLowest: background,
      surfaceContainerLow: isDark ? cardSurface : AppColors.progressBackground,
      surfaceContainer: surface,
      surfaceContainerHigh: isDark ? bottomSheetSurface : surface,
      surfaceContainerHighest: isDark
          ? cardSurface
          : AppColors.progressBackground,
      onSurfaceVariant: isDark ? AppColors.mutedOnScaffoldDark : cardSubtitle,
      outline: border,
      outlineVariant: border,
      shadow: Colors.transparent,
      scrim: Colors.black54,
      inverseSurface: titleText,
      onInverseSurface: surface,
      inversePrimary: primary,
      surfaceTint: primary,
    );
    final baseTextTheme = ThemeData(
      brightness: brightness,
      colorScheme: scheme,
    ).textTheme.apply(bodyColor: bodyText, displayColor: titleText);

    final textTheme = TextTheme(
      displayLarge: GoogleFonts.cairo(textStyle: baseTextTheme.displayLarge),
      displayMedium: GoogleFonts.cairo(textStyle: baseTextTheme.displayMedium),
      displaySmall: GoogleFonts.cairo(textStyle: baseTextTheme.displaySmall),
      headlineLarge: GoogleFonts.cairo(textStyle: baseTextTheme.headlineLarge),
      headlineMedium: GoogleFonts.cairo(
        textStyle: baseTextTheme.headlineMedium,
      ),
      headlineSmall: GoogleFonts.cairo(textStyle: baseTextTheme.headlineSmall),
      titleLarge: AppTextStyles.appBarTitle(color: titleText),
      titleMedium: AppTextStyles.cardTitle(
        color: isDark ? titleText : bodyText,
      ),
      titleSmall: AppTextStyles.sectionHeader(
        color: isDark ? titleText : cardSubtitle,
      ),
      bodyLarge: AppTextStyles.listRowSubtitle(color: bodyText),
      bodyMedium: AppTextStyles.cardBody(color: bodyText),
      bodySmall: AppTextStyles.caption(color: cardSubtitle),
      labelLarge: AppTextStyles.button(color: bodyText),
      labelMedium: AppTextStyles.listRowSubtitle(color: bodyText),
      labelSmall: AppTextStyles.caption(color: cardSubtitle),
    );
    final buttonShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16),
      side: const BorderSide(color: AppColors.primaryButtonBorder, width: 1.5),
    );
    final secondaryButtonShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16),
      side: BorderSide(color: border, width: isDark ? 1 : 1.5),
    );
    final cardShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16),
      side: BorderSide(color: border, width: isDark ? 1 : 1.5),
    );
    const buttonPadding = EdgeInsets.symmetric(horizontal: 16, vertical: 10);
    const buttonSize = Size(64, 52);

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      hintColor: cardSubtitle,
      disabledColor: cardSubtitle,
      scaffoldBackgroundColor: background,
      cardColor: cardSurface,
      primaryColor: primary,
      canvasColor: background,
      dividerColor: border,
      shadowColor: Colors.transparent,
      iconTheme: IconThemeData(color: isDark ? Colors.white : bodyText),
      textTheme: textTheme,
      cardTheme: CardThemeData(
        color: cardSurface,
        surfaceTintColor: cardSurface,
        shadowColor: AppColors.buttonShadow,
        elevation: 1,
        margin: const EdgeInsets.only(bottom: 12),
        shape: cardShape,
        clipBehavior: Clip.antiAlias,
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: bottomSheetSurface,
        modalBackgroundColor: bottomSheetSurface,
        surfaceTintColor: bottomSheetSurface,
        shadowColor: Colors.transparent,
        elevation: 0,
        modalElevation: 0,
        shape: cardShape,
        clipBehavior: Clip.antiAlias,
      ),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: cardSurface,
          borderRadius: BorderRadius.circular(16),
          border: Border.fromBorderSide(BorderSide(color: border, width: 1)),
        ),
        textStyle: textTheme.bodySmall?.copyWith(color: cardText),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: cardSurface,
        surfaceTintColor: cardSurface,
        shadowColor: Colors.transparent,
        elevation: 0,
        shape: cardShape,
        titleTextStyle: textTheme.titleLarge?.copyWith(color: cardText),
        contentTextStyle: textTheme.bodyMedium?.copyWith(color: cardText),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: cardSurface,
        contentTextStyle: textTheme.bodyMedium?.copyWith(color: cardText),
        actionTextColor: cardText,
        behavior: SnackBarBehavior.floating,
        elevation: 4,
        shape: cardShape,
      ),
      extensions: <ThemeExtension<dynamic>>[
        isDark ? TransitColors.dark : TransitColors.light,
      ],
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primary,
          foregroundColor: primaryText,
          disabledBackgroundColor: primary,
          disabledForegroundColor: primaryText,
          side: const BorderSide(
            color: AppColors.primaryButtonBorder,
            width: 1.5,
          ),
          shadowColor: AppColors.buttonShadow,
          elevation: 2,
          minimumSize: buttonSize,
          padding: buttonPadding,
          shape: buttonShape,
          textStyle: textTheme.labelLarge?.copyWith(color: primaryText),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: primary,
          foregroundColor: primaryText,
          disabledBackgroundColor: primary,
          disabledForegroundColor: primaryText,
          side: const BorderSide(
            color: AppColors.primaryButtonBorder,
            width: 1.5,
          ),
          shadowColor: AppColors.buttonShadow,
          elevation: 2,
          minimumSize: buttonSize,
          padding: buttonPadding,
          shape: buttonShape,
          textStyle: textTheme.labelLarge?.copyWith(color: primaryText),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          backgroundColor: cardSurface,
          foregroundColor: cardText,
          disabledBackgroundColor: cardSurface,
          disabledForegroundColor: cardSubtitle,
          shadowColor: Colors.transparent,
          elevation: 0,
          minimumSize: buttonSize,
          padding: buttonPadding,
          shape: secondaryButtonShape,
          side: BorderSide(color: border, width: isDark ? 1 : 1.5),
          textStyle: textTheme.labelLarge?.copyWith(color: cardText),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          backgroundColor: cardSurface,
          foregroundColor: cardText,
          disabledBackgroundColor: cardSurface,
          disabledForegroundColor: cardSubtitle,
          side: BorderSide(
            color: isDark ? AppColors.borderDark : AppColors.fieldBorder,
            width: 1,
          ),
          shadowColor: Colors.transparent,
          elevation: 0,
          minimumSize: buttonSize,
          padding: buttonPadding,
          shape: secondaryButtonShape,
          textStyle: textTheme.labelLarge?.copyWith(color: cardText),
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.tealColor,
        foregroundColor: Colors.white,
        surfaceTintColor: AppColors.tealColor,
        systemOverlayStyle: const SystemUiOverlayStyle(
          statusBarColor: AppColors.tealColor,
          statusBarIconBrightness: Brightness.light,
          statusBarBrightness: Brightness.dark,
          systemNavigationBarColor: AppColors.tealColor,
          systemNavigationBarDividerColor: Colors.transparent,
          systemNavigationBarIconBrightness: Brightness.light,
        ),
        elevation: 0,
        scrolledUnderElevation: 0,
        titleTextStyle: AppTextStyles.appBarTitle(color: Colors.white),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: AppColors.navBar,
        indicatorColor: AppColors.navSelected,
        indicatorShape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: border, width: 1),
        ),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          return IconThemeData(
            size: 22,
            color: states.contains(WidgetState.selected)
                ? Colors.white
                : AppColors.navUnselected,
          );
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return AppTextStyles.navLabel(
            color: selected ? Colors.white : AppColors.navUnselected,
          );
        }),
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: cardSurface,
        indicatorColor: primary,
        indicatorShape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: border, width: 1),
        ),
        selectedIconTheme: IconThemeData(color: cardText),
        unselectedIconTheme: IconThemeData(
          color: isDark ? Colors.white : bodyText,
        ),
        selectedLabelTextStyle: textTheme.bodyMedium?.copyWith(
          color: cardText,
          fontWeight: FontWeight.w700,
        ),
        unselectedLabelTextStyle: textTheme.bodyMedium?.copyWith(
          color: isDark ? Colors.white : bodyText,
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: ButtonStyle(
          backgroundColor: WidgetStatePropertyAll(cardSurface),
          foregroundColor: WidgetStatePropertyAll(cardText),
          side: WidgetStatePropertyAll(BorderSide(color: border, width: 1)),
          shadowColor: const WidgetStatePropertyAll(Colors.transparent),
          elevation: const WidgetStatePropertyAll(0),
          shape: WidgetStatePropertyAll(secondaryButtonShape),
          padding: const WidgetStatePropertyAll(EdgeInsets.all(12)),
        ),
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: AppColors.navBar,
        selectedItemColor: Colors.white,
        unselectedItemColor: AppColors.navUnselected,
        selectedLabelStyle: textTheme.bodySmall?.copyWith(
          color: Colors.white,
          fontWeight: FontWeight.w700,
        ),
        unselectedLabelStyle: textTheme.bodySmall?.copyWith(
          color: AppColors.navUnselected,
        ),
        type: BottomNavigationBarType.fixed,
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: primary,
        foregroundColor: primaryText,
        elevation: 0,
        focusElevation: 0,
        hoverElevation: 0,
        highlightElevation: 0,
        shape: buttonShape,
      ),
      chipTheme: ChipThemeData(
        backgroundColor: cardSurface,
        selectedColor: primary,
        disabledColor: background,
        labelStyle: textTheme.labelLarge?.copyWith(color: cardText),
        secondaryLabelStyle: textTheme.labelLarge?.copyWith(color: primaryText),
        side: BorderSide(color: border, width: 1),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(color: border, width: 1),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: cardSurface,
        contentPadding: const EdgeInsets.all(16),
        labelStyle: textTheme.bodyMedium?.copyWith(color: cardText),
        hintStyle: textTheme.bodyMedium?.copyWith(
          color: isDark ? AppColors.hintDark : AppColors.hintLight,
        ),
        helperStyle: textTheme.bodySmall?.copyWith(color: cardSubtitle),
        counterStyle: textTheme.bodySmall?.copyWith(color: cardSubtitle),
        errorStyle: textTheme.bodySmall?.copyWith(color: primaryText),
        prefixIconColor: cardText,
        suffixIconColor: cardText,
        floatingLabelBehavior: FloatingLabelBehavior.auto,
        floatingLabelStyle: textTheme.bodyMedium?.copyWith(
          color: cardText,
          backgroundColor: cardSurface,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: border, width: isDark ? 1 : 1.5),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: border, width: isDark ? 1 : 1.5),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: primary, width: isDark ? 1 : 1.5),
        ),
        disabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: border, width: isDark ? 1 : 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: primary, width: isDark ? 1 : 1.5),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: primary, width: isDark ? 1 : 1.5),
        ),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: primary,
        linearTrackColor: background,
        circularTrackColor: background,
      ),
      dividerTheme: DividerThemeData(color: border, thickness: 1, space: 1),
      listTileTheme: ListTileThemeData(
        selectedTileColor: primary,
        textColor: bodyText,
        iconColor: isDark ? Colors.white : bodyText,
      ),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: primary,
        selectionColor: primary.withValues(alpha: 0.25),
        selectionHandleColor: primaryText,
      ),
    );
  }
}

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
      color: color,
    );
  }
}

InputDecoration appInputDecoration(BuildContext context, String label) {
  final theme = Theme.of(context);
  final isDark = theme.brightness == Brightness.dark;
  final borderColor = isDark ? AppColors.borderDark : AppColors.fieldBorder;
  final textColor = isDark ? AppColors.textOnCardDark : AppColors.textOnCard;
  final hintColor = isDark ? AppColors.hintDark : AppColors.hintLight;
  final borderWidth = isDark ? 1.0 : 1.5;
  OutlineInputBorder border(Color color, double width) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(16),
    borderSide: BorderSide(color: color, width: width),
  );
  return InputDecoration(
    labelText: label,
    filled: true,
    fillColor: theme.cardColor,
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
    border: border(borderColor, borderWidth),
    enabledBorder: border(borderColor, borderWidth),
    focusedBorder: border(AppColors.primary, borderWidth),
    errorBorder: border(AppColors.primary, borderWidth),
    focusedErrorBorder: border(AppColors.primary, borderWidth),
    floatingLabelBehavior: FloatingLabelBehavior.auto,
    labelStyle: theme.textTheme.bodyMedium?.copyWith(color: textColor),
    floatingLabelStyle: theme.textTheme.bodyMedium?.copyWith(
      color: textColor,
      backgroundColor: theme.cardColor,
    ),
    hintStyle: theme.textTheme.bodyMedium?.copyWith(color: hintColor),
  );
}

TextStyle appTextFieldStyle(BuildContext context) {
  final theme = Theme.of(context);
  final color = theme.brightness == Brightness.dark
      ? AppColors.textOnCardDark
      : AppColors.textOnCard;
  return theme.textTheme.bodyLarge!.copyWith(color: color);
}

Widget appSurfaceContent(BuildContext context, Widget child) {
  final theme = Theme.of(context);
  return DefaultTextStyle(
    style: theme.textTheme.bodyMedium!.copyWith(
      color: theme.colorScheme.onSurface,
    ),
    child: Theme(
      data: theme.copyWith(
        colorScheme: theme.colorScheme.copyWith(
          onSurface: theme.colorScheme.onSurface,
          onSurfaceVariant: theme.colorScheme.onSurfaceVariant,
        ),
        textTheme: theme.textTheme.apply(
          bodyColor: theme.colorScheme.onSurface,
          displayColor: theme.colorScheme.onSurface,
        ),
        iconTheme: IconTheme.of(context)
            .copyWith(color: theme.colorScheme.onSurface),
      ),
      child: child,
    ),
  );
}
