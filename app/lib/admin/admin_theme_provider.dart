import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/providers/settings_provider.dart';

class AdminThemeProvider extends ChangeNotifier {
  AdminThemeProvider(this._preferences)
    : _themeMode = switch (_preferences.getString(_themeModeKey) ??
          _preferences.getString('settings.themeMode') ??
          _preferences.getString(_legacyThemeModeKey)) {
        'light' => ThemeMode.light,
        _ => ThemeMode.dark,
      };

  static const _themeModeKey = 'app_theme';
  static const _legacyThemeModeKey = 'admin.settings.themeMode';

  final SharedPreferences _preferences;
  ThemeMode _themeMode;

  ThemeMode get themeMode => _themeMode;

  Future<void> setThemeMode(ThemeMode mode) async {
    if (mode != ThemeMode.dark && mode != ThemeMode.light) {
      throw ArgumentError.value(mode, 'mode', 'Use dark or light theme.');
    }
    if (mode == _themeMode) return;

    final previousMode = _themeMode;
    _themeMode = mode;
    notifyListeners();

    final saved = await _preferences.setString(_themeModeKey, mode.name);
    if (!saved) {
      _themeMode = previousMode;
      notifyListeners();
      throw StateError('Could not save admin theme preference.');
    }
  }
}

final adminThemeProvider = Provider<AdminThemeProvider>((ref) {
  final provider = AdminThemeProvider(ref.watch(sharedPreferencesProvider));
  ref.onDispose(provider.dispose);
  return provider;
});
