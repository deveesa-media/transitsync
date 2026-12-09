import 'package:app/core/models/preferred_place.dart';
import 'package:app/core/providers/settings_provider.dart';
import 'package:app/core/services/preferences_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'settings and onboarding preferences persist and skip restores defaults',
    () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final container = ProviderContainer(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      );
      addTearDown(container.dispose);

      final notifier = container.read(settingsProvider.notifier);
      expect(container.read(settingsProvider).onboardingDone, isFalse);
      expect(container.read(settingsProvider).walkingSpeedKmh, 5);
      expect(container.read(settingsProvider).maxWalkingDistanceMeters, 600);
      await notifier.setLocale(const Locale('en'));
      expect(prefs.getString('app_language'), 'en');
      expect(prefs.getString('settings.locale'), isNull);
      await notifier.setThemeMode(ThemeMode.dark);
      await notifier.setTextScale(1.3);
      await notifier.setWalkingSpeed(6);
      await notifier.setMaxWalkingDistance(1500);
      await container
          .read(preferencesServiceProvider)
          .setLastMapRegion('EG|Minya');
      await notifier.setPreferredPlace(
        isHome: true,
        place: const PreferredPlace(
          stationId: 'st-1',
          governorateId: 'cairo',
          names: {'en': 'Station', 'ar': 'محطة'},
          latitude: 30,
          longitude: 31,
        ),
      );
      await notifier.completeOnboarding();
      expect(prefs.getBool('isOnboardingDone_v2'), isTrue);

      final restored = ProviderContainer(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      );
      addTearDown(restored.dispose);
      final settings = restored.read(settingsProvider);
      expect(settings.onboardingDone, isTrue);
      expect(settings.locale.languageCode, 'en');
      expect(settings.themeMode, ThemeMode.dark);
      expect(settings.textScale, 1.3);
      expect(settings.walkingSpeedKmh, 6);
      expect(settings.maxWalkingDistanceMeters, 1500);
      expect(settings.homePlace?.stationId, 'st-1');
      expect(
        restored.read(preferencesServiceProvider).lastMapRegion,
        'EG|Minya',
      );

      await restored
          .read(settingsProvider.notifier)
          .completeOnboarding(useDefaults: true);
      final defaults = restored.read(settingsProvider);
      expect(defaults.onboardingDone, isTrue);
      expect(defaults.locale, const Locale('ar'));
      expect(defaults.themeMode, ThemeMode.dark);
      expect(defaults.textScale, 1);
      expect(defaults.walkingSpeedKmh, 5);
      expect(defaults.maxWalkingDistanceMeters, 600);
      expect(defaults.homePlace, isNull);
    },
  );

  test('legacy onboarding keys do not skip the first-run flow', () async {
    SharedPreferences.setMockInitialValues({
      'settings.onboardingDone': true,
      'hasSeenOnboarding': true,
    });
    final preferences = await SharedPreferences.getInstance();
    final service = PreferencesService(preferences);

    expect(service.onboardingDone, isFalse);
    await service.setOnboardingDone(true);
    expect(preferences.getBool('isOnboardingDone_v2'), isTrue);

    await service.resetOnboardingForDebug();
    expect(preferences.getBool('isOnboardingDone_v2'), isNull);
    expect(preferences.getBool('settings.onboardingDone'), isNull);
    expect(preferences.getBool('hasSeenOnboarding'), isNull);
    expect(service.onboardingDone, isFalse);
  });

  test(
    'English language and theme selections use the requested keys',
    () async {
      SharedPreferences.setMockInitialValues({});
      final preferences = await SharedPreferences.getInstance();
      final service = PreferencesService(preferences);

      await service.setLocale(const Locale('en'));
      await service.setThemeMode(ThemeMode.light);

      expect(preferences.getString('app_language'), 'en');
      expect(preferences.getString('app_theme'), 'light');
      expect(service.localeCode, 'en');
      expect(service.themeMode, ThemeMode.light);
    },
  );

  test('admin legacy language and theme preferences remain readable', () async {
    SharedPreferences.setMockInitialValues({
      'admin.settings.locale': 'en',
      'admin.settings.themeMode': 'light',
    });
    final preferences = await SharedPreferences.getInstance();
    final service = PreferencesService(preferences);

    expect(service.localeCode, 'en');
    expect(service.themeMode, ThemeMode.light);
  });

  test(
    'invalid stored setting types fall back without blocking app startup',
    () async {
      SharedPreferences.setMockInitialValues({
        'app_theme': 1,
        'app_language': 1,
        'settings.textScale': 1,
        'settings.walkingSpeedKmh': 'fast',
        'settings.maxWalkingDistanceMeters': '600',
        'isOnboardingDone_v2': 'yes',
        'settings.homePlace': '{"invalid":true}',
      });
      final preferences = await SharedPreferences.getInstance();
      final container = ProviderContainer(
        overrides: [sharedPreferencesProvider.overrideWithValue(preferences)],
      );
      addTearDown(container.dispose);

      final settings = container.read(settingsProvider);

      expect(settings.themeMode, ThemeMode.dark);
      expect(settings.locale, const Locale('ar'));
      expect(settings.textScale, 1);
      expect(settings.walkingSpeedKmh, 5);
      expect(settings.maxWalkingDistanceMeters, 600);
      expect(settings.onboardingDone, isFalse);
      expect(settings.homePlace, isNull);
    },
  );

  test('startup resets unsupported saved languages to Arabic', () async {
    for (final language in ['es', 'it', 'tr']) {
      SharedPreferences.setMockInitialValues({'app_language': language});
      final preferences = await PreferencesService.loadForStartup();
      expect(preferences.getString('app_language'), 'ar');
      expect(PreferencesService(preferences).localeCode, 'ar');
    }
  });

  test('startup defaults to Arabic when no language is saved', () async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await PreferencesService.loadForStartup();

    expect(preferences.getString('app_language'), 'ar');
  });

  test(
    'startup migration resets onboarding once for the new prompt revision',
    () async {
      SharedPreferences.setMockInitialValues({'isOnboardingDone_v2': true});

      final preferences = await PreferencesService.loadForStartup();
      expect(preferences.getBool('isOnboardingDone_v2'), isFalse);
      expect(
        preferences.getInt('onboarding.promptRevision'),
        PreferencesService.onboardingPromptRevision,
      );

      await preferences.setBool('isOnboardingDone_v2', true);
      await PreferencesService.loadForStartup();
      expect(preferences.getBool('isOnboardingDone_v2'), isTrue);
    },
  );
}
