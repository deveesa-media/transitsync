import 'package:app/core/models/enums.dart';
import 'package:app/core/models/localized_text.dart';
import 'package:app/core/models/trip.dart';
import 'package:app/core/providers/settings_provider.dart';
import 'package:app/core/services/carbon_impact_service.dart';
import 'package:app/core/theme/app_theme.dart';
import 'package:app/l10n/generated/app_localizations.dart';
import 'package:app/passenger/screens/my_impact_screen.dart';
import 'package:app/passenger/widgets/carbon_impact_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _completedTrip = Trip(
  id: 'trip-1',
  departureMinuteOfDay: 480,
  totalMinutes: 45,
  waitMinutes: 0,
  transfers: 0,
  crowd: CrowdLevel.low,
  crowdSource: CrowdSource.predicted,
  isLive: false,
  legs: [
    TripLeg(
      mode: TransitMode.train,
      lineCode: 'L1',
      from: LocalizedText({'ar': 'بداية', 'en': 'Start'}),
      to: LocalizedText({'ar': 'نهاية', 'en': 'End'}),
      minutes: 45,
    ),
  ],
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('records entered actual values and shows calculated impact', (
    tester,
  ) async {
    final preferences = await SharedPreferences.getInstance();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [sharedPreferencesProvider.overrideWithValue(preferences)],
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          locale: const Locale('ar'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const Scaffold(
            body: SingleChildScrollView(
              child: CarbonImpactCard(trip: _completedTrip),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final l10n = AppLocalizations.of(
      tester.element(find.byType(CarbonImpactCard)),
    );
    expect(find.text(l10n.carbonActualValuesHint), findsOneWidget);
    expect(
      find.byKey(const ValueKey<String>('carbon_complete_trip')),
      findsOneWidget,
    );
    expect(find.textContaining('0.12'), findsNothing);
    expect(find.textContaining('1.34'), findsNothing);

    await tester.tap(
      find.byKey(const ValueKey<String>('carbon_complete_trip')),
    );
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey<String>('carbon_actual_distance')),
      '10',
    );
    await tester.enterText(
      find.byKey(const ValueKey<String>('carbon_actual_duration')),
      '35',
    );
    await tester.enterText(
      find.byKey(const ValueKey<String>('carbon_ticket_fare')),
      '10',
    );
    await tester.enterText(
      find.byKey(const ValueKey<String>('carbon_alternative_fare')),
      '45',
    );
    await tester.tap(
      find.byKey(const ValueKey<String>('carbon_save_completed_trip')),
    );
    await tester.pumpAndSettle();

    expect(find.text(l10n.carbonMoneySaved('٣٥٫٠٠')), findsOneWidget);
    expect(find.text(l10n.carbonCo2Saved('١٫٣٤')), findsOneWidget);
    expect(find.text(l10n.carbonDistanceTotal('١٠٫٠')), findsOneWidget);
    expect(find.text(l10n.carbonTripDuration('٣٥')), findsOneWidget);
    expect(CarbonImpactService(preferences).load().single.ticketFareEgp, 10);
  });

  testWidgets('shows a clean empty state before any trip is recorded', (
    tester,
  ) async {
    final preferences = await SharedPreferences.getInstance();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [sharedPreferencesProvider.overrideWithValue(preferences)],
        child: MaterialApp(
          theme: AppTheme.darkTheme,
          locale: const Locale('ar'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const MyImpactScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final l10n = AppLocalizations.of(
      tester.element(find.byType(MyImpactScreen)),
    );
    expect(find.text(l10n.carbonImpactEmpty), findsOneWidget);
    final readableColors = {
      AppColors.textOnCardDark,
      AppColors.mutedOnCardDark,
    };
    for (final text in [
      l10n.carbonImpactEmpty,
      l10n.carbonImpactEmptyExplainer,
      l10n.carbonJourneyCount('0'),
      l10n.carbonDistanceTotal('0'),
      l10n.carbonMoneySaved('0'),
    ]) {
      final finder = find.text(text);
      expect(finder, findsOneWidget);
      final element = tester.element(finder);
      final widget = tester.widget<Text>(finder);
      final color =
          widget.style?.color ?? DefaultTextStyle.of(element).style.color;
      expect(readableColors, contains(color));
    }
    expect(find.textContaining('0.0'), findsNothing);
    expect(find.textContaining('0.12'), findsNothing);
  });
}
