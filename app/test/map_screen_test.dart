import 'dart:convert';
import 'dart:io';

import 'package:app/core/models/transit_data.dart';
import 'package:app/core/utils/metro_station_utils.dart';
import 'package:app/core/providers/connectivity_provider.dart';
import 'package:app/core/providers/settings_provider.dart';
import 'package:app/core/providers/transit_data_provider.dart';
import 'package:app/core/theme/app_button.dart';
import 'package:app/core/theme/app_theme.dart';
import 'package:app/core/utils/egypt_transit_regions.dart';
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
    final json = jsonDecode(
      File('assets/data/transit_data.json').readAsStringSync(),
    ) as Map<String, dynamic>;
    dataset = TransitDataset.fromJson(json);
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

  testWidgets('map defaults to Egypt and keeps meeting selection available', (
    tester,
  ) async {
    final preferences = await setupPreferences(
      initialValues: {'map.lastRegion': 'EG|unknown'},
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          localTransitDatasetProvider.overrideWith((ref) async => dataset),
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
    final nearestStationButton = tester.widget<IconButton>(
      find
          .descendant(
            of: find.byType(AppBar),
            matching: find.byType(IconButton),
          )
          .last,
    );
    expect((nearestStationButton.icon as Icon).icon, Icons.place_outlined);
    expect(nearestStationButton.onPressed, isNotNull);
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
    expect(map.initialLatitude, closeTo(26.82, 0.02));
    expect(map.initialLongitude, closeTo(30.80, 0.02));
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
    expect(stationCard.borderColor, Colors.white);
    expect(stationCard.borderWidth, 1);
    expect(
      (stationFrame.decoration! as BoxDecoration).boxShadow!.single.blurRadius,
      12,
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

  testWidgets('map always offers all seven transport filters', (tester) async {
    final preferences = await setupPreferences();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          localTransitDatasetProvider.overrideWith((ref) async => dataset),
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
      l10n.mapFilterTram,
    ]) {
      expect(find.text(label).evaluate(), isNotEmpty);
    }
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
          localTransitDatasetProvider.overrideWith((ref) async => dataset),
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

  testWidgets('Greater Cairo and mode filters show matching station counts', (
    tester,
  ) async {
    final preferences = await setupPreferences();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          localTransitDatasetProvider.overrideWith((ref) async => dataset),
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
    final regionList = find.byWidgetPredicate(
      (widget) => widget is ListView && widget.scrollDirection == Axis.vertical,
    );
    await tester.scrollUntilVisible(
      find.text(l10n.greaterCairo),
      200,
      scrollable: find.descendant(
        of: regionList,
        matching: find.byType(Scrollable),
      ),
    );
    await tester.tap(find.text(l10n.greaterCairo).last);
    await tester.pumpAndSettle();

    final cairoStations = stationsEligibleForMap(dataset)
        .where(
          (station) =>
              station.country == 'EG' &&
              egyptTransitCityGroup(station.country, station.city) ==
                  greaterCairoRegionName,
        )
        .toList();
    var map = tester.widget<AppMap>(find.byType(AppMap));
    expect(
      map.stations.map((station) => station.id).toSet(),
      cairoStations.map((station) => station.id).toSet(),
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
      final expectedCount = cairoStations
          .where((station) => station.types.contains(type))
          .length;
      expect(map.stations.length, expectedCount);
      if (expectedCount == 0) {
        expect(
          find.text(l10n.mapNoStationsForType(label, l10n.greaterCairo)),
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

  testWidgets('governorate chooser opens a separated, readable list', (
    tester,
  ) async {
    final preferences = await setupPreferences();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          localTransitDatasetProvider.overrideWith((ref) async => dataset),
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

    expect(find.text('الإسكندرية'), findsWidgets);
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is ListView && widget.scrollDirection == Axis.vertical,
      ),
      findsOneWidget,
    );
    // Updated: old expectation violated WCAG AA / dark palette
    expect(
      tester.widget<Text>(find.text('الإسكندرية').last).style?.color,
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
          localTransitDatasetProvider.overrideWith((ref) async => emptyDataset),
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
}
