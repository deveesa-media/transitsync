import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../utils/non_fatal_error.dart';

import '../config/firebase_setup.dart';
import '../providers/settings_provider.dart';
import '../../theme/app_theme.dart';

/// Shared start-up for both apps (passenger and admin).
Future<void> bootstrap(Widget app) async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeTransitFirebase();
  try {
    await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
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
  } on PlatformException catch (error, stackTrace) {
    reportNonFatalError(
      error,
      stackTrace: stackTrace,
      operation: 'Configuring the application system UI',
    );
  } on MissingPluginException catch (error, stackTrace) {
    reportNonFatalError(
      error,
      stackTrace: stackTrace,
      operation: 'Configuring the application system UI',
    );
  }
  final prefs = await SharedPreferences.getInstance();
  runApp(
    ProviderScope(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      child: app,
    ),
  );
}
