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
      await notifier.setLocale(const Locale('fr'));
      expect(prefs.getString('settings.locale_v2'), 'fr');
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
      expect(settings.locale?.languageCode, 'fr');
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
      expect(defaults.locale, isNull);
      expect(defaults.themeMode, ThemeMode.system);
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
