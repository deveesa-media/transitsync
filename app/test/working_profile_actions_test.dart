import 'package:app/core/providers/settings_provider.dart';
import 'package:app/core/providers/transit_data_provider.dart';
import 'package:app/core/providers/transit_providers.dart';
import 'package:app/core/providers/carbon_impact_provider.dart';
import 'package:app/core/models/localized_text.dart';
import 'package:app/core/models/network.dart';
import 'package:app/core/models/transit_data.dart';
import 'package:app/core/services/carbon_impact_service.dart';
import 'package:app/core/theme/app_theme.dart';
import 'package:app/l10n/generated/app_localizations.dart';
import 'package:app/passenger/router.dart';
import 'package:app/passenger/screens/meeting_point_screen.dart';
import 'package:app/passenger/screens/my_impact_screen.dart';
import 'package:app/passenger/screens/map_screen.dart';
import 'package:app/passenger/screens/feedback_screen.dart';
import 'package:app/passenger/screens/onboarding_screen.dart';
import 'package:app/passenger/screens/saved_screen.dart';
import 'package:app/passenger/screens/settings_screen.dart';
import 'package:app/core/widgets/option_tile.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final emptyTransitDataset = TransitDataset(
    stations: const [],
    lines: const [],
    routes: const [],
  );
  List<dynamic> dataOverrides({List<Station> stations = const []}) => [
    stationDatasetProvider.overrideWith((ref) async => emptyTransitDataset),
    transitDatasetProvider.overrideWith((ref) async => emptyTransitDataset),
    localTransitDatasetProvider.overrideWith(
      (ref) async => emptyTransitDataset,
    ),
    stationsProvider.overrideWith((ref) async => stations),
  ];

  testWidgets('meeting point and impact actions open and respond', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({'isOnboardingDone_v2': true});
    final preferences = await SharedPreferences.getInstance();
    const maghagha = Station(
      id: 'maghagha',
      name: LocalizedText({'ar': 'مغاغة', 'en': 'Maghagha'}),
      governorateId: 'minya',
      latitude: 28.64,
      longitude: 30.84,
      source: DataSource.official,
    );
    final container = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(preferences),
        ...dataOverrides(stations: const [maghagha]),
        personalCarbonImpactProvider.overrideWith(
          (ref) async => const GreenImpactSummary(
            journeyCount: 1,
            moneySavedEgp: 30,
            co2SavedKg: 1.2,
            distanceKm: 10,
            durationMinutes: 45,
          ),
        ),
      ],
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

    await tester.tap(find.text('مغاغة'));
    await tester.pump();
    await tester.tap(find.text('مشاركة الموقع'));
    await tester.pump();
    expect(find.text('تم نسخ رابط نقطة التقابل.'), findsOneWidget);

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
    final l10n = AppLocalizations.of(
      tester.element(find.byType(MyImpactScreen)),
    );
    expect(find.text(l10n.carbonMoneySaved('٣٠٫٠٠')), findsOneWidget);
    expect(find.text(l10n.carbonCo2Saved('١٫٢٠')), findsOneWidget);
    expect(find.text(l10n.carbonJourneyCount('١')), findsOneWidget);
    expect(find.text(l10n.carbonDistanceTotal('١٠٫٠')), findsOneWidget);
    expect(find.text(l10n.carbonTripDuration('٤٥')), findsOneWidget);

    await tester.ensureVisible(find.text(l10n.carbonShareAction));
    await tester.tap(find.text(l10n.carbonShareAction));
    await tester.pump();
    expect(tester.takeException(), isNull);
  });

  testWidgets('saved profile action opens a populated saved screen', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({'isOnboardingDone_v2': true});
    final preferences = await SharedPreferences.getInstance();
    final container = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(preferences),
        ...dataOverrides(),
      ],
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
    final savedL10n = AppLocalizations.of(
      tester.element(find.byType(SavedScreen)),
    );
    expect(find.text(savedL10n.savedExampleStationMaghagheh), findsWidgets);
    expect(find.text(savedL10n.savedExampleLineOne), findsOneWidget);
    expect(find.text(savedL10n.savedExampleLineRoute), findsOneWidget);
    expect(find.text(savedL10n.favoritesTitle), findsOneWidget);
    expect(find.textContaining('Page Not Found'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('settings options are fixed-size and do not animate', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({'isOnboardingDone_v2': true});
    final preferences = await SharedPreferences.getInstance();
    final container = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(preferences),
        ...dataOverrides(),
      ],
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
    SharedPreferences.setMockInitialValues({'isOnboardingDone_v2': true});
    final preferences = await SharedPreferences.getInstance();
    final container = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(preferences),
        ...dataOverrides(),
      ],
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
    SharedPreferences.setMockInitialValues({'isOnboardingDone_v2': true});
    final preferences = await SharedPreferences.getInstance();
    final container = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(preferences),
        ...dataOverrides(),
      ],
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

  testWidgets('first launch routes to onboarding despite restored old flags', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      'hasSeenOnboarding': true,
      'settings.onboardingDone': true,
      'settings.locale': 'en',
    });
    final preferences = await SharedPreferences.getInstance();
    final container = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(preferences),
        ...dataOverrides(),
      ],
    );
    addTearDown(container.dispose);
    final router = container.read(passengerRouterProvider);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(
          theme: AppTheme.lightTheme,
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: router,
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 600));

    expect(find.byType(OnboardingScreen), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'debug reset clears onboarding and locale then shows onboarding',
    (tester) async {
      SharedPreferences.setMockInitialValues({
        'isOnboardingDone_v2': true,
        'settings.locale': 'en',
        'settings.textScale': 1.15,
      });
      final preferences = await SharedPreferences.getInstance();
      final container = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(preferences),
          ...dataOverrides(),
        ],
      );
      addTearDown(container.dispose);
      final router = container.read(passengerRouterProvider)..go('/settings');

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp.router(
            theme: AppTheme.lightTheme,
            locale: const Locale('en'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            routerConfig: router,
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 600));

      final resetButton = find.byKey(
        const ValueKey('debug-reset-onboarding-logs'),
      );
      await tester.ensureVisible(resetButton);
      await tester.tap(resetButton);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));

      expect(find.byType(OnboardingScreen), findsOneWidget);
      expect(preferences.getBool('isOnboardingDone_v2'), isNull);
      expect(preferences.getString('settings.locale'), isNull);
      expect(preferences.getDouble('settings.textScale'), 1.15);
      expect(tester.takeException(), isNull);
    },
  );
}
