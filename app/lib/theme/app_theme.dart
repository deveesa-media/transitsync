import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import '../core/motion/app_page_transition.dart';
import '../core/theme/app_colors.dart';

export '../core/theme/app_colors.dart'
    show AppColors, AppTextStyles, TransitColors;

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
    final surface = isDark ? AppColors.cardDark : AppColors.surface;
    final cardSurface = surface;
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
      error: isDark ? AppColors.error : AppColors.errorLight,
      onError: AppColors.onError,
      errorContainer: cardSurface,
      onErrorContainer: cardText,
      surface: surface,
      onSurface: isDark ? AppColors.onSurface : AppColors.textOnScaffoldLight,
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
      scrim: const Color(0x88000000),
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
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: <TargetPlatform, PageTransitionsBuilder>{
          TargetPlatform.android: AppPageTransitionsBuilder(),
          TargetPlatform.iOS: AppPageTransitionsBuilder(),
          TargetPlatform.linux: AppPageTransitionsBuilder(),
          TargetPlatform.macOS: AppPageTransitionsBuilder(),
          TargetPlatform.windows: AppPageTransitionsBuilder(),
          TargetPlatform.fuchsia: AppPageTransitionsBuilder(),
        },
      ),
      splashFactory: NoSplash.splashFactory,
      hintColor: cardSubtitle,
      disabledColor: cardSubtitle,
      scaffoldBackgroundColor: background,
      cardColor: cardSurface,
      primaryColor: primary,
      canvasColor: background,
      dividerColor: border,
      shadowColor: const Color(0x00000000),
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
      expansionTileTheme: const ExpansionTileThemeData(
        expansionAnimationStyle: AnimationStyle.noAnimation,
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
        textStyle: textTheme.bodySmall!.copyWith(color: cardText),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: cardSurface,
        surfaceTintColor: cardSurface,
        shadowColor: Colors.transparent,
        elevation: 0,
        shape: cardShape,
        titleTextStyle: textTheme.titleLarge!.copyWith(color: cardText),
        contentTextStyle: textTheme.bodyMedium!.copyWith(color: cardText),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: cardSurface,
        contentTextStyle: textTheme.bodyMedium!.copyWith(color: cardText),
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
          animationDuration: Duration.zero,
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
          textStyle: textTheme.labelLarge!.copyWith(color: primaryText),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          animationDuration: Duration.zero,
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
          textStyle: textTheme.labelLarge!.copyWith(color: primaryText),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          animationDuration: Duration.zero,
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
          textStyle: textTheme.labelLarge!.copyWith(color: cardText),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          animationDuration: Duration.zero,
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
          textStyle: textTheme.labelLarge!.copyWith(color: cardText),
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: background,
        foregroundColor: titleText,
        surfaceTintColor: background,
        systemOverlayStyle: SystemUiOverlayStyle(
          statusBarColor: background,
          statusBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
          statusBarBrightness: isDark ? Brightness.dark : Brightness.light,
          systemNavigationBarColor: background,
          systemNavigationBarDividerColor: Colors.transparent,
          systemNavigationBarIconBrightness: isDark
              ? Brightness.light
              : Brightness.dark,
        ),
        elevation: 0,
        scrolledUnderElevation: 0,
        titleTextStyle: AppTextStyles.appBarTitle(color: titleText),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: cardSurface,
        indicatorColor: AppColors.navSelected,
        indicatorShape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: border, width: 1),
        ),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          return IconThemeData(
            size: 22,
            color: states.contains(WidgetState.selected)
                ? AppColors.primary
                : AppColors.navUnselected,
          );
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return AppTextStyles.navLabel(
            color: selected ? AppColors.primary : AppColors.navUnselected,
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
        selectedLabelTextStyle: textTheme.bodyMedium!.copyWith(
          color: cardText,
          fontWeight: FontWeight.w700,
        ),
        unselectedLabelTextStyle: textTheme.bodyMedium!.copyWith(
          color: isDark ? Colors.white : bodyText,
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: ButtonStyle(
          animationDuration: Duration.zero,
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
        backgroundColor: cardSurface,
        selectedItemColor: AppColors.primary,
        unselectedItemColor: AppColors.navUnselected,
        selectedLabelStyle: textTheme.bodySmall!.copyWith(
          color: AppColors.primary,
          fontWeight: FontWeight.w700,
        ),
        unselectedLabelStyle: textTheme.bodySmall!.copyWith(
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
        labelStyle: textTheme.labelLarge!.copyWith(color: cardText),
        secondaryLabelStyle: textTheme.labelLarge!.copyWith(color: primaryText),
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
        labelStyle: textTheme.bodyMedium!.copyWith(color: cardText),
        hintStyle: textTheme.bodyMedium!.copyWith(
          color: isDark ? AppColors.hintDark : AppColors.hintLight,
        ),
        helperStyle: textTheme.bodySmall!.copyWith(color: cardSubtitle),
        counterStyle: textTheme.bodySmall!.copyWith(color: cardSubtitle),
        errorStyle: textTheme.bodySmall!.copyWith(color: primaryText),
        prefixIconColor: cardText,
        suffixIconColor: cardText,
        floatingLabelBehavior: FloatingLabelBehavior.auto,
        floatingLabelStyle: textTheme.bodyMedium!.copyWith(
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
    labelStyle: theme.textTheme.bodyMedium!.copyWith(color: textColor),
    floatingLabelStyle: theme.textTheme.bodyMedium!.copyWith(
      color: textColor,
      backgroundColor: theme.cardColor,
    ),
    hintStyle: theme.textTheme.bodyMedium!.copyWith(color: hintColor),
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
