import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/preferred_place.dart';
import '../services/preferences_service.dart';
import '../localization/app_languages.dart';

/// Overridden in `bootstrap()` with the real instance, so reading settings
/// stays synchronous and the first frame already has the right theme/language.
final sharedPreferencesProvider = Provider<SharedPreferences>(
  (ref) => throw UnimplementedError('sharedPreferencesProvider not overridden'),
);

final preferencesServiceProvider = Provider<PreferencesService>(
  (ref) => PreferencesService(ref.watch(sharedPreferencesProvider)),
);

@immutable
class AppSettings {
  const AppSettings({
    this.themeMode = ThemeMode.dark,
    this.locale = const Locale('ar'),
    this.textScale = 1,
    this.walkingSpeedKmh = 5,
    this.maxWalkingDistanceMeters = 600,
    this.onboardingDone = false,
    this.homePlace,
    this.workPlace,
  });

  final ThemeMode themeMode;

  final Locale locale;
  final double textScale;
  final double walkingSpeedKmh;
  final int maxWalkingDistanceMeters;
  final bool onboardingDone;
  final PreferredPlace? homePlace;
  final PreferredPlace? workPlace;

  AppSettings copyWith({
    ThemeMode? themeMode,
    Locale? locale,
    double? textScale,
    double? walkingSpeedKmh,
    int? maxWalkingDistanceMeters,
    bool? onboardingDone,
    PreferredPlace? homePlace,
    bool clearHomePlace = false,
    PreferredPlace? workPlace,
    bool clearWorkPlace = false,
  }) {
    return AppSettings(
      themeMode: themeMode ?? this.themeMode,
      locale: locale ?? this.locale,
      textScale: textScale ?? this.textScale,
      walkingSpeedKmh: walkingSpeedKmh ?? this.walkingSpeedKmh,
      maxWalkingDistanceMeters:
          maxWalkingDistanceMeters ?? this.maxWalkingDistanceMeters,
      onboardingDone: onboardingDone ?? this.onboardingDone,
      homePlace: clearHomePlace ? null : (homePlace ?? this.homePlace),
      workPlace: clearWorkPlace ? null : (workPlace ?? this.workPlace),
    );
  }
}

class SettingsNotifier extends Notifier<AppSettings> {
  PreferencesService get _service => ref.read(preferencesServiceProvider);

  @override
  AppSettings build() {
    return AppSettings(
      themeMode: _service.themeMode,
      locale: Locale(_service.localeCode),
      textScale: _service.textScale,
      walkingSpeedKmh: _service.walkingSpeedKmh,
      maxWalkingDistanceMeters: _service.maxWalkingDistanceMeters,
      onboardingDone: _service.onboardingDone,
      homePlace: _service.homePlace,
      workPlace: _service.workPlace,
    );
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    state = state.copyWith(themeMode: mode);
    await _service.setThemeMode(mode);
  }

  Future<void> setLocale(Locale? locale) async {
    final requestedLocale = locale ?? const Locale('ar');
    final selectedLocale = appSupportedLocales.firstWhere(
      (supported) => supported.languageCode == requestedLocale.languageCode,
      orElse: () => const Locale('ar'),
    );
    state = state.copyWith(locale: selectedLocale);
    await _service.setLocale(selectedLocale);
  }

  Future<void> setTextScale(double value) async {
    state = state.copyWith(textScale: value);
    await _service.setTextScale(value);
  }

  Future<void> setWalkingSpeed(double value) async {
    state = state.copyWith(walkingSpeedKmh: value);
    await _service.setWalkingSpeed(value);
  }

  Future<void> setMaxWalkingDistance(int value) async {
    state = state.copyWith(maxWalkingDistanceMeters: value);
    await _service.setMaxWalkingDistance(value);
  }

  Future<void> setPreferredPlace({
    required bool isHome,
    required PreferredPlace? place,
  }) async {
    state = isHome
        ? state.copyWith(homePlace: place, clearHomePlace: place == null)
        : state.copyWith(workPlace: place, clearWorkPlace: place == null);
    if (isHome) {
      await _service.setHomePlace(place);
    } else {
      await _service.setWorkPlace(place);
    }
  }

  Future<void> completeOnboarding({bool useDefaults = false}) async {
    if (useDefaults) {
      await _service.resetForSkip();
      state = const AppSettings();
    }
    state = state.copyWith(onboardingDone: true);
    await _service.setOnboardingDone(true);
  }

  Future<void> reopenOnboarding() async {
    state = state.copyWith(onboardingDone: false);
    await _service.setOnboardingDone(false);
  }

  Future<void> resetOnboardingForDebug() async {
    state = state.copyWith(onboardingDone: false, locale: const Locale('ar'));
    await _service.resetOnboardingForDebug();
  }
}

final settingsProvider = NotifierProvider<SettingsNotifier, AppSettings>(
  SettingsNotifier.new,
);
