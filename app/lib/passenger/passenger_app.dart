import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/app/transit_material_app.dart';
import '../core/localization/app_languages.dart';
import '../core/providers/settings_provider.dart';
import '../core/theme/app_colors.dart';
import '../core/utils/context_extensions.dart';
import 'router.dart';

class TransitSyncApp extends StatefulWidget {
  const TransitSyncApp({super.key});

  @override
  State<TransitSyncApp> createState() => _TransitSyncAppState();
}

class _TransitSyncAppState extends State<TransitSyncApp> {
  late Future<SharedPreferences> _preferences;

  @override
  void initState() {
    super.initState();
    _preferences = SharedPreferences.getInstance();
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: AppColors.splashBackground,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
        systemNavigationBarColor: AppColors.splashBackground,
        systemNavigationBarDividerColor: AppColors.splashBackground,
        systemNavigationBarIconBrightness: Brightness.light,
        systemNavigationBarContrastEnforced: false,
      ),
    );
    _configureSystemUi();
  }

  Future<void> _configureSystemUi() async {
    try {
      await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    } on PlatformException catch (error, stackTrace) {
      debugPrint(
        'Configuring edge-to-edge system UI failed: $error\n$stackTrace',
      );
    }
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<SharedPreferences>(
    future: _preferences,
    builder: (context, snapshot) {
      final preferences = snapshot.data;
      if (preferences != null) {
        return ProviderScope(
          overrides: [sharedPreferencesProvider.overrideWithValue(preferences)],
          child: const PassengerApp(),
        );
      }
      if (snapshot.hasError) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: appSupportedLocales,
          home: _PreferencesError(
            error: snapshot.error!,
            onRetry: () =>
                setState(() => _preferences = SharedPreferences.getInstance()),
          ),
        );
      }
      return const ColoredBox(color: AppColors.splashBackground);
    },
  );
}

class PassengerApp extends ConsumerWidget {
  const PassengerApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return TransitMaterialApp(router: ref.watch(passengerRouterProvider));
  }
}

class _PreferencesError extends StatelessWidget {
  const _PreferencesError({required this.error, required this.onRetry});

  final Object error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppColors.tealColor,
    body: SafeArea(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.alt_route, size: 56, color: Color(0xFFFFFFFF)),
              const SizedBox(height: 12),
              const Text(
                'TransitSync',
                style: TextStyle(
                  color: Color(0xFFFFFFFF),
                  fontSize: 28,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                context.l10n.preferencesLoadError(error.toString()),
                textAlign: TextAlign.center,
                style: const TextStyle(color: Color(0xFFFFFFFF)),
              ),
              const SizedBox(height: 16),
              TextButton(onPressed: onRetry, child: Text(context.l10n.retry)),
            ],
          ),
        ),
      ),
    ),
  );
}
