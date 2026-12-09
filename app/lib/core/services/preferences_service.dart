import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../localization/app_languages.dart';
import '../models/preferred_place.dart';
import '../models/trusted_contact.dart';

class PreferencesService {
  PreferencesService(this._prefs);

  static const _themeKey = 'app_theme';
  static const _legacyThemeKey = 'settings.themeMode';
  static const _localeKey = 'app_language';
  static const _previousLocaleKey = 'settings.locale_v2';
  static const _legacyLocaleKey = 'settings.locale';
  static const _legacyAdminLocaleKey = 'admin.settings.locale';
  static const _legacyLargeTextKey = 'settings.largeText';
  static const _textScaleKey = 'settings.textScale';
  static const _walkingSpeedKey = 'settings.walkingSpeedKmh';
  static const _maxWalkKey = 'settings.maxWalkingDistanceMeters';
  static const _onboardingKey = 'isOnboardingDone_v2';
  static const _legacyOnboardingKey = 'settings.onboardingDone';
  static const _previousOnboardingKey = 'hasSeenOnboarding';
  static const _homePlaceKey = 'settings.homePlace';
  static const _workPlaceKey = 'settings.workPlace';
  static const _lastMapRegionKey = 'map.lastRegion';
  static const _fakeCallDelayKey = 'settings.fakeCallDelaySeconds';
  static const _fakeCallNameKey = 'settings.fakeCallName';
  static const _trustedContactsKey = 'safety.trustedContacts';
  static const _trustedContactsConsentKey = 'safety.trustedContactsConsent';
  static const _onboardingPromptRevisionKey = 'onboarding.promptRevision';
  static const onboardingPromptRevision = 1;

  static const allowedTextScales = <double>[0.85, 1, 1.15, 1.3];
  static const allowedWalkingSpeeds = <double>[3.5, 5, 6];
  static const allowedWalkingDistances = <int>[300, 600, 1000, 1500];
  static const defaultFakeCallDelaySeconds = 10;
  static const defaultFakeCallName = 'Incoming call';

  final SharedPreferences _prefs;

  static Future<SharedPreferences> loadForStartup() async {
    final preferences = await SharedPreferences.getInstance();
    if (_readInt(preferences, _onboardingPromptRevisionKey) !=
        onboardingPromptRevision) {
      if (!await preferences.setBool(_onboardingKey, false)) {
        throw StateError('Could not reset the onboarding completion flag.');
      }
      if (!await preferences.setInt(
        _onboardingPromptRevisionKey,
        onboardingPromptRevision,
      )) {
        throw StateError('Could not save the onboarding prompt revision.');
      }
    }
    await normalizeLanguagePreference(preferences);
    return preferences;
  }

  static Future<void> normalizeLanguagePreference(
    SharedPreferences preferences,
  ) async {
    final savedLanguage = _savedLanguage(preferences);
    final language =
        appSupportedLocales.any(
          (locale) => locale.languageCode == savedLanguage,
        )
        ? savedLanguage!
        : 'ar';
    if (_readString(preferences, _localeKey) != language &&
        !await preferences.setString(_localeKey, language)) {
      throw StateError('Could not save the default app language.');
    }
  }

  ThemeMode get themeMode {
    final savedTheme = _readString(_prefs, _themeKey);
    if (savedTheme == ThemeMode.dark.name) return ThemeMode.dark;
    if (savedTheme == ThemeMode.light.name) return ThemeMode.light;
    final previous =
        ThemeMode.values.asNameMap()[_readString(_prefs, _legacyThemeKey) ??
            _readString(_prefs, 'admin.settings.themeMode')];
    return previous == ThemeMode.light ? ThemeMode.light : ThemeMode.dark;
  }

  String get localeCode =>
      appSupportedLocales.any(
        (locale) => locale.languageCode == _savedLanguage(_prefs),
      )
      ? _savedLanguage(_prefs)!
      : 'ar';

  double get textScale {
    final saved = _readDouble(_prefs, _textScaleKey);
    if (saved != null && allowedTextScales.contains(saved)) return saved;
    return _readBool(_prefs, _legacyLargeTextKey) == true ? 1.15 : 1;
  }

  double get walkingSpeedKmh {
    final saved = _readDouble(_prefs, _walkingSpeedKey);
    return allowedWalkingSpeeds.contains(saved) ? saved! : 5;
  }

  int get maxWalkingDistanceMeters {
    final saved = _readInt(_prefs, _maxWalkKey);
    return allowedWalkingDistances.contains(saved) ? saved! : 600;
  }

  bool get onboardingDone => _readBool(_prefs, _onboardingKey) ?? false;
  PreferredPlace? get homePlace => _readPlace(_homePlaceKey);
  PreferredPlace? get workPlace => _readPlace(_workPlaceKey);
  String? get lastMapRegion => _readString(_prefs, _lastMapRegionKey);
  int get fakeCallDelaySeconds {
    final saved = _readInt(_prefs, _fakeCallDelayKey);
    return saved != null && saved >= 1 && saved <= 3600
        ? saved
        : defaultFakeCallDelaySeconds;
  }

  String get fakeCallName {
    return savedFakeCallName ?? defaultFakeCallName;
  }

  String? get savedFakeCallName {
    final saved = _readString(_prefs, _fakeCallNameKey);
    return saved == null || saved.trim().isEmpty ? null : saved;
  }

  bool get trustedContactsConsent =>
      _readBool(_prefs, _trustedContactsConsentKey) ?? false;

  List<TrustedContact> get trustedContacts {
    final raw = _readString(_prefs, _trustedContactsKey);
    if (raw == null) return const [];
    final decoded = jsonDecode(raw);
    if (decoded is! List) {
      throw const FormatException('Trusted contacts must be a list.');
    }
    return decoded.map((item) {
      if (item is! Map<String, dynamic>) {
        throw const FormatException('Trusted contact must be an object.');
      }
      return TrustedContact.fromJson(item);
    }).toList();
  }

  Future<void> setThemeMode(ThemeMode value) {
    if (value != ThemeMode.dark && value != ThemeMode.light) {
      throw ArgumentError.value(value, 'value', 'Use dark or light theme.');
    }
    return _save(_prefs.setString(_themeKey, value.name), _themeKey);
  }

  Future<void> setLocale(Locale? value) async {
    final languageCode = value?.languageCode ?? 'ar';
    if (!appSupportedLocales.any(
      (locale) => locale.languageCode == languageCode,
    )) {
      throw ArgumentError.value(value, 'value', 'Unsupported app language.');
    }
    await _save(_prefs.setString(_localeKey, languageCode), _localeKey);
    await _save(_prefs.remove(_previousLocaleKey), _previousLocaleKey);
    await _save(_prefs.remove(_legacyLocaleKey), _legacyLocaleKey);
    await _save(_prefs.remove(_legacyAdminLocaleKey), _legacyAdminLocaleKey);
  }

  Future<void> setTextScale(double value) {
    if (!allowedTextScales.contains(value)) {
      throw ArgumentError.value(value, 'value', 'Unsupported text scale.');
    }
    return _save(_prefs.setDouble(_textScaleKey, value), _textScaleKey);
  }

  Future<void> setWalkingSpeed(double value) {
    if (!allowedWalkingSpeeds.contains(value)) {
      throw ArgumentError.value(value, 'value', 'Unsupported walking speed.');
    }
    return _save(_prefs.setDouble(_walkingSpeedKey, value), _walkingSpeedKey);
  }

  Future<void> setMaxWalkingDistance(int value) {
    if (!allowedWalkingDistances.contains(value)) {
      throw ArgumentError.value(
        value,
        'value',
        'Unsupported walking distance.',
      );
    }
    return _save(_prefs.setInt(_maxWalkKey, value), _maxWalkKey);
  }

  Future<void> setOnboardingDone(bool value) =>
      _save(_prefs.setBool(_onboardingKey, value), _onboardingKey);

  Future<void> resetOnboardingForDebug() async {
    await _save(_prefs.remove(_onboardingKey), _onboardingKey);
    await _save(_prefs.remove(_legacyOnboardingKey), _legacyOnboardingKey);
    await _save(_prefs.remove(_previousOnboardingKey), _previousOnboardingKey);
    await _save(_prefs.setString(_localeKey, 'ar'), _localeKey);
    await _save(_prefs.remove(_previousLocaleKey), _previousLocaleKey);
    await _save(_prefs.remove(_legacyLocaleKey), _legacyLocaleKey);
    await _save(_prefs.remove(_legacyAdminLocaleKey), _legacyAdminLocaleKey);
  }

  Future<void> setHomePlace(PreferredPlace? value) =>
      _setPlace(_homePlaceKey, value);

  Future<void> setWorkPlace(PreferredPlace? value) =>
      _setPlace(_workPlaceKey, value);

  Future<void> setLastMapRegion(String value) {
    if (value.trim().isEmpty) {
      throw ArgumentError.value(value, 'value', 'Map region cannot be empty.');
    }
    return _save(_prefs.setString(_lastMapRegionKey, value), _lastMapRegionKey);
  }

  Future<void> setFakeCallDelaySeconds(int value) {
    if (value < 1 || value > 3600) {
      throw ArgumentError.value(
        value,
        'value',
        'Fake call delay must be between 1 and 3600 seconds.',
      );
    }
    return _save(_prefs.setInt(_fakeCallDelayKey, value), _fakeCallDelayKey);
  }

  Future<void> setFakeCallName(String value) {
    final name = value.trim();
    if (name.isEmpty) {
      throw ArgumentError.value(value, 'value', 'Caller name cannot be empty.');
    }
    return _save(_prefs.setString(_fakeCallNameKey, name), _fakeCallNameKey);
  }

  Future<void> setTrustedContactsConsent() async {
    await _save(
      _prefs.setBool(_trustedContactsConsentKey, true),
      _trustedContactsConsentKey,
    );
  }

  Future<void> saveTrustedContact(
    TrustedContact contact, {
    String? previousPhone,
  }) async {
    if (!trustedContactsConsent) {
      throw StateError('Trusted-contact consent is required.');
    }
    final name = contact.name.trim();
    final phone = TrustedContact.normalizePhone(contact.phone);
    if (name.isEmpty || !TrustedContact.isValidPhone(phone)) {
      throw ArgumentError('Trusted contact name or phone is invalid.');
    }
    final contacts = trustedContacts;
    final existingIndex = previousPhone == null
        ? -1
        : contacts.indexWhere((item) => item.phone == previousPhone);
    if (previousPhone != null && existingIndex < 0) {
      throw StateError('Trusted contact no longer exists.');
    }
    if (contacts.any(
      (item) => item.phone == phone && item.phone != previousPhone,
    )) {
      throw ArgumentError('A trusted contact with this phone already exists.');
    }
    final updated = List<TrustedContact>.of(contacts);
    final saved = TrustedContact(name: name, phone: phone);
    if (existingIndex < 0) {
      updated.add(saved);
    } else {
      updated[existingIndex] = saved;
    }
    await _save(
      _prefs.setString(
        _trustedContactsKey,
        jsonEncode(updated.map((item) => item.toJson()).toList()),
      ),
      _trustedContactsKey,
    );
  }

  Future<void> removeTrustedContact(String phone) async {
    final contacts = trustedContacts
      ..removeWhere((item) => item.phone == phone);
    await _save(
      _prefs.setString(
        _trustedContactsKey,
        jsonEncode(contacts.map((item) => item.toJson()).toList()),
      ),
      _trustedContactsKey,
    );
  }

  Future<void> revokeTrustedContactsConsent() async {
    await _save(_prefs.remove(_trustedContactsKey), _trustedContactsKey);
    await _save(
      _prefs.remove(_trustedContactsConsentKey),
      _trustedContactsConsentKey,
    );
  }

  Future<void> resetForSkip() async {
    await setThemeMode(ThemeMode.dark);
    await setLocale(null);
    await setTextScale(1);
    await setWalkingSpeed(5);
    await setMaxWalkingDistance(600);
    await setHomePlace(null);
    await setWorkPlace(null);
  }

  PreferredPlace? _readPlace(String key) {
    final raw = _readString(_prefs, key);
    if (raw == null) return null;
    try {
      final value = jsonDecode(raw);
      if (value is! Map<String, dynamic>) {
        throw FormatException('$key must contain an object.');
      }
      return PreferredPlace.fromJson(value);
    } on FormatException catch (error, stackTrace) {
      debugPrint('Ignoring invalid saved preference $key: $error\n$stackTrace');
      return null;
    }
  }

  Future<void> _setPlace(String key, PreferredPlace? place) => place == null
      ? _save(_prefs.remove(key), key)
      : _save(_prefs.setString(key, jsonEncode(place.toJson())), key);

  Future<void> _save(Future<bool> result, String key) async {
    if (!await result) throw StateError('Could not save preference $key.');
  }
}

String? _savedLanguage(SharedPreferences preferences) =>
    _readString(preferences, PreferencesService._localeKey) ??
    _readString(preferences, PreferencesService._previousLocaleKey) ??
    _readString(preferences, PreferencesService._legacyLocaleKey) ??
    _readString(preferences, PreferencesService._legacyAdminLocaleKey);

String? _readString(SharedPreferences preferences, String key) {
  final value = preferences.get(key);
  if (value == null || value is String) return value as String?;
  debugPrint('Ignoring non-string saved preference $key.');
  return null;
}

int? _readInt(SharedPreferences preferences, String key) {
  final value = preferences.get(key);
  if (value == null || value is int) return value as int?;
  debugPrint('Ignoring non-integer saved preference $key.');
  return null;
}

double? _readDouble(SharedPreferences preferences, String key) {
  final value = preferences.get(key);
  if (value == null) return null;
  if (value is num) return value.toDouble();
  debugPrint('Ignoring non-numeric saved preference $key.');
  return null;
}

bool? _readBool(SharedPreferences preferences, String key) {
  final value = preferences.get(key);
  if (value == null || value is bool) return value as bool?;
  debugPrint('Ignoring non-boolean saved preference $key.');
  return null;
}
