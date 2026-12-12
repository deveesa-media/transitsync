import 'package:app/core/data/firestore_transit_service.dart';
import 'package:app/core/models/trip.dart';
import 'package:app/core/models/transit_data.dart';
import 'package:app/core/providers/firestore_fares_provider.dart';
import 'package:app/core/providers/journey_planner_provider.dart';
import 'package:app/core/providers/settings_provider.dart';
import 'package:app/core/services/journey_planner.dart';
import 'package:app/core/services/on_device_transit_ai_service.dart';
import 'package:app/core/theme/app_theme.dart';
import 'package:app/core/utils/formatters.dart';
import 'package:app/core/widgets/bordered_card.dart';
import 'package:app/l10n/generated/app_localizations.dart';
import 'package:app/passenger/screens/results_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late JourneyPlanner planner;
  late SharedPreferences preferences;

  List<TransitFare> testFares({
    double? firstClass,
    double? secondClass,
    double? standard,
  }) => [
    if (firstClass != null)
      TransitFare(
        id: 'fare-first',
        fromGovernorateId: 'cairo',
        toGovernorateId: 'cairo',
        fromNameAr: 'القاهرة',
        toNameAr: 'القاهرة',
        mode: 'train',
        grade: 'first',
        price: firstClass,
        fareDate: DateTime(2026),
        sourceUrl: '',
        updatedBy: 'test',
        updatedAt: DateTime(2026),
      ),
    if (secondClass != null)
      TransitFare(
        id: 'fare-second',
        fromGovernorateId: 'cairo',
        toGovernorateId: 'cairo',
        fromNameAr: 'القاهرة',
        toNameAr: 'القاهرة',
        mode: 'train',
        grade: 'second',
        price: secondClass,
        fareDate: DateTime(2026),
        sourceUrl: '',
        updatedBy: 'test',
        updatedAt: DateTime(2026),
      ),
    if (standard != null)
      TransitFare(
        id: 'fare-standard',
        fromGovernorateId: 'cairo',
        toGovernorateId: 'cairo',
        fromNameAr: 'القاهرة',
        toNameAr: 'القاهرة',
        mode: 'train',
        grade: 'standard',
        price: standard,
        fareDate: DateTime(2026),
        sourceUrl: '',
        updatedBy: 'test',
        updatedAt: DateTime(2026),
      ),
  ];

  test('formats journey durations in hours and minutes', () {
    expect(formatDuration(20), '20m');
    expect(formatDuration(65), '1h 5m');
    expect(formatDuration(180), '3h 0m');
  });

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    preferences = await SharedPreferences.getInstance();
    const fareMatrixStationIds = [
      'osm-node-13326436303',
      'osm-n1125997846',
      'fare-via-station',
    ];
    final stationIds = {
      ...fareMatrixStationIds,
      'osm-node-11449530099',
      'osm-node-1091571583',
    };
    final fareMatrix = {
      'station_count': fareMatrixStationIds.length,
      'pair_count': fareMatrixStationIds.length * fareMatrixStationIds.length,
      'stations': [
        for (final id in fareMatrixStationIds)
          {
            'station_id': id,
            'alias_station_ids': <String>[],
            'name_ar': id,
            'name_en': id,
            'lat': 0,
            'lng': 0,
          },
      ],
      'pairs': [
        for (final from in fareMatrixStationIds)
          for (final to in fareMatrixStationIds)
            {
              'from_station_id': from,
              'to_station_id': to,
              'price_first':
                  from == 'osm-node-13326436303' && to == 'fare-via-station'
                  ? 230
                  : null,
              'price_second':
                  from == 'fare-via-station' && to == 'osm-n1125997846'
                  ? 170
                  : null,
              'no_direct_train':
                  from == 'osm-node-13326436303' && to == 'osm-n1125997846',
              'via_station_id':
                  from == 'osm-node-13326436303' && to == 'osm-n1125997846'
                  ? 'fare-via-station'
                  : null,
              'reason': 'No direct train is available.',
            },
      ],
    };
    planner = JourneyPlanner.fromMaster(
      {'enr_fare_matrix': fareMatrix},
      datasetOverride: TransitDataset(
        stations: [
          for (final id in stationIds)
            TransitStation(
              id: id,
              nameAr: id,
              nameEn: id,
              city: 'Cairo',
              governorate: 'cairo',
              country: 'EG',
              lat: null,
              lng: null,
              types: const [TransportType.train],
              source: DataSource.unknown,
            ),
        ],
        lines: const [],
        routes: const [],
      ),
    );
  });

  testWidgets('renders fare guidance using live Firestore fares', (
    tester,
  ) async {
    const query = TripQuery(
      fromId: 'osm-node-13326436303',
      toId: 'osm-n1125997846',
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(preferences),
          passengerTransitFaresProvider.overrideWith(
            (ref) => Stream.value(testFares(firstClass: 230, secondClass: 170)),
          ),
          journeyPlannerProvider.overrideWith((ref) async => planner),
        ],
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const ResultsScreen(query: query),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final l10n = AppLocalizations.of(
      tester.element(find.byType(ResultsScreen)),
    );
    expect(find.text(l10n.journeyNoRoute), findsOneWidget);
    expect(find.text(l10n.journeyFareGuidanceOnly), findsOneWidget);
    expect(find.text('First class: 230 EGP'), findsOneWidget);
    expect(find.text('Second class: 170 EGP'), findsOneWidget);
    expect(find.textContaining(l10n.priceNotAvailable), findsNothing);
    expect(find.text(l10n.journeyFareFirstTotal('230')), findsOneWidget);
    expect(find.text(l10n.journeyFareSecondTotal('170')), findsOneWidget);
    expect(find.byIcon(Icons.directions_bus_outlined), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('shows no-route state for disconnected stations', (tester) async {
    const query = TripQuery(
      fromId: 'osm-node-11449530099',
      toId: 'osm-node-1091571583',
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(preferences),
          journeyPlannerProvider.overrideWith((ref) async => planner),
        ],
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const ResultsScreen(query: query),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final l10n = AppLocalizations.of(
      tester.element(find.byType(ResultsScreen)),
    );
    expect(find.text(l10n.journeyNoRoute), findsOneWidget);
    expect(find.byIcon(Icons.directions_bus_outlined), findsNothing);
    expect(find.byIcon(Icons.subway_outlined), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Alexandria demo journey shows the estimated badge', (
    tester,
  ) async {
    const query = TripQuery(
      fromId: 'station-034',
      toId: 'csv_station_9251c247522faec542cc4ee3206a',
      regionId: 'alexandria',
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [sharedPreferencesProvider.overrideWithValue(preferences)],
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const ResultsScreen(query: query),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final l10n = AppLocalizations.of(
      tester.element(find.byType(ResultsScreen)),
    );
    expect(find.text(l10n.sourcePredicted), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('journey card text stays readable in dark mode', (tester) async {
    const fromId = 'osm-node-11449530099';
    const toId = 'osm-node-1091571583';
    final routePlanner = JourneyPlanner.fromMaster({
      'trips': [
        {
          'from': fromId,
          'to': toId,
          'departure': '09:00',
          'arrival': '09:20',
          'durationMin': 20,
          'source_ref': 'FINAL test trip',
          'trainNumber': 1110,
          'fares': [
            {'price': 15},
          ],
        },
      ],
    }, datasetOverride: planner.dataset);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(preferences),
          passengerTransitFaresProvider.overrideWith(
            (ref) => Stream.value(testFares(standard: 15)),
          ),
          journeyPlannerProvider.overrideWith((ref) async => routePlanner),
        ],
        child: MaterialApp(
          theme: AppTheme.darkTheme,
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const ResultsScreen(
            query: TripQuery(fromId: fromId, toId: toId),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final l10n = AppLocalizations.of(
      tester.element(find.byType(ResultsScreen)),
    );
    expect(find.text('Train 1110'), findsOneWidget);
    expect(find.textContaining('15 ${l10n.currencyEgpShort}'), findsOneWidget);
    expect(find.text('20m'), findsWidgets);

    final journeyLegCard = find
        .ancestor(
          of: find.text('Train 1110'),
          matching: find.byType(BorderedCard),
        )
        .first;
    final cardText = find.descendant(
      of: journeyLegCard,
      matching: find.byType(Text),
    );
    final readableDarkCardColors = {
      AppColors.textOnCardDark,
      AppColors.mutedOnCardDark,
    };
    for (final element in tester.elementList(cardText)) {
      final text = element.widget as Text;
      final color =
          text.style?.color ?? DefaultTextStyle.of(element).style.color;
      expect(readableDarkCardColors, contains(color));
    }

    final resultLabels = [
      find.textContaining('Total price'),
      find.textContaining('Total time'),
      find.textContaining('Leg 1'),
      find.text('osm-node-11449530099 → osm-node-1091571583'),
    ];
    for (final label in resultLabels) {
      expect(label, findsOneWidget);
      final element = tester.element(label);
      final text = tester.widget<Text>(label);
      final color =
          text.style?.color ?? DefaultTextStyle.of(element).style.color;
      expect(readableDarkCardColors, contains(color));
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('renders Pareto options and wraps long result text', (
    tester,
  ) async {
    await preferences.clear();
    tester.view.physicalSize = const Size(320, 5000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    const fromId = 'cairo-result-test';
    const toId = 'minya-result-test';
    final paretoPlanner = JourneyPlanner.fromMaster(
      {
        'journey_routes': [
          for (final (index, duration) in [60, 90, 120, 150, 180].indexed)
            {
              'id': 'route-$index',
              'from_station_id': fromId,
              'to_station_id': toId,
              'mode': switch (index) {
                0 => 'bus_brt',
                4 => 'metro',
                _ => 'train',
              },
              'line': 'Train route with a long descriptive name $index',
              'price_egp': 50 - (index * 10),
              'duration_minutes': duration,
              'first_trip': '08:00',
              'last_trip': '18:00',
              'frequency_minutes': 30,
              'verification_status': 'verified',
              'source_ref': 'test data',
            },
        ],
      },
      datasetOverride: TransitDataset(
        stations: [
          const TransitStation(
            id: fromId,
            nameAr: 'القاهرة محطة الانطلاق الطويلة',
            nameEn: 'Cairo station with a long name',
            city: 'Cairo',
            country: 'EG',
            lat: 30,
            lng: 31,
            types: [TransportType.train],
            source: DataSource.unknown,
          ),
          const TransitStation(
            id: toId,
            nameAr: 'المنيا محطة الوصول الطويلة',
            nameEn: 'Minya station with a long name',
            city: 'Minya',
            country: 'EG',
            lat: 28,
            lng: 30,
            types: [TransportType.train],
            source: DataSource.unknown,
          ),
        ],
        lines: const [],
        routes: const [],
      ),
    );
    final paretoOptions = paretoPlanner.findParetoRoutes(
      const TripQuery(fromId: fromId, toId: toId),
    );
    expect(paretoOptions, hasLength(5));
    expect(
      paretoOptions.map((option) => option.category),
      containsAll([
        JourneyParetoCategory.fastest,
        JourneyParetoCategory.cheapest,
        JourneyParetoCategory.fewestTransfers,
        JourneyParetoCategory.balanced,
      ]),
    );
    await OnDeviceTransitAiService(preferences).recordStartedJourney(
      fromId: fromId,
      toId: toId,
      regionId: null,
      plannedMinutes: 42,
      category: JourneyParetoCategory.cheapest,
      startedAt: DateTime(2026, 1, 1, 12),
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(preferences),
          journeyPlannerProvider.overrideWith((ref) async => paretoPlanner),
        ],
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const ResultsScreen(
            query: TripQuery(
              fromId: fromId,
              toId: toId,
              departMinuteOfDay: 8 * 60,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final cheapestOption = paretoOptions.firstWhere(
      (option) => option.category == JourneyParetoCategory.cheapest,
    );
    final semantics = tester.ensureSemantics();
    expect(
      find.bySemanticsLabel(
        'Route result, Cheapest, ${cheapestOption.plan.totalMinutes} minutes',
      ),
      findsOneWidget,
    );
    semantics.dispose();

    expect(find.text('Fastest'), findsWidgets);
    expect(find.text('Cheapest'), findsWidgets);
    expect(find.text('Fewest transfers'), findsWidgets);
    expect(find.text('Balanced'), findsWidgets);
    expect(find.text('Expected crowding (time-based): Busy'), findsNWidgets(5));
    expect(find.widgetWithText(FilterChip, 'Cheapest'), findsOneWidget);
    expect(find.widgetWithText(FilterChip, 'Fastest'), findsOneWidget);
    expect(find.widgetWithText(FilterChip, 'Greenest'), findsOneWidget);
    final firstResultCard = find.byType(BorderedCard).first;
    expect(
      find.descendant(of: firstResultCard, matching: find.text('Cheapest')),
      findsOneWidget,
    );
    expect(
      find.textContaining('Estimated CO2 saved vs. car'),
      findsNWidgets(5),
    );
    expect(
      find.textContaining('Estimated total CO2 saved vs. car'),
      findsNWidgets(5),
    );
    expect(find.textContaining('Total price:'), findsNWidgets(5));
    expect(find.text('3h 0m'), findsWidgets);
    final l10n = AppLocalizations.of(
      tester.element(find.byType(ResultsScreen)),
    );
    expect(find.text(l10n.resultsPredictedEta('48')), findsNWidgets(5));

    await tester.tap(find.widgetWithText(FilterChip, 'Cheapest'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Total price:'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilterChip, 'Fastest'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Total price:'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilterChip, 'Greenest'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Total price:'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(preferences),
          journeyPlannerProvider.overrideWith((ref) async => paretoPlanner),
        ],
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const ResultsScreen(
            query: TripQuery(
              fromId: fromId,
              toId: toId,
              departMinuteOfDay: 12 * 60,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      find.text('Expected crowding (time-based): Moderate'),
      findsNWidgets(5),
    );
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(preferences),
          journeyPlannerProvider.overrideWith((ref) async => paretoPlanner),
        ],
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          locale: const Locale('ar'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const ResultsScreen(
            query: TripQuery(fromId: fromId, toId: toId),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('الأسرع'), findsWidgets);
    expect(find.text('الأرخص'), findsWidgets);
    expect(find.textContaining('القاهرة محطة الانطلاق الطويلة'), findsWidgets);
    expect(find.text('3h 0m'), findsWidgets);
    expect(tester.takeException(), isNull);
  });
}
