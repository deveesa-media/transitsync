import 'dart:async';
import 'dart:io';

import 'package:app/core/models/backend_trip.dart';
import 'package:app/core/models/enums.dart';
import 'package:app/core/models/localized_text.dart';
import 'package:app/core/models/network.dart';
import 'package:app/core/models/trip.dart';
import 'package:app/core/models/transit_data.dart';
import 'package:app/core/providers/settings_provider.dart';
import 'package:app/core/providers/connectivity_provider.dart';
import 'package:app/core/providers/transit_data_provider.dart';
import 'package:app/core/providers/transit_providers.dart';
import 'package:app/core/services/trips_api_service.dart';
import 'package:app/core/theme/app_theme.dart';
import 'package:app/l10n/generated/app_localizations.dart';
import 'package:app/passenger/screens/results_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const query = TripQuery(fromId: 'M1-Shohadaa', toId: 'ENR-SIDI-GABER');

  testWidgets('shows OSM stations and admin schedule notice without trips', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          backendTripsProvider(query)
              .overrideWith((ref) async => <BackendTrip>[]),
          stationsProvider.overrideWith((ref) async => const <Station>[]),
          localTransitDatasetProvider.overrideWith(
            (ref) async => TransitDataset(
              meta: const TransitMeta(
                schemaVersion: '1.0.0',
                datasetId: 'results-test',
                generatedAt: '2026-11-26T00:00:00Z',
                sources: [],
                stationCount: 1,
                lineCount: 0,
                routeCount: 0,
              ),
              stations: const [
                TransitStation(
                  id: 'osm-test-luxor',
                  nameAr: 'الأقصر',
                  nameEn: 'Luxor',
                  city: 'Luxor',
                  country: 'EG',
                  lat: 25.6872,
                  lng: 32.6396,
                  types: [TransportType.train],
                  source: DataSource.osm,
                ),
              ],
              lines: const [],
              routes: const [],
            ),
          ),
        ],
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          locale: const Locale('ar'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const ResultsScreen(query: query),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('المواعيد هتتضاف من الأدمن'), findsOneWidget);
    expect(find.text('محطات OSM'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('الأقصر'), 300);
    expect(find.text('الأقصر'), findsOneWidget);
  });

  testWidgets('shows the admin schedule notice for an empty metro route', (
    tester,
  ) async {
    const metroQuery = TripQuery(fromId: 'M1-Shohadaa', toId: 'M1-Ain-Helwan');

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          backendTripsProvider(metroQuery)
              .overrideWith((ref) async => <BackendTrip>[]),
          stationsProvider.overrideWith((ref) async => const <Station>[]),
        ],
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          locale: const Locale('ar'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const ResultsScreen(query: metroQuery),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('المواعيد هتتضاف من الأدمن'), findsOneWidget);
    expect(find.text('خطط لرحلة'), findsOneWidget);
  });

  testWidgets('keeps waiting beyond five seconds for the trips response', (
    tester,
  ) async {
    final pendingResponse = Completer<http.Response>();
    var attempts = 0;
    final client = MockClient((_) {
      attempts++;
      return pendingResponse.future;
    });

    addTearDown(client.close);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          passengerScheduleEventsProvider.overrideWith(
            (ref) => const Stream<int>.empty(),
          ),
          tripsApiServiceProvider.overrideWithValue(
            TripsApiService(client: client),
          ),
          stationsProvider.overrideWith((ref) async => const <Station>[]),
        ],
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          locale: const Locale('ar'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const ResultsScreen(query: query),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(seconds: 6));

    expect(attempts, greaterThan(0));
    expect(find.text('حدث خطأ ما'), findsNothing);
    pendingResponse.complete(http.Response('[]', 200));
    await tester.pumpAndSettle();
    expect(find.text('المواعيد هتتضاف من الأدمن'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('reports a backend error and retries the actual request', (
    tester,
  ) async {
    var attempts = 0;
    final client = MockClient((_) async {
      attempts++;
      return attempts == 1
          ? http.Response('backend error', 503)
          : http.Response('[]', 200);
    });
    addTearDown(client.close);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          passengerScheduleEventsProvider.overrideWith(
            (ref) => const Stream<int>.empty(),
          ),
          tripsApiServiceProvider.overrideWithValue(
            TripsApiService(client: client),
          ),
          connectivityProvider.overrideWith((ref) => Stream<bool>.value(true)),
          stationsProvider.overrideWith((ref) async => const <Station>[]),
        ],
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          locale: const Locale('ar'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const ResultsScreen(query: query),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.pump();
    await tester.pumpAndSettle();
    expect(find.text('أعاد خادم الرحلات خطأ. حاول مرة أخرى.'), findsOneWidget);
    await tester.tap(find.text('حاول مرة أخرى'));
    await tester.pumpAndSettle();

    expect(attempts, 2);
    expect(find.text('المواعيد هتتضاف من الأدمن'), findsOneWidget);
  });

  testWidgets('shows offline messaging only when connectivity is down', (
    tester,
  ) async {
    final client = MockClient((_) async {
      throw const SocketException('network unavailable');
    });
    addTearDown(client.close);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          passengerScheduleEventsProvider.overrideWith(
            (ref) => const Stream<int>.empty(),
          ),
          tripsApiServiceProvider.overrideWithValue(
            TripsApiService(client: client),
          ),
          connectivityProvider.overrideWith((ref) => Stream<bool>.value(false)),
          stationsProvider.overrideWith((ref) async => const <Station>[]),
        ],
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          locale: const Locale('ar'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const ResultsScreen(query: query),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.pump();
    await tester.pumpAndSettle();

    expect(
      find.text('تأكد من اتصالك بالإنترنت ثم حاول مرة أخرى.'),
      findsOneWidget,
    );
  });

  testWidgets('refreshes passenger trips when a schedule changes live', (
    tester,
  ) async {
    const liveQuery = TripQuery(fromId: 'A', toId: 'B');
    final scheduleChanges = StreamController<int>();
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    var attempts = 0;
    addTearDown(scheduleChanges.close);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          backendTripsProvider(liveQuery).overrideWith((ref) async {
            ref.watch(passengerScheduleEventsProvider);
            attempts++;
            return attempts == 1
                ? <BackendTrip>[]
                : const [
                    BackendTrip(
                      fromCode: 'A',
                      fromNameAr: 'مغاغة',
                      toCode: 'B',
                      toNameAr: 'القاهرة',
                      line: 'train',
                      durationMin: 120,
                      transfers: 0,
                      departureTime: '11:00',
                    ),
                  ];
          }),
          passengerScheduleEventsProvider.overrideWith(
            (ref) => scheduleChanges.stream,
          ),
          stationsProvider.overrideWith((ref) async => const <Station>[]),
          sharedPreferencesProvider.overrideWithValue(preferences),
        ],
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          locale: const Locale('ar'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const ResultsScreen(query: liveQuery),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(attempts, 1);
    expect(find.text('المواعيد هتتضاف من الأدمن'), findsOneWidget);

    scheduleChanges.add(1);
    await tester.pump();
    await tester.pumpAndSettle();

    expect(attempts, 2);
    expect(find.text('من مغاغة إلى القاهرة'), findsOneWidget);
  });

  testWidgets('recognizes ENR train station IDs in app queries', (
    tester,
  ) async {
    const trainStationId = 'osm-node-3605745439';
    const enrQuery = TripQuery(fromId: 'M1-Shohadaa', toId: trainStationId);
    const station = Station(
      id: trainStationId,
      name: LocalizedText({'en': 'Sidi Gaber Train Station'}),
      governorateId: 'alexandria',
      modes: [TransitMode.train],
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          backendTripsProvider(enrQuery)
              .overrideWith((ref) async => <BackendTrip>[]),
          stationsProvider.overrideWith((ref) async => const [station]),
        ],
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          locale: const Locale('ar'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const ResultsScreen(query: enrQuery),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('المواعيد هتتضاف من الأدمن'), findsOneWidget);
  });

  testWidgets('displays the journey fields returned by the endpoint', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    const trip = BackendTrip(
      fromCode: 'M1-Shohadaa',
      fromNameAr: 'الشهداء',
      toCode: 'ENR-SIDI-GABER',
      toNameAr: 'سيدي جابر',
      line: 'M1',
      durationMin: 45,
      transfers: 1,
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          backendTripsProvider(query).overrideWith((ref) async => const [trip]),
          stationsProvider.overrideWith((ref) async => const <Station>[]),
          sharedPreferencesProvider.overrideWithValue(preferences),
        ],
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          locale: const Locale('ar'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const ResultsScreen(query: query),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('من الشهداء إلى سيدي جابر'), findsOneWidget);
    expect(find.text('M1'), findsOneWidget);
    expect(find.text('المدة: 45 دقيقة'), findsOneWidget);
    expect(find.text('عرض على الخريطة'), findsNWidgets(2));
    expect(find.text('تغيير واحد'), findsOneWidget);
    expect(
      find.text('مواعيد من جداول تاريخية - قد تختلف عن جدول اليوم'),
      findsOneWidget,
    );
  });

  testWidgets('filters journeys by Arabic station name', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    const matchingTrip = BackendTrip(
      fromCode: 'M1-Shohadaa',
      fromNameAr: 'الشهداء',
      toCode: 'ENR-SIDI-GABER',
      toNameAr: 'سيدي جابر',
      line: 'M1',
      durationMin: 45,
      transfers: 1,
    );
    const otherTrip = BackendTrip(
      fromCode: 'M1-Ain-Helwan',
      fromNameAr: 'عين حلوان',
      toCode: 'ENR-SIDI-GABER',
      toNameAr: 'سيدي جابر',
      line: 'M1',
      durationMin: 50,
      transfers: 1,
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          backendTripsProvider(query)
              .overrideWith((ref) async => const [otherTrip, matchingTrip]),
          stationsProvider.overrideWith((ref) async => const <Station>[]),
          sharedPreferencesProvider.overrideWithValue(preferences),
        ],
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          locale: const Locale('ar'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const ResultsScreen(query: query),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'شهداء');
    await tester.pumpAndSettle();

    expect(find.text('من الشهداء إلى سيدي جابر'), findsOneWidget);
    expect(find.text('عين حلوان → سيدي جابر'), findsNothing);
  });

  testWidgets('sorts journeys by the next departure time', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    const timedQuery = TripQuery(
      fromId: 'M1-Shohadaa',
      toId: 'ENR-SIDI-GABER',
      departMinuteOfDay: 8 * 60,
    );
    const laterTrip = BackendTrip(
      fromCode: 'M1-Shohadaa',
      fromNameAr: 'الشهداء',
      toCode: 'ENR-SIDI-GABER',
      toNameAr: 'سيدي جابر',
      line: 'M1',
      durationMin: 45,
      transfers: 1,
      departureTime: '09:00',
    );
    const nearerTrip = BackendTrip(
      fromCode: 'M1-Shohadaa',
      fromNameAr: 'الشهداء',
      toCode: 'ENR-SIDI-GABER',
      toNameAr: 'سيدي جابر',
      line: 'M1',
      durationMin: 45,
      transfers: 1,
      departureTime: '08:30',
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          backendTripsProvider(timedQuery)
              .overrideWith((ref) async => const [laterTrip, nearerTrip]),
          stationsProvider.overrideWith((ref) async => const <Station>[]),
          sharedPreferencesProvider.overrideWithValue(preferences),
        ],
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          locale: const Locale('ar'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const ResultsScreen(query: timedQuery),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final nearerDeparture = find.text('وقت القيام: 08:30');
    final laterDeparture = find.text('وقت القيام: 09:00');
    expect(nearerDeparture, findsOneWidget);
    expect(laterDeparture, findsOneWidget);
    expect(
      tester.getTopLeft(nearerDeparture).dy,
      lessThan(tester.getTopLeft(laterDeparture).dy),
    );
  });
}
