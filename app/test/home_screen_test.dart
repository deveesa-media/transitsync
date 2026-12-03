import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:app/core/models/transit_data.dart';
import 'package:app/core/models/local_transit_data.dart';
import 'package:app/core/providers/local_transit_provider.dart';
import 'package:app/core/providers/settings_provider.dart';
import 'package:app/core/providers/transit_data_provider.dart';
import 'package:app/core/theme/app_theme.dart';
import 'package:app/core/widgets/bordered_card.dart';
import 'package:app/l10n/generated/app_localizations.dart';
import 'package:app/passenger/screens/home_screen.dart';
import 'package:flutter/material.dart';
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
    final routesJson = jsonDecode(
      File('assets/data/transit_data.json').readAsStringSync(),
    ) as Map<String, dynamic>;
    final stationsJson = jsonDecode(
      File('assets/data/stations.json').readAsStringSync(),
    ) as Map<String, dynamic>;
    routesDataset = TransitDataset.fromJson(routesJson);
    final stationsDataset = TransitDataset.fromJson(stationsJson);
    homeDataset = TransitDataset(
      meta: routesDataset.meta,
      stations: stationsDataset.stations,
      lines: routesDataset.lines,
      routes: routesDataset.routes,
    );
  });

  testWidgets('Home 360px header keeps logo and title fully visible', (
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

    expect(
      Theme.of(tester.element(find.byType(HomeScreen))).scaffoldBackgroundColor,
      AppColors.background,
    );
    expect(
      tester.widget<Scaffold>(find.byType(Scaffold).first).backgroundColor,
      isNull,
    );
    expect(find.text('TransitSync'), findsOneWidget);
    final logo = find.byKey(const ValueKey<String>('logo-mark-circle'));
    expect(logo, findsOneWidget);
    expect(tester.getSize(logo), const Size(40, 40));
    expect(tester.getRect(logo).left, greaterThanOrEqualTo(0));
    expect(tester.getRect(logo).right, lessThanOrEqualTo(360));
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
    expect(find.text('TransitSync'), findsOneWidget);
    expect(
      find.byKey(const ValueKey<String>('home-operational-pressure')),
      findsOneWidget,
    );
    final logo = tester.widget<ClipRRect>(
      find.byKey(const ValueKey<String>('logo-mark-circle')),
    );
    expect(
      tester.getSize(find.byKey(const ValueKey<String>('logo-mark-circle'))),
      const Size(40, 40),
    );
    expect(logo.borderRadius, BorderRadius.circular(10));
    expect(
      find.descendant(
        of: find.byKey(const ValueKey<String>('logo-mark-circle')),
        matching: find.byType(Image),
      ),
      findsOneWidget,
    );
    expect(find.text('خطوطك'), findsOneWidget);
    expect(find.text('أقرب محطة ليك'), findsOneWidget);
    expect(find.text('شرا الخيمة - العطيب'), findsOneWidget);
    expect(find.text('دحلاو - السوق الجديد'), findsOneWidget);
    expect(find.text('٢٠ محطة'), findsOneWidget);
    expect(find.text('٣٥ محطة'), findsOneWidget);
    final routeCards = find.byWidgetPredicate(
      (widget) =>
          widget.key is ValueKey<String> &&
          (widget.key! as ValueKey<String>).value.startsWith('home-line-'),
    );
    expect(routeCards, findsNWidgets(2));
    expect(tester.getSize(routeCards.first).height, 110);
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
    expect(find.text('مغاغة'), findsWidgets);
    expect(find.text('الفشن'), findsOneWidget);
    expect(find.text('أبا الوقف'), findsOneWidget);
    expect(find.text('الفنت'), findsOneWidget);
    expect(find.text('بني مزار'), findsOneWidget);
    expect(find.text('المنيا'), findsWidgets);
    expect(find.text('بني سويف'), findsWidgets);
    expect(find.text('Beni Suef'), findsNothing);
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(preferences),
          transitDatasetProvider.overrideWith((ref) async => routesDataset),
          localTransitDatasetProvider.overrideWith((ref) async => homeDataset),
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
      ],
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: Consumer(
          builder: (context, ref, _) => MaterialApp(
            theme: AppTheme.lightTheme,
            locale: ref.watch(settingsProvider).locale ?? const Locale('en'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const HomeScreen(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    var l10n = AppLocalizations.of(tester.element(find.byType(HomeScreen)));
    final englishLinesTitle = l10n.homeLinesTitle;
    expect(find.text(l10n.homeLineSharaElKheimaToElAteeb), findsOneWidget);
    expect(find.text(l10n.homeLineDahlauToNewMarket), findsOneWidget);
    expect(find.text(l10n.homeLineStationCount('20')), findsOneWidget);
    expect(find.text('مغاغة'), findsWidgets);
    expect(find.text(l10n.homeFromPrompt), findsOneWidget);
    expect(find.text(l10n.homeToPrompt), findsOneWidget);
    expect(find.text(l10n.homeNearestTitle), findsWidgets);

    await container
        .read(settingsProvider.notifier)
        .setLocale(const Locale('ar'));
    await tester.pumpAndSettle();

    l10n = AppLocalizations.of(tester.element(find.byType(HomeScreen)));
    final arabicL10n = l10n;
    expect(find.text(l10n.homeLineSharaElKheimaToElAteeb), findsOneWidget);
    expect(find.text(l10n.homeLineDahlauToNewMarket), findsOneWidget);
    expect(find.text(l10n.homeLineStationCount('٢٠')), findsOneWidget);
    expect(find.text(l10n.homeLineStationCount('٣٥')), findsOneWidget);
    expect(find.text('مغاغة'), findsWidgets);
    expect(find.text(l10n.homeFromPrompt), findsOneWidget);
    expect(find.text(l10n.homeToPrompt), findsOneWidget);
    expect(find.text(l10n.homeNearestTitle), findsWidgets);
    expect(
      Directionality.of(tester.element(find.text(arabicL10n.homeLinesTitle))),
      TextDirection.rtl,
    );
    for (final languageCode in ['fr', 'de', 'it']) {
      await container
          .read(settingsProvider.notifier)
          .setLocale(Locale(languageCode));
      await tester.pumpAndSettle();

      l10n = AppLocalizations.of(tester.element(find.byType(HomeScreen)));
      expect(find.text(l10n.homeLineDahlauToNewMarket), findsOneWidget);
      expect(find.text(l10n.homeLineStationCount('20')), findsOneWidget);
      expect(find.text('مغاغة'), findsWidgets);
      expect(find.text(englishLinesTitle), findsNothing);
      expect(find.text(arabicL10n.homeLineDahlauToNewMarket), findsNothing);
      expect(
        Directionality.of(tester.element(find.byType(HomeScreen))),
        TextDirection.ltr,
      );
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('Home shows fallback cards when local data is empty', (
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

    expect(find.text('شرا الخيمة - العطيب'), findsOneWidget);
    expect(find.text('دحلاو - السوق الجديد'), findsOneWidget);
    expect(find.text('مغاغة'), findsOneWidget);
    expect(find.text('بني مزار'), findsOneWidget);
    expect(find.text('لا توجد بيانات'), findsNothing);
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

  testWidgets('Home shows fallback cards while transit data loads', (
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

    expect(find.text('شرا الخيمة - العطيب'), findsOneWidget);
    expect(find.text('دحلاو - السوق الجديد'), findsOneWidget);
    expect(find.text('مغاغة'), findsOneWidget);
    expect(find.text('بني مزار'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);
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
    'Home shows required fallback cards while local data is loading',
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
      expect(find.text('شرا الخيمة - العطيب'), findsOneWidget);
      expect(find.text('دحلاو - السوق الجديد'), findsOneWidget);
      expect(find.text('٢٠ محطة'), findsOneWidget);
      expect(find.text('٣٥ محطة'), findsOneWidget);
      expect(find.text('أقرب محطة ليك'), findsOneWidget);
      expect(find.text('مغاغة'), findsWidgets);
      expect(find.text('محطة إشنين'), findsOneWidget);
      expect(find.text('محطة أبا الوقف'), findsOneWidget);
      expect(find.text('الفنت'), findsOneWidget);
      expect(find.text('بني مزار'), findsOneWidget);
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
