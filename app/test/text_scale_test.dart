import 'package:app/core/providers/settings_provider.dart';
import 'package:app/core/theme/app_theme.dart';
import 'package:app/core/widgets/settings_panel.dart';
import 'package:app/core/app/transit_material_app.dart';
import 'package:app/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('clamps system text scale to the supported accessibility range', () {
    expect(transitTextScaleFactor(1, 1), 1);
    expect(transitTextScaleFactor(1.3, 1), 1.3);
    expect(transitTextScaleFactor(1.5, 1), 1.3);
    expect(transitTextScaleFactor(0.5, 1), 0.8);
  });

  testWidgets('settings layout has no overflow at supported text scales', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();

    for (final systemScale in [1.0, 1.3, 1.5]) {
      final scale = transitTextScaleFactor(systemScale, 1);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [sharedPreferencesProvider.overrideWithValue(preferences)],
          child: MaterialApp(
            theme: AppTheme.light,
            locale: const Locale('en'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: const [
              Locale('ar'),
              Locale('en'),
              Locale('fr'),
              Locale('de'),
              Locale('it'),
            ],
            home: Builder(
              builder: (context) => MediaQuery(
                data: MediaQuery.of(context)
                    .copyWith(textScaler: TextScaler.linear(scale)),
                child: IconTheme(
                  data: Theme.of(context).iconTheme.copyWith(size: 24 * scale),
                  child: const Scaffold(
                    body: SingleChildScrollView(child: SettingsPanel()),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('العربية'), findsOneWidget);
      expect(find.text('English'), findsOneWidget);
      expect(find.text('Français'), findsOneWidget);
      expect(find.text('Deutsch'), findsOneWidget);
      expect(find.text('Italiano'), findsOneWidget);
      expect(find.text('Español'), findsOneWidget);
      expect(
        IconTheme.of(tester.element(find.byIcon(Icons.brightness_auto))).size,
        24,
      );
      expect(tester.takeException(), isNull);
    }
  });
}
