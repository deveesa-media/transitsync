import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/localization/app_languages.dart';
import '../core/providers/settings_provider.dart';

@immutable
class AdminAppSettings {
  const AdminAppSettings({this.locale, this.themeMode = ThemeMode.system});

  final Locale? locale;
  final ThemeMode themeMode;

  AdminAppSettings copyWith({
    Locale? locale,
    bool clearLocale = false,
    ThemeMode? themeMode,
  }) {
    return AdminAppSettings(
      locale: clearLocale ? null : (locale ?? this.locale),
      themeMode: themeMode ?? this.themeMode,
    );
  }
}

class AdminSettingsNotifier extends Notifier<AdminAppSettings> {
  static const _localeKey = 'admin.settings.locale';
  static const _themeModeKey = 'admin.settings.themeMode';

  @override
  AdminAppSettings build() {
    final preferences = ref.watch(sharedPreferencesProvider);
    final localeCode = preferences.getString(_localeKey);
    final locale =
        appSupportedLocales.any(
          (supported) => supported.languageCode == localeCode,
        )
        ? Locale(localeCode!)
        : null;
    final themeMode =
        ThemeMode.values.asNameMap()[preferences.getString(_themeModeKey)] ??
        ThemeMode.system;
    return AdminAppSettings(locale: locale, themeMode: themeMode);
  }

  Future<void> setLocale(Locale? locale) async {
    if (locale != null &&
        !appSupportedLocales.any(
          (supported) => supported.languageCode == locale.languageCode,
        )) {
      throw ArgumentError.value(locale, 'locale', 'Unsupported app language.');
    }

    state = state.copyWith(locale: locale, clearLocale: locale == null);
    final preferences = ref.read(sharedPreferencesProvider);
    final saved = locale == null
        ? await preferences.remove(_localeKey)
        : await preferences.setString(_localeKey, locale.languageCode);
    if (!saved) throw StateError('Could not save admin language preference.');
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    state = state.copyWith(themeMode: mode);
    final saved = await ref
        .read(sharedPreferencesProvider)
        .setString(_themeModeKey, mode.name);
    if (!saved) throw StateError('Could not save admin theme preference.');
  }
}

final adminSettingsProvider =
    NotifierProvider<AdminSettingsNotifier, AdminAppSettings>(
      AdminSettingsNotifier.new,
    );
