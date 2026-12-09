import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'admin/admin_app.dart';
import 'admin/auth_provider.dart';
import 'core/config/app_config.dart';
import 'core/config/firebase_options.dart';
import 'core/providers/settings_provider.dart';
import 'core/services/preferences_service.dart';

/// Admin dashboard entry point (web).
/// Run: flutter run -t lib/main_admin.dart -d chrome
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  AppConfig.debugPrintConfiguration();
  late final AsyncValue<void> firebaseInitialization;
  try {
    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
    }
    FirebaseFirestore.instance.settings = const Settings(
      persistenceEnabled: true,
    );
    firebaseInitialization = const AsyncData<void>(null);
  } on Object catch (error, stackTrace) {
    debugPrint('Admin Firebase initialization failed: $error\n$stackTrace');
    firebaseInitialization = AsyncError<void>(error, stackTrace);
  }
  final preferences = await SharedPreferences.getInstance();
  await PreferencesService.normalizeLanguagePreference(preferences);
  runApp(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(preferences),
        adminFirebaseInitializationProvider.overrideWithValue(
          firebaseInitialization,
        ),
      ],
      child: const AdminApp(),
    ),
  );
}
