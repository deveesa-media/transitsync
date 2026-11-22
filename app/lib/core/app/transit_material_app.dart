import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../l10n/generated/app_localizations.dart';
import '../providers/settings_provider.dart';
import '../theme/app_theme.dart';

/// MaterialApp shared by both apps: theme, language, RTL/LTR and text scale.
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
        // Respect the phone's font-size setting, and add our own
        // "large text" option on top of it (never below 1x, never above 2.2x).
        final media = MediaQuery.of(context);
        final system = media.textScaler.scale(1.0);
        final extra = settings.largeText ? 1.25 : 1.0;
        final factor = (system * extra).clamp(1.0, 2.2).toDouble();
        return MediaQuery(
          data: media.copyWith(textScaler: TextScaler.linear(factor)),
          child: child ?? const SizedBox.shrink(),
        );
      },
    );
  }
}
