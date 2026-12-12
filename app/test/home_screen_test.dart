import 'dart:async';
import 'dart:io';

import 'package:app/core/models/transport_mode_settings.dart';
import 'package:app/core/models/transit_data.dart';
import 'package:app/core/models/local_transit_data.dart';
import 'package:app/core/models/localized_text.dart';
import 'package:app/core/models/network.dart';
import 'package:app/core/providers/local_transit_provider.dart';
import 'package:app/core/providers/nearby_stations_provider.dart';
import 'package:app/core/providers/settings_provider.dart';
import 'package:app/core/providers/transit_data_provider.dart';
import 'package:app/core/providers/transport_mode_settings_provider.dart';
import 'package:app/core/providers/transit_providers.dart';
import 'package:app/core/services/api_service.dart';
import 'package:app/core/theme/app_theme.dart';
import 'package:app/core/widgets/bordered_card.dart';
import 'package:app/l10n/generated/app_localizations.dart';
import 'package:app/passenger/screens/home_screen.dart';
import 'package:app/passenger/widgets/station_picker_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

Color? _cardBackground(WidgetTester tester, Finder card) {
  final decoration = tester.widget<DecoratedBox>(
    find.descendant(of: card, matching: find.byType(DecoratedBox)).first,
  );
  return (decoration.decoration as BoxDecoration).color;
}

Color? _firstTextColor(WidgetTester tester, Finder card) {
  final text = tester.widget<Text>(
    find.descendant(of: card, matching: find.byType(Text)).first,
  );
  return text.style?.color;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late TransitDataset routesDataset;
  late TransitDataset homeDataset;

  setUpAll(() {
    routesDataset = parseTransitDataset(
      File('assets/data/egypt_transit_FINAL.json').readAsStringSync(),
    );
    homeDataset = routesDataset;
  });

  testWidgets('Home starts without a top banner', (tester) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(preferences),
          transitDatasetProvider.overrideWith((ref) async => routesDataset),
          localTransitDatasetProvider.overrideWith((ref) async => homeDataset),
        ],
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const HomeScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final l10n = AppLocalizations.of(tester.element(find.byType(HomeScreen)));
    final semantics = tester.ensureSemantics();
    expect(find.bySemanticsLabel(l10n.navigationHome), findsWidgets);
    expect(find.bySemanticsLabel(l10n.searchTrips), findsOneWidget);
    semantics.dispose();
    expect(
      Theme.of(tester.element(find.byType(HomeScreen))).scaffoldBackgroundColor,
      AppColors.background,
    );
    expect(
      tester.widget<Scaffold>(find.byType(Scaffold).first).backgroundColor,
      isNull,
    );
    expect(find.byType(AppBar), findsNothing);
    expect(find.text('TransitSync'), findsNothing);
    expect(
      find.byKey(const ValueKey<String>('logo-mark-circle')),
      findsNothing,
    );
  });

  testWidgets('Home search action is labeled and tappable for screen readers', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(preferences),
          transitDatasetProvider.overrideWith((ref) async => routesDataset),
          localTransitDatasetProvider.overrideWith((ref) async => homeDataset),
        ],
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const HomeScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final l10n = AppLocalizations.of(tester.element(find.byType(HomeScreen)));
    final semantics = tester.ensureSemantics();
    final searchAction = find.bySemanticsLabel(l10n.searchTrips);
    expect(searchAction, findsOneWidget);
    expect(
      tester
          .getSemantics(searchAction)
          .getSemanticsData()
          .hasAction(SemanticsAction.tap),
      isTrue,
    );
    semantics.dispose();
  });

  testWidgets('Home metadata and station count stay in the viewport', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(preferences),
          transitDatasetProvider.overrideWith((ref) async => routesDataset),
          localTransitDatasetProvider.overrideWith((ref) async => homeDataset),
          homeNearestStationsProvider.overrideWith(
            (ref) async => homeDataset.stations.take(5).toList(),
          ),
          passengerTransportModeSettingsProvider.overrideWith(
            (ref) => Stream.value([
              TransportModeSettings(
                transportType: TransportType.train,
                priceEgp: 15,
                lastUpdated: DateTime(2026, 12, 3),
              ),
            ]),
          ),
        ],
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          locale: const Locale('ar'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const HomeScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final l10n = AppLocalizations.of(tester.element(find.byType(HomeScreen)));
    final semantics = tester.ensureSemantics();
    expect(find.bySemanticsLabel(l10n.navigationHome), findsWidgets);
    semantics.dispose();
    final stationCount = find.byKey(
      const ValueKey<String>('home-final-station-count'),
    );
    final lastUpdated = find.text(l10n.transportLastUpdated('٣ ديسمبر ٢٠٢٦'));
    final pricesUpdated = find.text(
      l10n.transportPricesUpdated('٣ ديسمبر ٢٠٢٦'),
    );
    final stationCards = find.byWidgetPredicate(
      (widget) =>
          widget.key is ValueKey<String> &&
          (widget.key! as ValueKey<String>).value.startsWith('home-nearest-'),
    );
    final tramFilter = find.byKey(
      const ValueKey<String>('home-mode-filter-tram'),
    );
    await tester.ensureVisible(tramFilter);
    await tester.tap(tramFilter);
    await tester.pumpAndSettle();
    expect(stationCards, findsNothing);

    final trainFilter = find.byKey(
      const ValueKey<String>('home-mode-filter-train'),
    );
    await tester.ensureVisible(trainFilter);
    await tester.tap(trainFilter);
    await tester.pumpAndSettle();
    expect(stationCards, findsNWidgets(5));

    await tester.ensureVisible(pricesUpdated);

    final screenWidth =
        tester.view.physicalSize.width / tester.view.devicePixelRatio;
    for (final finder in [stationCount, lastUpdated, pricesUpdated]) {
      final rect = tester.getRect(finder);
      expect(rect.left, greaterThanOrEqualTo(0));
      expect(rect.right, lessThanOrEqualTo(screenWidth));
      expect(rect.height, greaterThan(0));
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('Home renders line cards and five stations from local data', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(preferences),
          transitDatasetProvider.overrideWith((ref) async => routesDataset),
          localTransitDatasetProvider.overrideWith((ref) async => homeDataset),
          homeNearestStationsProvider.overrideWith(
            (ref) async => homeDataset.stations.take(5).toList(),
          ),
          passengerTransportModeSettingsProvider.overrideWith(
            (ref) => Stream.value([
              TransportModeSettings(
                transportType: TransportType.train,
                priceEgp: 15,
                lastUpdated: DateTime(2026, 12, 3),
              ),
            ]),
          ),
        ],
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          locale: const Locale('ar'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const HomeScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final l10n = AppLocalizations.of(tester.element(find.byType(HomeScreen)));
    expect(find.text(l10n.homeDelayCarbonEstimate), findsNothing);
    expect(find.text(l10n.homeDelayScenarioTitle), findsNothing);
    expect(find.text(l10n.homeCarbonEstimateTitle), findsNothing);
    expect(find.text(l10n.homeOsmCoverageTitle), findsNothing);
    expect(find.byType(AppBar), findsNothing);
    expect(find.text('TransitSync'), findsNothing);
    expect(
      find.byKey(const ValueKey<String>('home-operational-pressure')),
      findsOneWidget,
    );
    expect(find.text('خطوطك'), findsOneWidget);
    expect(find.text('أقرب محطة ليك'), findsOneWidget);
    expect(
      find.text(
        AppLocalizations.of(tester.element(find.byType(HomeScreen)))
            .mapStationCount(415),
      ),
      findsOneWidget,
    );
    final routeCards = find.byWidgetPredicate(
      (widget) =>
          widget.key is ValueKey<String> &&
          (widget.key! as ValueKey<String>).value.startsWith('home-line-'),
    );
    expect(
      routeCards,
      findsNWidgets(
        homeDataset.lines.where((line) => line.stationIds.length >= 2).length,
      ),
    );
    expect(tester.getSize(routeCards.first).height, 56);
    expect(
      find.descendant(
        of: routeCards.first,
        matching: find.byIcon(Icons.radio_button_off),
      ),
      findsOneWidget,
    );
    expect(_cardBackground(tester, routeCards.first), AppColors.card);
    expect(_firstTextColor(tester, routeCards.first), AppColors.textOnCard);
    final stationRows = find.byWidgetPredicate(
      (widget) =>
          widget.key is ValueKey<String> &&
          (widget.key! as ValueKey<String>).value.startsWith('home-nearest-'),
    );
    expect(stationRows, findsNWidgets(5));
    expect(tester.getSize(stationRows.first).height, 66);
    expect(_cardBackground(tester, stationRows.first), AppColors.card);
    expect(_firstTextColor(tester, stationRows.first), AppColors.textOnCard);
    expect(find.text('مغاغة'), findsNothing);
    expect(tester.takeException(), isNull);
    for (final mode in [
      'train',
      'metro',
      'brt',
      'monorail',
      'electricTrain',
      'tram',
    ]) {
      expect(
        find.byKey(ValueKey<String>('home-mode-filter-$mode')),
        findsOneWidget,
      );
    }

    final tramFilter = find.byKey(
      const ValueKey<String>('home-mode-filter-tram'),
    );
    await tester.ensureVisible(tramFilter);
    await tester.tap(tramFilter);
    await tester.pumpAndSettle();
    expect(stationRows, findsNothing);

    final trainFilter = find.byKey(
      const ValueKey<String>('home-mode-filter-train'),
    );
    await tester.ensureVisible(trainFilter);
    await tester.tap(trainFilter);
    await tester.pumpAndSettle();
    expect(stationRows, findsNWidgets(5));
    expect(find.text('آخر تحديث: ٣ ديسمبر ٢٠٢٦'), findsOneWidget);
    expect(find.text('الأسعار محدثة بتاريخ ٣ ديسمبر ٢٠٢٦'), findsOneWidget);
    expect(find.textContaining('١٥'), findsWidgets);
    final screenWidth =
        tester.view.physicalSize.width / tester.view.devicePixelRatio;
    for (final label in [
      find.byKey(const ValueKey<String>('home-final-station-count')),
      find.text('آخر تحديث: ٣ ديسمبر ٢٠٢٦'),
      find.text('الأسعار محدثة بتاريخ ٣ ديسمبر ٢٠٢٦'),
    ]) {
      final rect = tester.getRect(label);
      expect(rect.left, greaterThanOrEqualTo(0));
      expect(rect.right, lessThanOrEqualTo(screenWidth));
      expect(rect.height, greaterThan(0));
    }

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(preferences),
          transitDatasetProvider.overrideWith((ref) async => routesDataset),
          localTransitDatasetProvider.overrideWith((ref) async => homeDataset),
          homeNearestStationsProvider.overrideWith(
            (ref) async => homeDataset.stations.take(5).toList(),
          ),
          passengerTransportModeSettingsProvider.overrideWith(
            (ref) => Stream.value([
              TransportModeSettings(
                transportType: TransportType.train,
                priceEgp: 15,
                lastUpdated: DateTime(2026, 12, 3),
              ),
            ]),
          ),
        ],
        child: MaterialApp(
          theme: AppTheme.darkTheme,
          locale: const Locale('ar'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const HomeScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      tester.widget<Scaffold>(find.byType(Scaffold).first).backgroundColor,
      AppColors.scaffoldDark,
    );
    expect(
      tester
          .widget<Text>(find.byKey(const ValueKey('home-final-station-count')))
          .style
          ?.color,
      AppColors.mutedOnScaffoldDark,
    );
    final darkRouteCard = find.byWidgetPredicate(
      (widget) =>
          widget.key is ValueKey<String> &&
          (widget.key! as ValueKey<String>).value.startsWith('home-line-'),
    );
    final darkStationCard = find.byWidgetPredicate(
      (widget) =>
          widget.key is ValueKey<String> &&
          (widget.key! as ValueKey<String>).value.startsWith('home-nearest-'),
    );
    expect(_cardBackground(tester, darkRouteCard), AppColors.cardDark);
    expect(_cardBackground(tester, darkStationCard), AppColors.cardDark);
    expect(_firstTextColor(tester, darkRouteCard), AppColors.textOnCardDark);
    expect(_firstTextColor(tester, darkStationCard), AppColors.textOnCardDark);
  });

  testWidgets('Home cards update immediately with the selected language', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    final container = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(preferences),
        transitDatasetProvider.overrideWith((ref) async => routesDataset),
        localTransitDatasetProvider.overrideWith((ref) async => homeDataset),
        homeNearestStationsProvider.overrideWith(
          (ref) async => homeDataset.stations.take(5).toList(),
        ),
      ],
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: Consumer(
          builder: (context, ref, _) => MaterialApp(
            theme: AppTheme.lightTheme,
            locale: ref.watch(settingsProvider).locale,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const HomeScreen(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await container
        .read(settingsProvider.notifier)
        .setLocale(const Locale('en'));
    await tester.pumpAndSettle();
    var l10n = AppLocalizations.of(tester.element(find.byType(HomeScreen)));
    final englishLinesTitle = l10n.homeLinesTitle;
    final homeLineCards = find.byWidgetPredicate(
      (widget) =>
          widget.key is ValueKey<String> &&
          (widget.key! as ValueKey<String>).value.startsWith('home-line-'),
    );
    final lineRadio = tester.widget<Icon>(
      find
          .descendant(
            of: homeLineCards.first,
            matching: find.byIcon(Icons.radio_button_off),
          )
          .first,
    );
    expect(lineRadio.size, 20);
    expect(
      lineRadio.color,
      Theme.of(tester.element(homeLineCards.first))
          .colorScheme
          .onSurfaceVariant,
    );
    for (final line in routesDataset.lines.take(2)) {
      expect(find.text(l10n.trainNumberLabel(line.code ?? '')), findsWidgets);
    }
    expect(find.text(l10n.homeFromPrompt), findsOneWidget);
    expect(find.text(l10n.homeToPrompt), findsOneWidget);
    expect(find.text(l10n.homeNearestTitle), findsWidgets);

    await container
        .read(settingsProvider.notifier)
        .setLocale(const Locale('ar'));
    await tester.pumpAndSettle();

    l10n = AppLocalizations.of(tester.element(find.byType(HomeScreen)));
    final arabicL10n = l10n;
    for (final line in routesDataset.lines.take(2)) {
      expect(find.text(l10n.trainNumberLabel(line.code ?? '')), findsWidgets);
    }
    expect(find.text(l10n.homeFromPrompt), findsOneWidget);
    expect(find.text(l10n.homeToPrompt), findsOneWidget);
    expect(find.text(l10n.homeNearestTitle), findsWidgets);
    expect(
      Directionality.of(tester.element(find.text(arabicL10n.homeLinesTitle))),
      TextDirection.rtl,
    );
    for (final languageCode in ['fr', 'de']) {
      await container
          .read(settingsProvider.notifier)
          .setLocale(Locale(languageCode));
      await tester.pumpAndSettle();

      l10n = AppLocalizations.of(tester.element(find.byType(HomeScreen)));
      for (final line in routesDataset.lines.take(2)) {
        expect(find.text(l10n.trainNumberLabel(line.code ?? '')), findsWidgets);
      }
      expect(find.text(englishLinesTitle), findsNothing);
      expect(
        Directionality.of(tester.element(find.byType(HomeScreen))),
        TextDirection.ltr,
      );
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('station picker filters by governorate and search', (
    tester,
  ) async {
    const stations = [
      Station(
        id: 'minya-samalut',
        name: LocalizedText({'ar': 'سمالوط', 'en': 'Samalut'}),
        governorateId: 'minya',
        city: 'سمالوط',
        region: 'إقليم شمال الصعيد',
        metroLines: ['الخط الأول'],
      ),
      Station(
        id: 'aswan-daraw',
        name: LocalizedText({'ar': 'دراو', 'en': 'Daraw'}),
        governorateId: 'aswan',
        city: 'دراو',
        region: 'إقليم جنوب الصعيد والبحر الأحمر',
      ),
      Station(
        id: 'unknown-location',
        name: LocalizedText({'ar': 'محطة غير محددة', 'en': 'Unmapped'}),
        governorateId: '',
      ),
    ];

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          passengerFinalStationsProvider.overrideWith(
            (ref) => Stream.value(stations),
          ),
        ],
        child: const MaterialApp(
          locale: Locale('ar'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(body: StationPickerSheet()),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final l10n = AppLocalizations.of(
      tester.element(find.byType(StationPickerSheet)),
    );
    expect(find.text(l10n.stationPickerFoundCount('٣')), findsNothing);
    expect(find.text('دراو'), findsOneWidget);

    await tester.tap(
      find.byKey(const ValueKey<String>('station_governorate_filter')),
    );
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('المنيا'),
      160,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(find.text('المنيا').last);
    await tester.pumpAndSettle();
    expect(find.text('دراو'), findsNothing);
    expect(find.text('سمالوط'), findsOneWidget);
    expect(
      find.byKey(const ValueKey<String>('station_region_filter')),
      findsNothing,
    );
    expect(
      find.byKey(const ValueKey<String>('station_city_filter')),
      findsNothing,
    );
    await tester.enterText(find.byType(TextField).first, 'سمالوط');
    await tester.pumpAndSettle();
    expect(find.text('دراو'), findsNothing);
    expect(find.text('سمالوط'), findsNWidgets(2));
    expect(tester.takeException(), isNull);
  });

  testWidgets('Home shows an empty state when local data is empty', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    final emptyDataset = TransitDataset(
      meta: routesDataset.meta,
      stations: const [],
      lines: const [],
      routes: const [],
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(preferences),
          transitDatasetProvider.overrideWith((ref) async => routesDataset),
          localTransitDatasetProvider.overrideWith((ref) async => emptyDataset),
          homeNearestStationsProvider.overrideWith((ref) async => const []),
        ],
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          locale: const Locale('ar'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const HomeScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final localizations = AppLocalizations.of(
      tester.element(find.byType(HomeScreen)),
    );
    expect(find.text(localizations.homeNoLinesAvailable), findsOneWidget);
    expect(find.byType(AppBar), findsNothing);
    expect(find.text('TransitSync'), findsNothing);
    expect(
      find.byKey(const ValueKey('home-lines-empty-action')),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('recent trips render while the remote dataset is still loading', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    final pendingDataset = Completer<TransitDataset>();
    final recentTrip = RecentTrip(
      fromId: 'maghagha',
      toId: 'cairo',
      fromName: 'مغاغة',
      toName: 'القاهرة',
      usedAt: DateTime(2026, 11, 26),
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(preferences),
          transitDatasetProvider.overrideWith((ref) => pendingDataset.future),
          localTransitDatasetProvider.overrideWith((ref) async => homeDataset),
          homeNearestStationsProvider.overrideWith((ref) async => const []),
          recentTripsProvider.overrideWith(
            () => _StaticRecentTripsNotifier([recentTrip]),
          ),
        ],
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          locale: const Locale('ar'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const HomeScreen(),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('مغاغة → القاهرة'), findsOneWidget);
    final loadingLabel = AppLocalizations.of(
      tester.element(find.byType(HomeScreen)),
    ).loading;
    expect(find.text(loadingLabel), findsNothing);
    expect(tester.takeException(), isNull);

    pendingDataset.complete(routesDataset);
    await tester.pump();
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('Home shows loading state while local transit data loads', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    final pendingData = Completer<TransitDataset>();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(preferences),
          transitDatasetProvider.overrideWith((ref) async => routesDataset),
          localTransitDatasetProvider.overrideWith((ref) => pendingData.future),
        ],
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          locale: const Locale('ar'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const HomeScreen(),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('شرا الخيمة - العطيب'), findsNothing);
    expect(find.text('دحلاو - السوق الجديد'), findsNothing);
    expect(find.byType(CircularProgressIndicator), findsWidgets);
    pendingData.complete(homeDataset);
    await tester.pump();
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('Home line data failure displays a working retry action', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    var loadAttempts = 0;

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(preferences),
          transitDatasetProvider.overrideWith((ref) async => routesDataset),
          localTransitDatasetProvider.overrideWith((ref) async {
            loadAttempts++;
            throw StateError('Transit data unavailable');
          }),
          homeNearestStationsProvider.overrideWith((ref) async => const []),
        ],
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          locale: const Locale('ar'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const HomeScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final retry = find.byKey(const ValueKey('home-lines-empty-action'));
    expect(retry, findsOneWidget);
    expect(loadAttempts, 1);
    await tester.tap(retry);
    await tester.pumpAndSettle();

    expect(loadAttempts, 2);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Home shows one padded operational pressure card', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    const nearestStation = TransitStation(
      id: 'nearest-metro',
      nameAr: 'الشهداء',
      nameEn: 'Shuhada',
      city: 'Cairo',
      country: 'EG',
      lat: 30.05,
      lng: 31.25,
      types: [TransportType.metro],
      source: DataSource.openData,
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(preferences),
          transitDatasetProvider.overrideWith((ref) async => routesDataset),
          localTransitDatasetProvider.overrideWith((ref) async => homeDataset),
          homeNearestStationsProvider.overrideWith(
            (ref) async => const [nearestStation],
          ),
        ],
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          locale: const Locale('ar'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const HomeScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final pressureCard = find.byKey(
      const ValueKey<String>('home-operational-pressure'),
    );
    expect(pressureCard, findsOneWidget);
    final card = tester.widget<BorderedCard>(
      find.descendant(of: pressureCard, matching: find.byType(BorderedCard)),
    );
    expect(card.padding, const EdgeInsets.all(16));
    expect(find.text('مؤشر الضغط التشغيلي'), findsOneWidget);

    final toggle = find.byKey(
      const ValueKey('home-operational-pressure-toggle'),
    );
    await tester.ensureVisible(toggle);
    await tester.tap(toggle);
    await tester.pumpAndSettle();
    expect(find.textContaining('تجريبي'), findsNothing);
    expect(
      find.text(
        AppLocalizations.of(tester.element(find.byType(HomeScreen)))
            .homeOperationalPressureUnavailable,
      ),
      findsOneWidget,
    );
    expect(find.byIcon(Icons.expand_less), findsOneWidget);
    await tester.tap(toggle);
    await tester.pumpAndSettle();
    expect(find.textContaining('التوقع غير متاح'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'Home does not show synthetic cards while local data is loading',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      final preferences = await SharedPreferences.getInstance();
      final pendingDataset = Completer<TransitDataset>();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(preferences),
            transitDatasetProvider.overrideWith((ref) async => routesDataset),
            localTransitDatasetProvider.overrideWith(
              (ref) => pendingDataset.future,
            ),
          ],
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            locale: const Locale('ar'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const HomeScreen(),
          ),
        ),
      );
      await tester.pump();

      expect(find.text('إلى أين تريد الذهاب اليوم؟'), findsOneWidget);
      expect(find.text('من فين؟'), findsOneWidget);
      expect(find.text('لفين؟'), findsOneWidget);
      expect(find.text('خطوطك'), findsOneWidget);
      expect(find.text('شرا الخيمة - العطيب'), findsNothing);
      expect(find.text('دحلاو - السوق الجديد'), findsNothing);
      expect(find.byType(CircularProgressIndicator), findsWidgets);
      expect(find.text('أقرب محطة ليك'), findsOneWidget);
      expect(find.text('مغاغة'), findsNothing);
      expect(find.text('محطة إشنين'), findsNothing);
      expect(find.text('محطة أبا الوقف'), findsNothing);
      expect(find.text('الفنت'), findsNothing);
      expect(find.text('بني مزار'), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );
}

class _StaticRecentTripsNotifier extends RecentTripsNotifier {
  _StaticRecentTripsNotifier(this.trips);

  final List<RecentTrip> trips;

  @override
  List<RecentTrip> build() => trips;
}
