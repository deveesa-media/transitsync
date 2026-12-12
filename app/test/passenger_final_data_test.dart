import 'dart:async';

import 'package:app/core/data/firestore_transit_service.dart';
import 'package:app/core/models/transit_data.dart';
import 'package:app/core/models/transport_mode_settings.dart';
import 'package:app/core/providers/connectivity_provider.dart';
import 'package:app/core/providers/nearby_stations_provider.dart';
import 'package:app/core/providers/settings_provider.dart';
import 'package:app/core/providers/transit_data_provider.dart';
import 'package:app/core/providers/transit_providers.dart';
import 'package:app/core/providers/transport_mode_settings_provider.dart';
import 'package:app/core/services/api_service.dart';
import 'package:app/core/services/station_rating_service.dart';
import 'package:app/core/theme/app_theme.dart';
import 'package:app/l10n/generated/app_localizations.dart';
import 'package:app/passenger/screens/home_screen.dart';
import 'package:app/passenger/screens/map_screen.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late TransitDataset dataset;

  setUpAll(() async {
    final body = await rootBundle.loadString(ApiConfig.assetPath);
    dataset = parseTransitDataset(body);
  });

  test('passenger fare summary reads prices from Firestore', () async {
    final firestore = FakeFirebaseFirestore();
    final container = ProviderContainer(
      overrides: [
        firestoreTransitServiceProvider.overrideWithValue(
          FirestoreTransitService(firestore),
        ),
      ],
    );
    addTearDown(container.dispose);

    final settingsEmitted = Completer<List<TransportModeSettings>>();
    final subscription = container.listen(
      passengerTransportModeSettingsProvider,
      (previous, next) {
        final settings = next.asData?.value;
        if (settings != null &&
            settings.isNotEmpty &&
            settings.single.priceEgp == 99 &&
            !settingsEmitted.isCompleted) {
          settingsEmitted.complete(settings);
        }
      },
      fireImmediately: true,
    );
    addTearDown(subscription.close);
    await firestore.collection('prices').doc('minya-qena-train').set({
      'from': 'Minya',
      'to': 'Qena',
      'price': 99,
      'transportType': 'train',
    });
    final settings = await settingsEmitted.future;

    expect(settings, hasLength(1));
    expect(settings.single.transportType, TransportType.train);
    expect(settings.single.priceEgp, 99);
  });

  test('Passenger Home stations are loaded from Firestore', () async {
    final firestore = FakeFirebaseFirestore();
    await firestore.collection('stations').doc('minya-station').set({
      'name_ar': 'محطة المنيا',
      'name_en': 'Minya Station',
      'country': 'EG',
      'city': 'Minya',
      'governorate': 'Minya',
      'transportType': 'train',
    });
    final container = ProviderContainer(
      overrides: [
        firestoreTransitServiceProvider.overrideWithValue(
          FirestoreTransitService(firestore),
        ),
      ],
    );
    addTearDown(container.dispose);

    final dataset = await container.read(passengerHomeDatasetProvider.future);

    expect(dataset.stations, hasLength(1));
    expect(dataset.stations.single.id, 'minya-station');
  });

  test(
    'Passenger Home parses sparse Firestore station fields without failing',
    () async {
      final firestore = FakeFirebaseFirestore();
      await firestore.collection('stations').doc('alameed-station').set({
        'name': 'العميد',
        'StationOrder': 11,
        'lineIds': ['minya-line'],
      });
      await firestore.collection('stations').doc('empty-name').set({
        'name': '',
      });
      await firestore.collection('stations').doc('placeholder-name').set({
        'name': 'عنصر بدون اسم',
      });
      await firestore.collection('stations').doc('csv-name').set({
        'name': 'csv_station_missing_name',
      });
      final container = ProviderContainer(
        overrides: [
          firestoreTransitServiceProvider.overrideWithValue(
            FirestoreTransitService(firestore),
          ),
        ],
      );
      addTearDown(container.dispose);

      final dataset = await container.read(passengerHomeDatasetProvider.future);
      final station = dataset.stations.singleWhere(
        (station) => station.id == 'alameed-station',
      );

      expect(dataset.stations, hasLength(4));
      expect(station.nameAr, 'العميد');
      expect(station.order, 11);
      expect(station.lineId, 'minya-line');
      expect(station.lineIds, ['minya-line']);
      expect(station.isActive, isTrue);
      expect(station.hasCoordinates, isFalse);
      expect(
        await container.read(homeNearestStationsProvider.future),
        hasLength(4),
      );
    },
  );

  test('Firestore dataset skips malformed route documents', () async {
    final firestore = FakeFirebaseFirestore();
    await firestore.collection('stations').doc('minya-station').set({
      'name': 'Minya Station',
      'StationOrder': 1,
      'lineIds': ['minya-line'],
    });
    await firestore.collection('routes').doc('invalid-route').set({
      'from_station_id': 'minya-station',
    });
    final service = FirestoreTransitService(firestore);

    final dataset = await service.fetchDataset();

    expect(dataset.stations, hasLength(1));
    expect(dataset.routes, isEmpty);
  });

  testWidgets('Home reports all 415 stations and renders FINAL train lines', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(preferences),
          transitDatasetProvider.overrideWith((ref) async => dataset),
          localTransitDatasetProvider.overrideWith((ref) async => dataset),
          homeNearestStationsProvider.overrideWith(
            (ref) async => [dataset.stations.first],
          ),
          passengerTransportModeSettingsProvider.overrideWith(
            (ref) => Stream.value([
              TransportModeSettings(
                transportType: TransportType.train,
                priceEgp: 15,
                lastUpdated: DateTime(2026, 12, 7),
              ),
            ]),
          ),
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

    expect(find.text('Train 911'), findsOneWidget);
    expect(find.text('415 stations'), findsOneWidget);
    expect(find.text('No transit lines are available.'), findsNothing);
    expect(find.text('Unnamed station'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Home station count deduplicates by name and governorate', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    final duplicateDataset = TransitDataset(
      stations: [...dataset.stations, dataset.stations.first],
      lines: dataset.lines,
      routes: dataset.routes,
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(preferences),
          transitDatasetProvider.overrideWith(
            (ref) async => duplicateDataset,
          ),
          localTransitDatasetProvider.overrideWith(
            (ref) async => duplicateDataset,
          ),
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

    final l10n = AppLocalizations.of(tester.element(find.byType(HomeScreen)));
    expect(find.text(l10n.mapStationCount(415)), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Home renders a sparse Firestore station without retry', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    final firestore = FakeFirebaseFirestore();
    await firestore.collection('stations').doc('alameed-station').set({
      'name': 'العميد',
      'StationOrder': 11,
      'city': 'Minya',
      'governorate': 'Minya',
      'lineIds': ['minya-line'],
    });
    await firestore.collection('stations').doc('duplicate-alameed').set({
      'name': 'العميد',
      'StationOrder': 12,
      'city': 'Minya',
      'governorate': 'Minya',
    });
    await firestore.collection('stations').doc('empty-name').set({'name': ''});
    await firestore.collection('stations').doc('placeholder-name').set({
      'name': 'عنصر بدون اسم',
    });
    await firestore.collection('stations').doc('csv-name').set({
      'name': 'csv_station_missing_name',
    });
    await firestore.collection('stations').doc('clean-may-name').set({
      'name_ar': '15 ث وف ماي',
      'name_en': '15th of May',
      'city': 'Cairo',
      'governorate': 'Cairo',
    });
    await firestore.collection('stations').doc('clean-district-name').set({
      'name_ar': '6ث ديستريكت',
      'name_en': '6th District',
      'city': 'Cairo',
      'governorate': 'Cairo',
    });
    await firestore.collection('stations').doc('bad-route-name').set({
      'name_ar': '400 يجيبتيان بووندس تو داهاب',
      'name_en': '400 Egyptian Pounds to Dahab',
      'city': 'South Sinai',
      'governorate': 'South Sinai',
    });

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(preferences),
          firestoreTransitServiceProvider.overrideWithValue(
            FirestoreTransitService(firestore),
          ),
          transitDatasetProvider.overrideWith((ref) async => dataset),
          localTransitDatasetProvider.overrideWith((ref) async => dataset),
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
      find.byKey(const ValueKey('home-nearest-alameed-station')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('home-nearest-duplicate-alameed')),
      findsNothing,
    );
    expect(find.byKey(const ValueKey('home-nearest-empty-name')), findsNothing);
    expect(
      find.byKey(const ValueKey('home-nearest-placeholder-name')),
      findsNothing,
    );
    expect(find.byKey(const ValueKey('home-nearest-csv-name')), findsNothing);
    expect(
      find.byKey(const ValueKey('home-nearest-bad-route-name')),
      findsNothing,
    );
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('home-nearest-clean-may-name')),
        matching: find.text('15th of May'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('home-nearest-clean-district-name')),
        matching: find.text('6th District'),
      ),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('home-nearest-empty-action')),
      findsNothing,
    );
    expect(find.text('415 محطة'), findsOneWidget);
    expect((await firestore.collection('stations').get()).docs, hasLength(8));
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'Home opens with zero stations and unavailable prices on data failure',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      final preferences = await SharedPreferences.getInstance();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(preferences),
            transitDatasetProvider.overrideWith(
              (ref) async => throw StateError('Firestore unavailable'),
            ),
            localTransitDatasetProvider.overrideWith(
              (ref) async => throw StateError('Firestore unavailable'),
            ),
            homeNearestStationsProvider.overrideWith(
              (ref) async => throw StateError('Firestore unavailable'),
            ),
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
        find.byKey(const ValueKey('home-nearest-empty-action')),
        findsOneWidget,
      );
      expect(find.text('Price not available'), findsWidgets);
      expect(
        find.text('Please check your internet connection and try again.'),
        findsNothing,
      );
      expect(find.byType(HomeScreen), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('Map reports all 415 stations from FINAL', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          connectivityProvider.overrideWith((ref) => Stream.value(false)),
          mapTransitDatasetProvider.overrideWith((ref) async => dataset),
          mapReferenceDatasetProvider.overrideWith((ref) async => dataset),
          stationRatingsProvider.overrideWith(
            (ref) async => <String, StationRatingSummary>{},
          ),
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

    expect(find.text('415 stations'), findsOneWidget);
    expect(find.textContaining('OpenStreetMap'), findsNothing);
    expect(find.text('Unnamed station'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
