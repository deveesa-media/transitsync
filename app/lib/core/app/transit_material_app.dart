import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../l10n/generated/app_localizations.dart';
import '../motion/splash_overlay.dart';
import '../providers/settings_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/offline_banner.dart';

/// MaterialApp shared by both apps: theme, language, RTL/LTR, text scale,
/// motion setting and the opening animation.
class TransitMaterialApp extends ConsumerWidget {
  const TransitMaterialApp({super.key, required this.router});

  final GoRouter router;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    return MaterialApp.router(
      title: 'TransitSync',
      debugShowCheckedModeBanner: false,
      routerConfig: router,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: settings.themeMode,
      locale: settings.locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      builder: (context, child) {
        final media = MediaQuery.of(context);

        // The chosen scale is applied on top of the phone's text scale.
        final system = media.textScaler.scale(1.0);
        final factor = (system * settings.textScale)
            .clamp(0.75, 2.2)
            .toDouble();

        return MediaQuery(
          data: media.copyWith(
            textScaler: TextScaler.linear(factor),
            // Every animation in the app checks this one flag.
            disableAnimations: media.disableAnimations || settings.reduceMotion,
          ),
          child: Column(
            children: [
              const OfflineBanner(),
              Expanded(
                child: SplashOverlay(child: child ?? const SizedBox.shrink()),
              ),
            ],
          ),
        );
      },
    );
  }
}
