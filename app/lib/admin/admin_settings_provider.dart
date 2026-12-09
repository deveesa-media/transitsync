import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/localization/app_languages.dart';
import '../core/providers/settings_provider.dart';

@immutable
class AdminAppSettings {
  const AdminAppSettings({this.locale = const Locale('ar')});

  final Locale locale;

  AdminAppSettings copyWith({Locale? locale}) =>
      AdminAppSettings(locale: locale ?? this.locale);
}

class AdminSettingsNotifier extends Notifier<AdminAppSettings> {
  static const _localeKey = 'app_language';

  @override
  AdminAppSettings build() {
    final preferences = ref.watch(sharedPreferencesProvider);
    final localeCode =
        preferences.getString(_localeKey) ??
        preferences.getString('settings.locale_v2') ??
        preferences.getString('settings.locale') ??
        preferences.getString('admin.settings.locale');
    final isSupported = appSupportedLocales.any(
      (supported) => supported.languageCode == localeCode,
    );
    return AdminAppSettings(locale: Locale(isSupported ? localeCode! : 'ar'));
  }

  Future<void> setLocale(Locale? locale) async {
    final selectedLocale = locale ?? const Locale('ar');
    if (!appSupportedLocales.any(
      (supported) => supported.languageCode == selectedLocale.languageCode,
    )) {
      throw ArgumentError.value(
        selectedLocale,
        'locale',
        'Unsupported app language.',
      );
    }

    state = state.copyWith(locale: selectedLocale);
    final preferences = ref.read(sharedPreferencesProvider);
    final saved = await preferences.setString(
      _localeKey,
      selectedLocale.languageCode,
    );
    if (!saved) throw StateError('Could not save admin language preference.');
  }
}

final adminSettingsProvider =
    NotifierProvider<AdminSettingsNotifier, AdminAppSettings>(
      AdminSettingsNotifier.new,
    );
