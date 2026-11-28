import 'package:app/core/providers/settings_provider.dart';
import 'package:app/core/theme/app_theme.dart';
import 'package:app/l10n/generated/app_localizations.dart';
import 'package:app/passenger/router.dart';
import 'package:app/passenger/screens/meeting_point_screen.dart';
import 'package:app/passenger/screens/my_impact_screen.dart';
import 'package:app/passenger/screens/map_screen.dart';
import 'package:app/passenger/screens/feedback_screen.dart';
import 'package:app/passenger/screens/saved_screen.dart';
import 'package:app/passenger/screens/settings_screen.dart';
import 'package:app/core/widgets/option_tile.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('meeting point and impact actions open and respond', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({'hasSeenOnboarding': true});
    final preferences = await SharedPreferences.getInstance();
    final container = ProviderContainer(
      overrides: [sharedPreferencesProvider.overrideWithValue(preferences)],
    );
    addTearDown(container.dispose);
    final router = container.read(passengerRouterProvider);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(
          theme: AppTheme.lightTheme,
          locale: const Locale('ar'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: router,
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 600));

    await tester.ensureVisible(
      find.byKey(const ValueKey('home-meeting-point')),
    );
    expect(find.byKey(const ValueKey('home-meeting-point')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('home-meeting-point')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(tester.takeException(), isNull);
    expect(find.byType(MeetingPointScreen), findsOneWidget);
    expect(find.text('اختر نقطة التقابل'), findsOneWidget);

    await tester.tap(find.text('محطة مغاغة - Maghagheh Station'));
    await tester.pump();
    await tester.tap(find.text('مشاركة الموقع / Share Location'));
    await tester.pump();
    expect(find.text('تم نسخ رابط نقطة التقابل'), findsOneWidget);

    ScaffoldMessenger.of(tester.element(find.byType(MeetingPointScreen)))
        .clearSnackBars();
    await tester.pump();
    Navigator.of(tester.element(find.byType(MeetingPointScreen))).pop();
    await tester.pump(const Duration(milliseconds: 500));
    await tester.ensureVisible(find.byKey(const ValueKey('home-my-impact')));
    await tester.tap(find.byKey(const ValueKey('home-my-impact')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byType(MyImpactScreen), findsOneWidget);
    expect(find.text('12.5 kg'), findsOneWidget);
    expect(find.text('آخر رحلاتك الموفرة'), findsOneWidget);

    await tester.ensureVisible(find.text('شارك تأثيرك'));
    await tester.tap(find.text('شارك تأثيرك'));
    await tester.pump();
    expect(find.text('تم نسخ تأثيرك الأخضر'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('saved profile action opens a populated saved screen', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({'hasSeenOnboarding': true});
    final preferences = await SharedPreferences.getInstance();
    final container = ProviderContainer(
      overrides: [sharedPreferencesProvider.overrideWithValue(preferences)],
    );
    addTearDown(container.dispose);
    final router = container.read(passengerRouterProvider);
    router.go('/settings');

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(
          theme: AppTheme.lightTheme,
          locale: const Locale('ar'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: router,
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 600));

    final l10n = AppLocalizations.of(
      tester.element(find.byType(SettingsScreen)),
    );
    final savedAction = find.descendant(
      of: find.byType(SettingsScreen),
      matching: find.text(l10n.savedItemsTitle),
    );
    await tester.ensureVisible(savedAction);
    await tester.tap(savedAction);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));

    expect(find.byType(SavedScreen), findsOneWidget);
    expect(find.text('محطة مغاغة'), findsOneWidget);
    expect(find.text('Line 1'), findsOneWidget);
    expect(find.text('Dahlaou - New Market'), findsOneWidget);
    expect(find.text('الخطوط المفضلة'), findsOneWidget);
    expect(find.textContaining('Page Not Found'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('settings options are fixed-size and do not animate', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({'hasSeenOnboarding': true});
    final preferences = await SharedPreferences.getInstance();
    final container = ProviderContainer(
      overrides: [sharedPreferencesProvider.overrideWithValue(preferences)],
    );
    addTearDown(container.dispose);
    final router = container.read(passengerRouterProvider);
    router.go('/settings');

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(
          theme: AppTheme.lightTheme,
          locale: const Locale('ar'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: router,
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 600));

    final settings = find.byType(SettingsScreen);
    final optionTiles = find.descendant(
      of: settings,
      matching: find.byType(OptionTile),
    );
    expect(optionTiles, findsWidgets);
    for (final tile in tester.widgetList<OptionTile>(optionTiles)) {
      final row = find.descendant(
        of: find.byWidget(tile),
        matching: find.byWidgetPredicate(
          (widget) => widget is SizedBox && widget.height == 56,
        ),
      );
      expect(row, findsOneWidget);
      expect(
        find.descendant(
          of: find.byWidget(tile),
          matching: find.byType(ScaleTransition),
        ),
        findsNothing,
      );
      final title = tester.widget<Text>(
        find
            .descendant(of: find.byWidget(tile), matching: find.byType(Text))
            .first,
      );
      expect(title.style?.fontSize, 16);
    }
    expect(
      find.descendant(of: settings, matching: find.byType(Hero)),
      findsNothing,
    );
    expect(
      find.descendant(of: settings, matching: find.byType(AnimatedContainer)),
      findsNothing,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('Explore Map button opens the map screen', (tester) async {
    SharedPreferences.setMockInitialValues({'hasSeenOnboarding': true});
    final preferences = await SharedPreferences.getInstance();
    final container = ProviderContainer(
      overrides: [sharedPreferencesProvider.overrideWithValue(preferences)],
    );
    addTearDown(container.dispose);
    final router = container.read(passengerRouterProvider);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(
          theme: AppTheme.lightTheme,
          locale: const Locale('ar'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: router,
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 600));
    final exploreMap = find.byKey(const ValueKey('home-explore-map'));
    await tester.ensureVisible(exploreMap);
    await tester.tap(exploreMap);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));

    expect(find.byType(MapScreen), findsOneWidget);
    expect(find.textContaining('Page Not Found'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Rate Trip button opens the feedback screen', (tester) async {
    SharedPreferences.setMockInitialValues({'hasSeenOnboarding': true});
    final preferences = await SharedPreferences.getInstance();
    final container = ProviderContainer(
      overrides: [sharedPreferencesProvider.overrideWithValue(preferences)],
    );
    addTearDown(container.dispose);
    final router = container.read(passengerRouterProvider);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(
          theme: AppTheme.lightTheme,
          locale: const Locale('ar'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: router,
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 600));

    final rateTrip = find.byKey(const ValueKey('home-rate-trip'));
    await tester.ensureVisible(rateTrip);
    await tester.tap(rateTrip);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));

    expect(find.byType(FeedbackScreen), findsOneWidget);
    expect(find.textContaining('Page Not Found'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
