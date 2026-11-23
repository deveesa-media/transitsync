import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Overridden in `bootstrap()` with the real instance, so reading settings
/// stays synchronous and the first frame already has the right theme/language.
final sharedPreferencesProvider = Provider<SharedPreferences>(
  (ref) => throw UnimplementedError('sharedPreferencesProvider not overridden'),
);

@immutable
class AppSettings {
  const AppSettings({
    this.themeMode = ThemeMode.system,
    this.locale,
    this.largeText = false,
    this.reduceMotion = false,
  });

  final ThemeMode themeMode;

  /// `null` means "follow the phone's language".
  final Locale? locale;
  final bool largeText;
  final bool reduceMotion;

  AppSettings copyWith({
    ThemeMode? themeMode,
    Locale? locale,
    bool clearLocale = false,
    bool? largeText,
    bool? reduceMotion,
  }) {
    return AppSettings(
      themeMode: themeMode ?? this.themeMode,
      locale: clearLocale ? null : (locale ?? this.locale),
      largeText: largeText ?? this.largeText,
      reduceMotion: reduceMotion ?? this.reduceMotion,
    );
  }
}

class SettingsNotifier extends Notifier<AppSettings> {
  static const _themeKey = 'settings.themeMode';
  static const _localeKey = 'settings.locale';
  static const _largeTextKey = 'settings.largeText';
  static const _reduceMotionKey = 'settings.reduceMotion';

  SharedPreferences get _prefs => ref.read(sharedPreferencesProvider);

  @override
  AppSettings build() {
    final themeName = _prefs.getString(_themeKey);
    final language = _prefs.getString(_localeKey);
    return AppSettings(
      themeMode: ThemeMode.values.asNameMap()[themeName] ?? ThemeMode.system,
      locale: language == null ? null : Locale(language),
      largeText: _prefs.getBool(_largeTextKey) ?? false,
      reduceMotion: _prefs.getBool(_reduceMotionKey) ?? false,
    );
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    state = state.copyWith(themeMode: mode);
    await _prefs.setString(_themeKey, mode.name);
  }

  Future<void> setLocale(Locale? locale) async {
    if (locale == null) {
      state = state.copyWith(clearLocale: true);
      await _prefs.remove(_localeKey);
    } else {
      state = state.copyWith(locale: locale);
      await _prefs.setString(_localeKey, locale.languageCode);
    }
  }

  Future<void> setLargeText(bool value) async {
    state = state.copyWith(largeText: value);
    await _prefs.setBool(_largeTextKey, value);
  }

  Future<void> setReduceMotion(bool value) async {
    state = state.copyWith(reduceMotion: value);
    await _prefs.setBool(_reduceMotionKey, value);
  }
}

final settingsProvider =
    NotifierProvider<SettingsNotifier, AppSettings>(SettingsNotifier.new);
