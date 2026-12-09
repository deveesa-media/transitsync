import 'package:app/admin/admin_settings_provider.dart';
import 'package:app/admin/screens/admin_settings_screen.dart';
import 'package:app/core/app/transit_material_app.dart';
import 'package:app/core/providers/settings_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets(
    'admin text scale is localized, compact, and persisted globally',
    (tester) async {
      SharedPreferences.setMockInitialValues({'app_language': 'en'});
      final preferences = await SharedPreferences.getInstance();
      final container = ProviderContainer(
        overrides: [sharedPreferencesProvider.overrideWithValue(preferences)],
      );
      addTearDown(container.dispose);

      final router = GoRouter(
        initialLocation: '/settings',
        routes: [
          GoRoute(
            path: '/settings',
            builder: (context, state) => const AdminSettingsScreen(),
          ),
        ],
      );
      addTearDown(router.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: TransitMaterialApp(router: router, showSplashOverlay: false),
        ),
      );
      await tester.pumpAndSettle();

      const expected = <String, (String, List<String>)>{
        'ar': ('حجم النص', ['صغير', 'عادي (افتراضي)', 'كبير', 'كبير جدا']),
        'en': ('Text size', ['Small', 'Normal', 'Large', 'Extra large']),
        'fr': ('Taille du texte', ['Petit', 'Normal', 'Grand', 'Très grand']),
        'de': ('Textgröße', ['Klein', 'Normal', 'Groß', 'Sehr groß']),
      };

      for (final entry in expected.entries) {
        final locale = Locale(entry.key);
        await container.read(settingsProvider.notifier).setLocale(locale);
        await container.read(adminSettingsProvider.notifier).setLocale(locale);
        await tester.pumpAndSettle();

        expect(find.text(entry.value.$1), findsOneWidget);
        for (final label in entry.value.$2) {
          expect(
            find.descendant(
              of: find.byKey(const ValueKey('admin_text_scale_picker')),
              matching: find.text(label),
            ),
            findsOneWidget,
            reason: entry.key,
          );
        }
      }

      for (final scale in [0.85, 1.0, 1.15, 1.3]) {
        expect(
          tester
              .getSize(find.byKey(ValueKey('admin_text_scale_$scale')))
              .height,
          56,
        );
      }
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('admin_text_scale_1.0')),
          matching: find.byIcon(Icons.check),
        ),
        findsOneWidget,
      );

      await container
          .read(settingsProvider.notifier)
          .setLocale(const Locale('en'));
      await container
          .read(adminSettingsProvider.notifier)
          .setLocale(const Locale('en'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Large'));
      await tester.tap(find.text('Large'));
      await tester.pumpAndSettle();

      expect(container.read(settingsProvider).textScale, 1.15);
      expect(preferences.getDouble('settings.textScale'), 1.15);
      expect(
        MediaQuery.textScalerOf(tester.element(find.text('Text size')))
            .scale(1),
        1.15,
      );

      final reopened = ProviderContainer(
        overrides: [sharedPreferencesProvider.overrideWithValue(preferences)],
      );
      addTearDown(reopened.dispose);
      expect(reopened.read(settingsProvider).textScale, 1.15);
    },
  );
}
