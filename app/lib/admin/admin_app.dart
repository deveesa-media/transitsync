import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/app/transit_material_app.dart';
import 'admin_settings_provider.dart';
import 'admin_theme_provider.dart';
import 'router.dart';

class AdminApp extends ConsumerWidget {
  const AdminApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(adminSettingsProvider);
    final themeProvider = ref.watch(adminThemeProvider);
    return ListenableBuilder(
      listenable: themeProvider,
      builder: (context, _) => TransitMaterialApp(
        router: ref.watch(adminRouterProvider),
        settingsOverride: TransitAppSettingsOverride(
          locale: settings.locale,
          themeMode: themeProvider.themeMode,
        ),
      ),
    );
  }
}
