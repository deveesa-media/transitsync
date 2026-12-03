import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../l10n/generated/app_localizations.dart';
import '../localization/app_languages.dart';
import '../motion/splash_overlay.dart';
import '../providers/settings_provider.dart';
import '../../theme/app_theme.dart';
import '../widgets/offline_banner.dart';

double transitTextScaleFactor(double systemScale, double preferenceScale) =>
    (systemScale * preferenceScale).clamp(0.8, 1.3).toDouble();

/// MaterialApp shared by both apps: theme, language, RTL/LTR, text scale,
/// motion setting and the opening animation.
@immutable
class TransitAppSettingsOverride {
  const TransitAppSettingsOverride({
    required this.locale,
    required this.themeMode,
  });

  final Locale? locale;
  final ThemeMode themeMode;
}

class TransitMaterialApp extends ConsumerWidget {
  const TransitMaterialApp({
    super.key,
    required this.router,
    this.settingsOverride,
    this.showSplashOverlay = true,
  });

  final GoRouter router;
  final TransitAppSettingsOverride? settingsOverride;
  final bool showSplashOverlay;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final lightTheme = AppTheme.lightTheme;
    final darkTheme = AppTheme.darkTheme.copyWith(
      scaffoldBackgroundColor: AppColors.scaffoldDark,
    );
    final themeMode = settingsOverride?.themeMode ?? settings.themeMode;
    final selectedTheme = switch (themeMode) {
      ThemeMode.light => lightTheme,
      ThemeMode.dark => darkTheme,
      ThemeMode.system =>
        MediaQuery.platformBrightnessOf(context) == Brightness.dark
            ? darkTheme
            : lightTheme,
    };
    return AnimatedTheme(
      data: selectedTheme,
      duration: const Duration(milliseconds: 600),
      curve: Curves.easeInOutCubic,
      child: MaterialApp.router(
        title: 'TransitSync',
        debugShowCheckedModeBanner: false,
        routerConfig: router,
        theme: lightTheme,
        darkTheme: darkTheme,
        themeMode: settingsOverride?.themeMode ?? settings.themeMode,
        locale: settingsOverride == null
            ? settings.locale
            : settingsOverride!.locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: appSupportedLocales,
        builder: (context, child) {
          final media = MediaQuery.of(context);

          // The chosen scale is applied on top of the phone's text scale.
          final system = media.textScaler.scale(1.0);
          final factor = transitTextScaleFactor(system, settings.textScale);
          final iconButtonStyle = Theme.of(context).iconButtonTheme.style
              ?.copyWith(iconSize: WidgetStatePropertyAll(24 * factor));
          const overlayStyle = SystemUiOverlayStyle(
            statusBarColor: AppColors.tealColor,
            statusBarIconBrightness: Brightness.light,
            statusBarBrightness: Brightness.dark,
            systemNavigationBarColor: AppColors.tealColor,
            systemNavigationBarDividerColor: Colors.transparent,
            systemNavigationBarIconBrightness: Brightness.light,
            systemNavigationBarContrastEnforced: false,
          );

          return AnnotatedRegion<SystemUiOverlayStyle>(
            value: overlayStyle,
            child: MediaQuery(
              data: media.copyWith(textScaler: TextScaler.linear(factor)),
              child: IconButtonTheme(
                data: IconButtonThemeData(style: iconButtonStyle),
                child: IconTheme(
                  data: Theme.of(context).iconTheme.copyWith(size: 24 * factor),
                  child: showSplashOverlay
                      ? SplashOverlay(child: _appContent(child))
                      : _appContent(child),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _appContent(Widget? child) => ValueListenableBuilder<RouteInformation>(
    valueListenable: router.routeInformationProvider,
    builder: (context, routeInformation, _) {
      final path = routeInformation.uri.path;
      final showOfflineBanner = path != '/map' && path != '/search';
      return Stack(
        fit: StackFit.expand,
        children: [
          Positioned.fill(child: child ?? const SizedBox.shrink()),
          if (showOfflineBanner) const OfflineBanner(),
        ],
      );
    },
  );
}
