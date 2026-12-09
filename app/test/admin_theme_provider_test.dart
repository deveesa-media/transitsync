import 'package:app/admin/admin_theme_provider.dart';
import 'package:app/core/localization/app_languages.dart';
import 'package:app/core/providers/settings_provider.dart';
import 'package:app/core/widgets/theme_picker_options.dart';
import 'package:app/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('theme picker updates the selected mode immediately', (
    tester,
  ) async {
    var selectedMode = ThemeMode.dark;

    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('ar'),
        supportedLocales: appSupportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) => ThemePickerOptions(
              selectedThemeMode: selectedMode,
              onChanged: (mode) => setState(() => selectedMode = mode),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('وضع ليلي'), findsOneWidget);
    expect(find.text('وضع نهاري'), findsOneWidget);
    await tester.tap(find.text('وضع نهاري'));
    await tester.pumpAndSettle();
    expect(selectedMode, ThemeMode.light);
    expect(find.byIcon(Icons.radio_button_checked), findsOneWidget);
  });

  test(
    'admin theme mode updates and persists across provider instances',
    () async {
      SharedPreferences.setMockInitialValues({});
      final preferences = await SharedPreferences.getInstance();
      final container = ProviderContainer(
        overrides: [sharedPreferencesProvider.overrideWithValue(preferences)],
      );
      addTearDown(container.dispose);

      final themeProvider = container.read(adminThemeProvider);
      expect(themeProvider.themeMode, ThemeMode.dark);

      await themeProvider.setThemeMode(ThemeMode.light);
      expect(themeProvider.themeMode, ThemeMode.light);
      expect(preferences.getString('app_theme'), 'light');

      await themeProvider.setThemeMode(ThemeMode.dark);
      expect(themeProvider.themeMode, ThemeMode.dark);
      expect(preferences.getString('app_theme'), 'dark');

      final restored = ProviderContainer(
        overrides: [sharedPreferencesProvider.overrideWithValue(preferences)],
      );
      addTearDown(restored.dispose);
      expect(restored.read(adminThemeProvider).themeMode, ThemeMode.dark);
    },
  );

  test(
    'admin theme provider reads the passenger legacy preference key',
    () async {
      SharedPreferences.setMockInitialValues({'settings.themeMode': 'light'});
      final preferences = await SharedPreferences.getInstance();
      final container = ProviderContainer(
        overrides: [sharedPreferencesProvider.overrideWithValue(preferences)],
      );
      addTearDown(container.dispose);

      expect(container.read(adminThemeProvider).themeMode, ThemeMode.light);
    },
  );
}
