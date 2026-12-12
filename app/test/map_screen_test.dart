import 'dart:async';
import 'dart:io';

import 'package:app/core/models/transit_data.dart';
import 'package:app/core/utils/metro_station_utils.dart';
import 'package:app/core/providers/connectivity_provider.dart';
import 'package:app/core/providers/settings_provider.dart';
import 'package:app/core/providers/transit_data_provider.dart';
import 'package:app/core/providers/transit_providers.dart';
import 'package:app/core/services/api_service.dart';
import 'package:app/core/services/nearest_station_service.dart';
import 'package:app/core/theme/app_button.dart';
import 'package:app/core/theme/app_theme.dart';
import 'package:app/core/widgets/app_map.dart';
import 'package:app/core/widgets/bordered_card.dart';
import 'package:app/l10n/generated/app_localizations.dart';
import 'package:app/passenger/screens/map_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late TransitDataset dataset;
  const mapTypes = {
    TransportType.metro,
    TransportType.monorail,
    TransportType.electricTrain,
    TransportType.brt,
    TransportType.train,
    TransportType.tram,
  };

  setUpAll(() {
    dataset = parseTransitDataset(
      File('assets/data/egypt_transit_FINAL.json').readAsStringSync(),
    );
  });

  List<TransitStation> stationsEligibleForMap(TransitDataset source) {
    final metroStations = metroTransitStationsOnly(source.stations);
    final otherSupportedStations = source.stations.where(
      (station) =>
          !station.types.contains(TransportType.metro) &&
          station.types.any(mapTypes.contains),
    );
    return [
      ...metroStations,
      ...otherSupportedStations,
    ].where((station) => station.hasCoordinates).toList();
  }

  Future<SharedPreferences> setupPreferences({
    Map<String, Object> initialValues = const {},
  }) async {
    SharedPreferences.setMockInitialValues(initialValues);
    return SharedPreferences.getInstance();
  }

  testWidgets('map defaults to Egypt without a top banner', (tester) async {
    final preferences = await setupPreferences(
      initialValues: {'map.lastRegion': 'EG|unknown'},
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          mapTransitDatasetProvider.overrideWith((ref) async => dataset),
          connectivityProvider.overrideWith((ref) => Stream.value(true)),
          sharedPreferencesProvider.overrideWithValue(preferences),
        ],
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          locale: const Locale('ar'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const MapScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final l10n = AppLocalizations.of(tester.element(find.byType(MapScreen)));
    expect(find.byType(AppBar), findsNothing);
    final map = tester.widget<AppMap>(find.byType(AppMap));
    final expectedMapStationIds = stationsEligibleForMap(dataset)
        .map((station) => station.id)
        .toSet();
    expect(
      map.stations.map((station) => station.id).toSet(),
      expectedMapStationIds,
    );
    expect(
      map.stations.every(
        (station) => dataset.stations.any((source) => source.id == station.id),
      ),
      isTrue,
    );
    expect(map.initialLatitude, closeTo(30.0444, 0.0001));
    expect(map.initialLongitude, closeTo(31.2357, 0.0001));
    expect(map.initialZoom, 5);
    final mapFrame = tester.widget<Container>(
      find.byKey(const ValueKey<String>('map-frame')),
    );
    final mapDecoration = mapFrame.decoration! as BoxDecoration;
    expect(mapDecoration.borderRadius, BorderRadius.circular(16));
    expect(mapDecoration.border, Border.all(color: Colors.white, width: 1));
    expect(mapDecoration.boxShadow!.single.blurRadius, 12);
    expect(mapDecoration.boxShadow!.single.offset, const Offset(0, 4));
    final stationFrame = tester.widget<Container>(
      find.byKey(const ValueKey<String>('map-station-card-frame')),
    );
    final stationCard = tester.widget<BorderedCard>(
      find.descendant(
        of: find.byKey(const ValueKey<String>('map-station-card-frame')),
        matching: find.byType(BorderedCard),
      ),
    );
    expect(stationCard.borderColor, isNull);
    expect(stationCard.borderWidth, 1);
    expect(stationFrame.decoration, isNull);
    expect(
      tester.getRect(find.byKey(const ValueKey('map-frame'))).top,
      greaterThan(
        tester
            .getRect(find.byKey(const ValueKey('map-station-card-frame')))
            .bottom,
      ),
    );
    expect(find.text(l10n.mapMeetingPointButton), findsOneWidget);
    expect(find.byIcon(Icons.expand_more), findsOneWidget);
    expect(find.textContaining('مصر'), findsOneWidget);

    tester
        .widget<AppButton>(
          find.ancestor(
            of: find.text(l10n.mapMeetingPointButton),
            matching: find.byType(AppButton),
          ),
        )
        .onPressed!();
    await tester.pump();
    expect(find.text(l10n.mapMeetingPointFirstPrompt), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('comparing two map points draws a route and shows metrics', (
    tester,
  ) async {
    final preferences = await setupPreferences();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          mapTransitDatasetProvider.overrideWith((ref) async => dataset),
          connectivityProvider.overrideWith((ref) => Stream.value(true)),
          sharedPreferencesProvider.overrideWithValue(preferences),
        ],
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const MapScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final l10n = AppLocalizations.of(tester.element(find.byType(MapScreen)));
    tester
        .widget<AppButton>(
          find.ancestor(
            of: find.text(l10n.mapMeetingPointButton),
            matching: find.byType(AppButton),
          ),
        )
        .onPressed!();
    await tester.pump();

    tester.widget<AppMap>(find.byType(AppMap)).onTap!(30, 31);
    await tester.pump();
    tester.widget<AppMap>(find.byType(AppMap)).onTap!(30.1, 31.1);
    await tester.pumpAndSettle();

    final distanceMeters = NearestStationService.distanceMeters(
      30,
      31,
      30.1,
      31.1,
    );
    final distanceLabel = distanceMeters >= 1000
        ? l10n.mapDistanceKilometers((distanceMeters / 1000).toStringAsFixed(1))
        : l10n.mapDistanceMeters(distanceMeters.round());
    final walkingMinutes = (distanceMeters / 1000 / 5 * 60).ceil();
    final map = tester.widget<AppMap>(find.byType(AppMap));
    expect(
      map.routes.any(
        (route) => route.mode == 'meeting' && route.coordinates.length == 2,
      ),
      isTrue,
    );
    expect(find.text(l10n.mapCompareDistance(distanceLabel)), findsOneWidget);
    expect(
      find.text(l10n.mapCompareWalkingTime(walkingMinutes)),
      findsOneWidget,
    );
    expect(
      find.text(l10n.mapComparePrice(l10n.priceNotAvailable)),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('map offers only the five real transport filters', (
    tester,
  ) async {
    final preferences = await setupPreferences();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          mapTransitDatasetProvider.overrideWith((ref) async => dataset),
          connectivityProvider.overrideWith((ref) => Stream.value(true)),
          sharedPreferencesProvider.overrideWithValue(preferences),
        ],
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          locale: const Locale('ar'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const MapScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final l10n = AppLocalizations.of(tester.element(find.byType(MapScreen)));
    for (final label in [
      l10n.modeAll,
      l10n.mapFilterTrain,
      l10n.mapFilterMetro,
      l10n.mapFilterMonorail,
      l10n.mapFilterBrt,
      l10n.mapFilterElectricTrain,
    ]) {
      expect(find.text(label).evaluate(), isNotEmpty);
    }
    expect(find.textContaining('tram'), findsNothing);
    expect(find.textContaining('ترام'), findsNothing);
    final trainX = tester
        .getCenter(find.byKey(const ValueKey('map-filter-train')))
        .dx;
    final metroX = tester
        .getCenter(find.byKey(const ValueKey('map-filter-metro')))
        .dx;
    final monorailX = tester
        .getCenter(find.byKey(const ValueKey('map-filter-monorail')))
        .dx;
    final brtX = tester
        .getCenter(find.byKey(const ValueKey('map-filter-brt')))
        .dx;
    expect(trainX, greaterThan(metroX));
    expect(metroX, greaterThan(monorailX));
    expect(monorailX, greaterThan(brtX));
    final monorailLegendLabels = find.text(l10n.mapFilterMonorail);
    expect(monorailLegendLabels.evaluate().length, greaterThan(1));
    expect(
      tester.widget<Text>(monorailLegendLabels.last).style?.color,
      AppColors.textOnScaffoldLight,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('unavailable modes show empty states without demo markers', (
    tester,
  ) async {
    final preferences = await setupPreferences();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          mapTransitDatasetProvider.overrideWith((ref) async => dataset),
          connectivityProvider.overrideWith((ref) => Stream.value(true)),
          sharedPreferencesProvider.overrideWithValue(preferences),
        ],
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          locale: const Locale('ar'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const MapScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final l10n = AppLocalizations.of(tester.element(find.byType(MapScreen)));
    for (final label in [l10n.mapFilterMonorail, l10n.mapFilterBrt]) {
      final filter = find.text(label).first;
      await tester.ensureVisible(filter);
      await tester.pumpAndSettle();
      await tester.tap(filter);
      await tester.pumpAndSettle();
      expect(tester.widget<AppMap>(find.byType(AppMap)).stations, isEmpty);
      expect(
        find.text(l10n.mapNoStationsForType(label, l10n.mapRegionEgypt)),
        findsOneWidget,
      );
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('FINAL map picker does not show Maghagha as a city', (
    tester,
  ) async {
    final preferences = await setupPreferences();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          mapTransitDatasetProvider.overrideWith((ref) async => dataset),
          connectivityProvider.overrideWith((ref) => Stream.value(true)),
          sharedPreferencesProvider.overrideWithValue(preferences),
        ],
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const MapScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final l10n = AppLocalizations.of(tester.element(find.byType(MapScreen)));
    await tester.tap(find.byIcon(Icons.expand_more));
    await tester.pumpAndSettle();
    expect(find.text('Maghagha'), findsNothing);
    expect(find.text(l10n.mapRegionEgypt), findsOneWidget);
    await tester.tap(find.text(l10n.mapRegionEgypt));
    await tester.pumpAndSettle();

    var map = tester.widget<AppMap>(find.byType(AppMap));
    expect(
      map.stations.map((station) => station.id).toSet(),
      stationsEligibleForMap(dataset).map((station) => station.id).toSet(),
    );

    final filters = [
      (l10n.mapFilterMonorail, TransportType.monorail),
      (l10n.mapFilterElectricTrain, TransportType.electricTrain),
      (l10n.mapFilterBrt, TransportType.brt),
    ];
    for (final (label, type) in filters) {
      final filterLabel = find.text(label).first;
      final filter = find.ancestor(
        of: filterLabel,
        matching: find.byType(FilterChip),
      );
      await tester.ensureVisible(filter);
      await tester.pumpAndSettle();
      await tester.tap(filter);
      await tester.pumpAndSettle();
      map = tester.widget<AppMap>(find.byType(AppMap));
      final expectedCount = stationsEligibleForMap(dataset)
          .where((station) => station.types.contains(type))
          .length;
      expect(map.stations.length, expectedCount);
      if (expectedCount == 0) {
        expect(
          find.text(l10n.mapNoStationsForType(label, l10n.mapRegionEgypt)),
          findsOneWidget,
        );
      } else {
        expect(
          find.textContaining(l10n.mapStationCount(expectedCount)).evaluate(),
          isNotEmpty,
        );
      }
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('region chooser does not list a city as a region', (
    tester,
  ) async {
    final preferences = await setupPreferences();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          mapTransitDatasetProvider.overrideWith((ref) async => dataset),
          connectivityProvider.overrideWith((ref) => Stream.value(true)),
          sharedPreferencesProvider.overrideWithValue(preferences),
        ],
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: ThemeMode.dark,
          locale: const Locale('ar'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const MapScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.expand_more));
    await tester.pumpAndSettle();

    expect(find.text('مغاغة'), findsNothing);
    expect(find.text('مصر'), findsOneWidget);
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is ListView && widget.scrollDirection == Axis.vertical,
      ),
      findsOneWidget,
    );
    // Updated: old expectation violated WCAG AA / dark palette
    expect(
      tester.widget<Text>(find.text('مصر').last).style?.color,
      AppColors.textOnScaffoldDark,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('empty reference data does not generate demo map stations', (
    tester,
  ) async {
    final preferences = await setupPreferences();
    final emptyDataset = TransitDataset(
      meta: dataset.meta,
      stations: const [],
      lines: const [],
      routes: const [],
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          mapTransitDatasetProvider.overrideWith((ref) async => emptyDataset),
          connectivityProvider.overrideWith((ref) => Stream.value(true)),
          sharedPreferencesProvider.overrideWithValue(preferences),
        ],
        child: MaterialApp(
          theme: AppTheme.darkTheme,
          locale: const Locale('ar'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const MapScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final l10n = AppLocalizations.of(tester.element(find.byType(MapScreen)));
    expect(find.text(l10n.mapNoStations), findsOneWidget);
    expect(tester.widget<AppMap>(find.byType(AppMap)).stations, isEmpty);
    expect(tester.takeException(), isNull);
  });

  testWidgets('map ignores backend stations without coordinates', (
    tester,
  ) async {
    final preferences = await setupPreferences();
    final datasetWithUnlocatedStation = TransitDataset(
      meta: dataset.meta,
      stations: [
        ...dataset.stations,
        const TransitStation(
          id: 'without-coordinates',
          nameAr: 'محطة اختبار',
          nameEn: 'Test Station',
          city: 'Cairo',
          country: 'EG',
          lat: null,
          lng: null,
          types: [TransportType.train],
          source: DataSource.unknown,
        ),
      ],
      lines: dataset.lines,
      routes: dataset.routes,
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          mapTransitDatasetProvider.overrideWith(
            (ref) async => datasetWithUnlocatedStation,
          ),
          connectivityProvider.overrideWith((ref) => Stream.value(true)),
          sharedPreferencesProvider.overrideWithValue(preferences),
        ],
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          locale: const Locale('ar'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const MapScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final stations = tester.widget<AppMap>(find.byType(AppMap)).stations;
    expect(stations, isNotEmpty);
    expect(
      stations.any((station) => station.id == 'without-coordinates'),
      isFalse,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('map stays available using the FINAL dataset', (tester) async {
    final preferences = await setupPreferences();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          mapTransitDatasetProvider.overrideWith((ref) async => dataset),
          mapReferenceDatasetProvider.overrideWith((ref) async => dataset),
          connectivityProvider.overrideWith((ref) => Stream.value(true)),
          sharedPreferencesProvider.overrideWithValue(preferences),
        ],
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          locale: const Locale('ar'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const MapScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final l10n = AppLocalizations.of(tester.element(find.byType(MapScreen)));
    final map = tester.widget<AppMap>(find.byType(AppMap));
    expect(map.stations, isNotEmpty);
    expect(find.text(l10n.mapLoadFailure), findsNothing);
    expect(find.textContaining('ProviderException'), findsNothing);
    expect(find.textContaining('#0'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('map loading timeout shows a clear error and retry action', (
    tester,
  ) async {
    final preferences = await setupPreferences();
    final pending = Completer<TransitDataset>();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          mapTransitDatasetProvider.overrideWith((ref) => pending.future),
          connectivityProvider.overrideWith((ref) => Stream.value(true)),
          sharedPreferencesProvider.overrideWithValue(preferences),
        ],
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          locale: const Locale('ar'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const MapScreen(),
        ),
      ),
    );
    await tester.pump();

    final l10n = AppLocalizations.of(tester.element(find.byType(MapScreen)));
    expect(find.text(l10n.mapCancelLoading), findsOneWidget);
    await tester.pump(const Duration(seconds: 10));
    await tester.pump();

    expect(find.text(l10n.mapLoadFailure), findsOneWidget);
    expect(find.text(l10n.retry), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('map loading can be cancelled and retried', (tester) async {
    final preferences = await setupPreferences();
    final requests = <Completer<TransitDataset>>[];
    final emptyDataset = TransitDataset(
      meta: dataset.meta,
      stations: const [],
      lines: const [],
      routes: const [],
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          mapTransitDatasetProvider.overrideWith((ref) {
            final request = Completer<TransitDataset>();
            requests.add(request);
            return request.future;
          }),
          connectivityProvider.overrideWith((ref) => Stream.value(true)),
          sharedPreferencesProvider.overrideWithValue(preferences),
        ],
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          locale: const Locale('ar'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const MapScreen(),
        ),
      ),
    );
    await tester.pump();

    final l10n = AppLocalizations.of(tester.element(find.byType(MapScreen)));
    await tester.tap(find.text(l10n.mapCancelLoading));
    await tester.pump();
    expect(find.text(l10n.mapLoadCancelled), findsOneWidget);
    expect(find.text(l10n.retry), findsOneWidget);

    await tester.tap(find.text(l10n.retry));
    await tester.pump();
    expect(requests.length, greaterThanOrEqualTo(2));
    expect(find.text(l10n.loading), findsOneWidget);

    for (final request in requests) {
      if (!request.isCompleted) request.complete(emptyDataset);
    }
    await tester.pumpAndSettle();
    expect(find.text(l10n.mapNoStations), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
