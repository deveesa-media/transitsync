import 'package:app/core/models/enums.dart';
import 'package:app/core/models/governorate.dart';
import 'package:app/core/models/localized_text.dart';
import 'package:app/core/models/network.dart';
import 'package:app/core/providers/journey_planner_provider.dart';
import 'package:app/core/providers/settings_provider.dart';
import 'package:app/core/providers/transit_providers.dart';
import 'package:app/core/theme/app_theme.dart';
import 'package:app/l10n/generated/app_localizations.dart';
import 'package:app/passenger/screens/search_screen.dart';
import 'package:app/passenger/widgets/place_picker_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _minya = Governorate(
  id: 'minya',
  name: LocalizedText({'ar': 'المنيا', 'en': 'Minya'}),
  latitude: 28.11,
  longitude: 30.75,
);

const _cairo = Governorate(
  id: 'cairo',
  name: LocalizedText({'ar': 'القاهرة', 'en': 'Cairo'}),
  latitude: 30.05,
  longitude: 31.25,
);

const _giza = Governorate(
  id: 'giza',
  name: LocalizedText({'ar': 'الجيزة', 'en': 'Giza'}),
  latitude: 30.01,
  longitude: 31.2,
);

const _alexandriaGovernorate = Governorate(
  id: 'alexandria',
  name: LocalizedText({'ar': 'الإسكندرية', 'en': 'Alexandria'}),
  latitude: 31.2,
  longitude: 29.9,
);

const _cairoStation = Station(
  id: 'cairo-station',
  name: LocalizedText({'ar': 'محطة القاهرة'}),
  governorateId: 'cairo',
  modes: [TransitMode.train],
);
const _gizaStation = Station(
  id: 'giza-station',
  name: LocalizedText({'ar': 'محطة الجيزة'}),
  governorateId: 'giza',
  modes: [TransitMode.train],
);
const _alexandriaStation = Station(
  id: 'alexandria-station',
  name: LocalizedText({'ar': 'محطة الإسكندرية'}),
  governorateId: 'alexandria',
  modes: [TransitMode.train],
);
const _samalutStation = Station(
  id: 'samalut-station',
  name: LocalizedText({'ar': 'محطة سمالوط'}),
  governorateId: 'minya',
  modes: [TransitMode.train],
);

Future<void> _pumpFilteringSearch(
  WidgetTester tester, {
  required List<Station> stations,
  required Set<FinalTripStationPair> pairs,
}) async {
  SharedPreferences.setMockInitialValues({});
  final preferences = await SharedPreferences.getInstance();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(preferences),
        stationsProvider.overrideWith((ref) async => stations),
        planTripStationsProvider.overrideWith((ref) async => stations),
        governoratesProvider.overrideWith(
          (ref) async => const [_cairo, _giza, _alexandriaGovernorate, _minya],
        ),
        passengerFinalStationsProvider.overrideWith(
          (ref) => Stream.value(stations),
        ),
        finalTripStationPairsProvider.overrideWith((ref) async => pairs),
      ],
      child: MaterialApp(
        theme: AppTheme.lightTheme,
        locale: const Locale('ar'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const SearchScreen(),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('From selection filters To to real directed destinations', (
    tester,
  ) async {
    await _pumpFilteringSearch(
      tester,
      stations: const [
        _cairoStation,
        _gizaStation,
        _alexandriaStation,
        _samalutStation,
      ],
      pairs: const {
        (fromId: 'cairo-station', toId: 'giza-station'),
        (fromId: 'cairo-station', toId: 'alexandria-station'),
      },
    );
    final l10n = AppLocalizations.of(tester.element(find.byType(SearchScreen)));
    final semantics = tester.ensureSemantics();
    expect(find.bySemanticsLabel(l10n.whereTo), findsWidgets);
    expect(find.bySemanticsLabel(l10n.searchTrips), findsOneWidget);
    semantics.dispose();

    await tester.tap(find.text(l10n.chooseStation).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('محطة القاهرة').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.chooseStation).last);
    await tester.pumpAndSettle();

    expect(find.text('محطة الجيزة'), findsOneWidget);
    expect(find.text('محطة الإسكندرية'), findsOneWidget);
    expect(find.text('محطة سمالوط'), findsNothing);

    Navigator.of(tester.element(find.byType(PlacePickerSheet))).pop();
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('search-clear-from')));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.chooseStation).last);
    await tester.pumpAndSettle();

    expect(find.text('محطة سمالوط'), findsOneWidget);
  });

  testWidgets('To selection filters From and empty routes explain why', (
    tester,
  ) async {
    await _pumpFilteringSearch(
      tester,
      stations: const [
        _cairoStation,
        _gizaStation,
        _alexandriaStation,
        _samalutStation,
      ],
      pairs: const {(fromId: 'cairo-station', toId: 'giza-station')},
    );
    final l10n = AppLocalizations.of(tester.element(find.byType(SearchScreen)));

    await tester.tap(find.text(l10n.chooseStation).last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('محطة الجيزة').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.chooseStation));
    await tester.pumpAndSettle();

    expect(find.text('محطة القاهرة'), findsOneWidget);
    expect(find.text('محطة الإسكندرية'), findsNothing);
    expect(find.text('محطة سمالوط'), findsNothing);

    Navigator.of(tester.element(find.byType(PlacePickerSheet))).pop();
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('search-clear-to')));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.chooseStation).last);
    await tester.pumpAndSettle();

    expect(find.text('محطة القاهرة'), findsOneWidget);
    expect(find.text('محطة الإسكندرية'), findsOneWidget);
    expect(find.text('محطة سمالوط'), findsOneWidget);

    Navigator.of(tester.element(find.byType(PlacePickerSheet))).pop();
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.chooseStation).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('محطة سمالوط').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.chooseStation));
    await tester.pumpAndSettle();

    expect(find.text(l10n.searchNoTripsFromStation), findsOneWidget);
    expect(find.text('محطة القاهرة'), findsNothing);
  });

  testWidgets('search mode box exposes all nine supported modes', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(preferences),
          metroStationsProvider.overrideWith((ref) async => const []),
          governoratesProvider.overrideWith((ref) async => const []),
          passengerFinalStationsProvider.overrideWith(
            (ref) => Stream.value(const <Station>[]),
          ),
        ],
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          locale: const Locale('ar'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const SearchScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final l10n = AppLocalizations.of(tester.element(find.byType(SearchScreen)));
    expect(find.text(l10n.modeAll), findsOneWidget);
    expect(find.text(l10n.modeTrain), findsOneWidget);
    expect(find.text(l10n.modeMetro), findsOneWidget);
    expect(find.text(l10n.modeMonorail), findsOneWidget);
    expect(find.text(l10n.modeElectricTrain), findsOneWidget);
    expect(find.text(l10n.mapFilterBrt), findsOneWidget);
    expect(find.text(l10n.modeBus), findsOneWidget);
    expect(find.text(l10n.mapFilterTram), findsOneWidget);
    expect(find.text(l10n.modeFerry), findsOneWidget);

    for (final key in [
      'all',
      'train',
      'metro',
      'monorail',
      'electricTrain',
      'brt',
      'bus',
      'tram',
      'ferry',
    ]) {
      expect(find.byKey(ValueKey('search-mode-$key')), findsOneWidget);
    }
  });

  testWidgets('transport choices are mutually exclusive with All', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(preferences),
          stationsProvider.overrideWith((ref) async => const []),
          metroStationsProvider.overrideWith((ref) async => const []),
          governoratesProvider.overrideWith((ref) async => const []),
          passengerFinalStationsProvider.overrideWith(
            (ref) => Stream.value(const <Station>[]),
          ),
        ],
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          locale: const Locale('ar'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const SearchScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    Finder choice(String key) => find.byKey(ValueKey('search-mode-$key'));
    Finder selectedIcon(String key) => find.descendant(
      of: choice(key),
      matching: find.byIcon(Icons.check_circle),
    );
    expect(selectedIcon('all'), findsOneWidget);
    expect(selectedIcon('train'), findsNothing);

    await tester.tap(find.byKey(const ValueKey('search-mode-train')));
    await tester.pumpAndSettle();
    expect(selectedIcon('train'), findsOneWidget);
    expect(selectedIcon('all'), findsNothing);
    expect(selectedIcon('metro'), findsNothing);

    await tester.tap(find.byKey(const ValueKey('search-mode-all')));
    await tester.pumpAndSettle();
    expect(selectedIcon('all'), findsOneWidget);
    expect(selectedIcon('train'), findsNothing);
    expect(selectedIcon('metro'), findsNothing);
  });

  testWidgets('picked train stations remain selected through trip search', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    const stations = [
      Station(
        id: 'minya-train',
        name: LocalizedText({'ar': 'محطة المنيا'}),
        governorateId: 'minya',
        modes: [TransitMode.train],
      ),
      Station(
        id: 'beni-mazar-train',
        name: LocalizedText({'ar': 'محطة بني مزار'}),
        governorateId: 'minya',
        modes: [TransitMode.train],
      ),
    ];
    final router = GoRouter(
      routes: [
        GoRoute(path: '/', builder: (context, state) => const SearchScreen()),
        GoRoute(
          path: '/search/results',
          builder: (context, state) =>
              const Scaffold(body: Text('Trip results opened')),
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(preferences),
          stationsProvider.overrideWith((ref) async => stations),
          planTripStationsProvider.overrideWith((ref) async => stations),
          metroStationsProvider.overrideWith((ref) async => const []),
          governoratesProvider.overrideWith((ref) async => const [_minya]),
          passengerFinalStationsProvider.overrideWith(
            (ref) => Stream.value(stations),
          ),
          finalTripStationPairsProvider.overrideWith(
            (ref) async => const {
              (fromId: 'minya-train', toId: 'beni-mazar-train'),
            },
          ),
        ],
        child: MaterialApp.router(
          routerConfig: router,
          theme: AppTheme.lightTheme,
          locale: const Locale('ar'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
        ),
      ),
    );
    await tester.pumpAndSettle();

    final l10n = AppLocalizations.of(tester.element(find.byType(SearchScreen)));
    await tester.tap(find.byKey(const ValueKey('search-mode-train')));
    await tester.pumpAndSettle();

    Future<void> selectMinyaStation(String name) async {
      final chooseStation = find.text(l10n.chooseStation).first;
      await tester.ensureVisible(chooseStation);
      await tester.tap(chooseStation);
      await tester.pumpAndSettle();
      final station = find.text(name).last;
      await tester.ensureVisible(station);
      await tester.tap(station);
      await tester.pumpAndSettle();
    }

    await selectMinyaStation('محطة المنيا');
    await selectMinyaStation('محطة بني مزار');
    expect(find.text('محطة المنيا'), findsOneWidget);
    expect(find.text('محطة بني مزار'), findsOneWidget);

    await tester.tap(find.text(l10n.searchTrips));
    await tester.pumpAndSettle();

    expect(find.text('Trip results opened'), findsOneWidget);
    expect(find.text(l10n.searchSharedTransportChooseTwo), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('different modes proceed to multimodal route search', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    const trainStation = Station(
      id: 'minya-train',
      name: LocalizedText({'ar': 'محطة المنيا'}),
      governorateId: 'minya',
      modes: [TransitMode.train],
    );
    const metroStation = Station(
      id: 'cairo-metro',
      name: LocalizedText({'ar': 'محطة مترو السادات'}),
      governorateId: 'cairo',
      modes: [TransitMode.metro],
    );
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (context, state) => const SearchScreen(
            initialFrom: PlaceSelection(
              governorate: _minya,
              station: trainStation,
            ),
            initialToStationId: 'cairo-metro',
          ),
        ),
        GoRoute(
          path: '/search/results',
          builder: (context, state) =>
              const Scaffold(body: Text('Journey results opened')),
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(preferences),
          stationsProvider.overrideWith(
            (ref) async => const [trainStation, metroStation],
          ),
          governoratesProvider.overrideWith(
            (ref) async => const [_minya, _cairo],
          ),
          passengerFinalStationsProvider.overrideWith(
            (ref) => Stream.value(const [trainStation, metroStation]),
          ),
        ],
        child: MaterialApp.router(
          routerConfig: router,
          theme: AppTheme.lightTheme,
          locale: const Locale('ar'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
        ),
      ),
    );
    await tester.pumpAndSettle();

    final l10n = AppLocalizations.of(tester.element(find.byType(SearchScreen)));
    await tester.tap(find.text(l10n.searchTrips));
    await tester.pumpAndSettle();

    expect(find.text('Journey results opened'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Plan Trip exposes its localized Arabic semantics label', (
    tester,
  ) async {
    await _pumpFilteringSearch(tester, stations: const [], pairs: const {});

    final l10n = AppLocalizations.of(tester.element(find.byType(SearchScreen)));
    final semantics = tester.ensureSemantics();
    expect(find.bySemanticsLabel(l10n.whereTo), findsWidgets);
    semantics.dispose();
    expect(tester.takeException(), isNull);
  });
}
