import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/preferred_place.dart';

class PreferencesService {
  PreferencesService(this._prefs);

  static const _themeKey = 'settings.themeMode';
  static const _localeKey = 'settings.locale';
  static const _legacyLargeTextKey = 'settings.largeText';
  static const _textScaleKey = 'settings.textScale';
  static const _reduceMotionKey = 'settings.reduceMotion';
  static const _walkingSpeedKey = 'settings.walkingSpeedKmh';
  static const _maxWalkKey = 'settings.maxWalkingDistanceMeters';
  static const _onboardingKey = 'settings.onboardingDone';
  static const _homePlaceKey = 'settings.homePlace';
  static const _workPlaceKey = 'settings.workPlace';
  static const _lastMapRegionKey = 'map.lastRegion';
  static const _fakeCallDelayKey = 'settings.fakeCallDelaySeconds';
  static const _fakeCallNameKey = 'settings.fakeCallName';

  static const allowedTextScales = <double>[0.85, 1, 1.15, 1.3];
  static const allowedWalkingSpeeds = <double>[3.5, 5, 6];
  static const allowedWalkingDistances = <int>[300, 600, 1000, 1500];
  static const defaultFakeCallDelaySeconds = 10;
  static const defaultFakeCallName = 'ماما';

  final SharedPreferences _prefs;

  ThemeMode get themeMode =>
      ThemeMode.values.asNameMap()[_prefs.getString(_themeKey)] ??
      ThemeMode.system;

  String? get localeCode => _prefs.getString(_localeKey);

  double get textScale {
    final saved = _prefs.getDouble(_textScaleKey);
    if (saved != null && allowedTextScales.contains(saved)) return saved;
    return _prefs.getBool(_legacyLargeTextKey) == true ? 1.15 : 1;
  }

  bool get reduceMotion => _prefs.getBool(_reduceMotionKey) ?? false;
  double get walkingSpeedKmh {
    final saved = _prefs.getDouble(_walkingSpeedKey);
    return allowedWalkingSpeeds.contains(saved) ? saved! : 5;
  }

  int get maxWalkingDistanceMeters {
    final saved = _prefs.getInt(_maxWalkKey);
    return allowedWalkingDistances.contains(saved) ? saved! : 600;
  }

  bool get onboardingDone => _prefs.getBool(_onboardingKey) ?? false;
  PreferredPlace? get homePlace => _readPlace(_homePlaceKey);
  PreferredPlace? get workPlace => _readPlace(_workPlaceKey);
  String? get lastMapRegion => _prefs.getString(_lastMapRegionKey);
  int get fakeCallDelaySeconds {
    final saved = _prefs.getInt(_fakeCallDelayKey);
    return saved != null && saved >= 1 && saved <= 3600
        ? saved
        : defaultFakeCallDelaySeconds;
  }

  String get fakeCallName {
    final saved = _prefs.getString(_fakeCallNameKey);
    return saved == null || saved.trim().isEmpty ? defaultFakeCallName : saved;
  }

  Future<void> setThemeMode(ThemeMode value) =>
      _save(_prefs.setString(_themeKey, value.name), _themeKey);

  Future<void> setLocale(Locale? value) => value == null
      ? _save(_prefs.remove(_localeKey), _localeKey)
      : _save(_prefs.setString(_localeKey, value.languageCode), _localeKey);

  Future<void> setTextScale(double value) {
    if (!allowedTextScales.contains(value)) {
      throw ArgumentError.value(value, 'value', 'Unsupported text scale.');
    }
    return _save(_prefs.setDouble(_textScaleKey, value), _textScaleKey);
  }

  Future<void> setReduceMotion(bool value) =>
      _save(_prefs.setBool(_reduceMotionKey, value), _reduceMotionKey);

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

  Future<void> resetForSkip() async {
    await setThemeMode(ThemeMode.system);
    await setLocale(null);
    await setTextScale(1);
    await setReduceMotion(false);
    await setWalkingSpeed(5);
    await setMaxWalkingDistance(600);
    await setHomePlace(null);
    await setWorkPlace(null);
  }

  PreferredPlace? _readPlace(String key) {
    final raw = _prefs.getString(key);
    if (raw == null) return null;
    final value = jsonDecode(raw);
    if (value is! Map<String, dynamic>) {
      throw FormatException('$key must contain an object.');
    }
    return PreferredPlace.fromJson(value);
  }

  Future<void> _setPlace(String key, PreferredPlace? place) => place == null
      ? _save(_prefs.remove(key), key)
      : _save(_prefs.setString(key, jsonEncode(place.toJson())), key);

  Future<void> _save(Future<bool> result, String key) async {
    if (!await result) throw StateError('Could not save preference $key.');
  }
}
