import 'dart:convert';
import 'dart:io';

import 'package:app/core/models/transit_data.dart';
import 'package:app/core/providers/settings_provider.dart';
import 'package:app/core/providers/transit_data_provider.dart';
import 'package:app/core/theme/app_theme.dart';
import 'package:app/l10n/generated/app_localizations.dart';
import 'package:app/passenger/screens/home_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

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

    expect(find.text('TransitSync'), findsOneWidget);
    final logo = tester.widget<Container>(
      find.byKey(const ValueKey<String>('logo-mark-circle')),
    );
    expect(
      tester.getSize(find.byKey(const ValueKey<String>('logo-mark-circle'))),
      const Size(40, 40),
    );
    expect((logo.decoration! as BoxDecoration).shape, BoxShape.circle);
    expect(
      find.descendant(
        of: find.byKey(const ValueKey<String>('logo-mark-circle')),
        matching: find.byType(ClipOval),
      ),
      findsOneWidget,
    );
    expect(find.text('خطوطك'), findsOneWidget);
    expect(find.text('أقرب محطة ليك'), findsOneWidget);
    expect(find.text('Dahlaou - New Market'), findsOneWidget);
    expect(find.text('35 stations'), findsOneWidget);
    expect(find.text('Shara El Kheima - El Ateeb'), findsOneWidget);
    expect(find.text('20 stations'), findsOneWidget);
    expect(find.text('مغاغة'), findsOneWidget);
    expect(find.text('Maghagheh'), findsOneWidget);
    expect(find.text('محطة إشنين'), findsOneWidget);
    expect(find.text('Ishnin Halt'), findsOneWidget);
    expect(find.text('محطة أبا الوقف'), findsOneWidget);
    expect(find.text('Aba al Waqf'), findsOneWidget);
    expect(find.text('الفنت'), findsOneWidget);
    expect(find.text('Al Fant'), findsOneWidget);
    for (final featuredLineKey in [
      const ValueKey<String>('home-featured-line-dahlaou'),
      const ValueKey<String>('home-featured-line-shara'),
    ]) {
      expect(tester.getSize(find.byKey(featuredLineKey)).height, 110);
    }
    expect(
      tester.widget<Text>(find.text('مغاغة')).style?.color,
      AppColors.textOnCard,
    );
    final routeCards = find.byWidgetPredicate(
      (widget) =>
          widget.key is ValueKey<String> &&
          (widget.key! as ValueKey<String>).value.startsWith('home-line-'),
    );
    expect(routeCards, findsWidgets);
    expect(tester.getSize(routeCards.first).height, 110);
    final stationRows = find.byWidgetPredicate(
      (widget) =>
          widget.key is ValueKey<String> &&
          (widget.key! as ValueKey<String>).value.startsWith('home-nearest-'),
    );
    expect(stationRows, findsNWidgets(5));
    expect(tester.getSize(stationRows.first).height, 54);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Home keeps placeholder cards when local data is empty', (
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

    expect(
      find.byKey(const ValueKey<String>('home-line-empty-0')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey<String>('home-line-empty-1')),
      findsOneWidget,
    );
    for (var index = 0; index < 4; index++) {
      expect(
        find.byKey(ValueKey<String>('home-nearest-empty-$index')),
        findsOneWidget,
      );
    }
    expect(find.text('لا توجد بيانات'), findsNWidgets(6));
    expect(tester.takeException(), isNull);
  });
}
