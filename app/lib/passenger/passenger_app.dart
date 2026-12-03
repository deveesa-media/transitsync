import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/app/transit_material_app.dart';
import '../core/localization/app_languages.dart';
import '../core/providers/settings_provider.dart';
import '../core/theme/app_colors.dart';
import '../core/utils/context_extensions.dart';
import '../core/services/preferences_service.dart';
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
    _preferences = PreferencesService.loadForStartup();
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: AppColors.tealColor,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
        systemNavigationBarColor: AppColors.tealColor,
        systemNavigationBarDividerColor: Colors.transparent,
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
            onRetry: () => setState(
              () => _preferences = PreferencesService.loadForStartup(),
            ),
          ),
        );
      }
      return const _PreferencesLoading();
    },
  );
}

class PassengerApp extends ConsumerWidget {
  const PassengerApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return TransitMaterialApp(
      router: ref.watch(passengerRouterProvider),
      showSplashOverlay: true,
    );
  }
}

class _PreferencesLoading extends StatelessWidget {
  const _PreferencesLoading();

  @override
  Widget build(BuildContext context) => Directionality(
    textDirection: TextDirection.ltr,
    child: ColoredBox(
      color: AppColors.tealColor,
      child: Center(
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0.97, end: 1),
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOutCubic,
          builder: (context, scale, child) => Opacity(
            opacity: ((scale - 0.97) / 0.03).clamp(0.0, 1.0).toDouble(),
            child: Transform.scale(scale: scale, child: child),
          ),
          child: const Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.alt_route, size: 64, color: Color(0xFFFFFFFF)),
            ],
          ),
        ),
      ),
    ),
  );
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
              Text(
                context.l10n.appName,
                style: const TextStyle(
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
