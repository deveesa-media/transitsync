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

  testWidgets('missing station IDs show a recovery action without loading', (
    tester,
  ) async {
    const invalidQuery = TripQuery(fromId: '', toId: '');
    var requests = 0;

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          backendTripsProvider(invalidQuery).overrideWith((ref) async {
            requests++;
            return <BackendTrip>[];
          }),
        ],
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          locale: const Locale('ar'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const ResultsScreen(query: invalidQuery),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final l10n = AppLocalizations.of(
      tester.element(find.byType(ResultsScreen)),
    );
    expect(find.text(l10n.chooseBothPlaces), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(requests, 0);
  });

  testWidgets('train plan resolves selected stations without trip loading', (
    tester,
  ) async {
    const from = Station(
      id: 'enr-cairo-aswan-015',
      name: LocalizedText({'ar': 'مغاغة'}),
      governorateId: 'minya',
      modes: [TransitMode.train],
    );
    const to = Station(
      id: 'enr-cairo-aswan-022',
      name: LocalizedText({'ar': 'المنيا'}),
      governorateId: 'minya',
      modes: [TransitMode.train],
    );
    const trainQuery = TripQuery(
      fromId: 'enr-cairo-aswan-015',
      toId: 'enr-cairo-aswan-022',
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          stationsProvider.overrideWith((ref) async => const [from, to]),
        ],
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          locale: const Locale('ar'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const ResultsScreen(query: trainQuery, trainMode: true),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('من: مغاغة'), findsOneWidget);
    expect(find.text('إلى: المنيا'), findsOneWidget);
    expect(find.text('جار التحميل'), findsNothing);
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });

  testWidgets('Abu Qir to Al-Fant shows an approximate Cairo transfer route', (
    tester,
  ) async {
    const abuQir = Station(
      id: 'enr-alexandria-abu-qir-086',
      name: LocalizedText({'ar': 'أبو قير'}),
      governorateId: 'alexandria',
      latitude: 31.32,
      longitude: 30.065,
      modes: [TransitMode.train],
    );
    const sidiGaber = Station(
      id: 'enr-alexandria-abu-qir-074',
      name: LocalizedText({'ar': 'سيدي جابر'}),
      governorateId: 'alexandria',
      latitude: 31.22,
      longitude: 29.942,
      modes: [TransitMode.train],
    );
    const alexandriaTerminus = Station(
      id: 'enr-alexandria-abu-qir-071',
      name: LocalizedText({'ar': 'محطة مصر'}),
      governorateId: 'alexandria',
      latitude: 31.193,
      longitude: 29.907,
      modes: [TransitMode.train],
    );
    const cairo = Station(
      id: 'enr-cairo-aswan-001',
      name: LocalizedText({'ar': 'القاهرة'}),
      governorateId: 'cairo',
      latitude: 30.0626,
      longitude: 31.2469,
      modes: [TransitMode.train],
    );
    const giza = Station(
      id: 'enr-cairo-aswan-003',
      name: LocalizedText({'ar': 'الجيزة'}),
      governorateId: 'giza',
      latitude: 30.01,
      longitude: 31.208,
      modes: [TransitMode.train],
    );
    const beniSuef = Station(
      id: 'enr-cairo-aswan-010',
      name: LocalizedText({'ar': 'بني سويف'}),
      governorateId: 'beni-suef',
      latitude: 29.067,
      longitude: 31.099,
      modes: [TransitMode.train],
    );
    const alFant = Station(
      id: 'enr-cairo-aswan-014',
      name: LocalizedText({'ar': 'الفنت'}),
      governorateId: 'beni-suef',
      latitude: 28.7,
      longitude: 30.872,
      modes: [TransitMode.train],
    );
    const tripQuery = TripQuery(
      fromId: 'enr-alexandria-abu-qir-086',
      toId: 'enr-cairo-aswan-014',
    );
    final stations = [
      abuQir,
      sidiGaber,
      alexandriaTerminus,
      cairo,
      giza,
      beniSuef,
      alFant,
    ];

    await tester.pumpWidget(
      ProviderScope(
        overrides: [stationsProvider.overrideWith((ref) async => stations)],
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          locale: const Locale('ar'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const ResultsScreen(query: tripQuery, trainMode: true),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('رحلة بتحويلة واحدة'), findsOneWidget);
    expect(find.text('مواعيد تقريبية - تحقق من المحطة'), findsOneWidget);
    expect(find.text('التحويلة في القاهرة'), findsOneWidget);
    expect(find.textContaining('المدة التقديرية: نحو'), findsOneWidget);
    expect(
      find.text('لا توجد مواعيد قطارات موثقة لهذه الرحلة حالياً.'),
      findsNothing,
    );
    await tester.scrollUntilVisible(find.text('سيدي جابر'), 250);
    expect(find.text('سيدي جابر'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('الجيزة'), 250);
    expect(find.text('الجيزة'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('بني سويف'), 250);
    expect(find.text('بني سويف'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('الفنت'), 250);
    expect(find.text('الفنت'), findsOneWidget);
  });

  testWidgets(
    'approximate train card text contrasts in light and dark themes',
    (tester) async {
      const from = Station(
        id: 'enr-cairo-aswan-016',
        name: LocalizedText({'ar': 'أبا الوقف'}),
        governorateId: 'minya',
        latitude: 28.57,
        longitude: 30.796,
        modes: [TransitMode.train],
      );
      const to = Station(
        id: 'enr-cairo-aswan-028',
        name: LocalizedText({'ar': 'بني قرة'}),
        governorateId: 'assiut',
        latitude: 27.33,
        longitude: 30.83,
        modes: [TransitMode.train],
      );
      const trainQuery = TripQuery(
        fromId: 'enr-cairo-aswan-016',
        toId: 'enr-cairo-aswan-028',
      );
      const cardTextFinders = [
        ValueKey<String>('approximate_train_route_type'),
        ValueKey<String>('approximate_train_duration'),
      ];

      for (final theme in [AppTheme.lightTheme, AppTheme.darkTheme]) {
        final isDark = theme.brightness == Brightness.dark;
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              stationsProvider.overrideWith((ref) async => const [from, to]),
            ],
            child: MaterialApp(
              theme: theme,
              locale: const Locale('ar'),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: const ResultsScreen(query: trainQuery, trainMode: true),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final textFinders = [
          find.text('رحلة قطار تقريبية'),
          find.byKey(cardTextFinders[0]),
          find.text('من: أبا الوقف'),
          find.text('إلى: بني قرة'),
          find.text('مواعيد تقريبية - تحقق من المحطة'),
          find.byKey(cardTextFinders[1]),
          find.text('الجزء 1: أبا الوقف إلى بني قرة'),
          find.text('أبا الوقف'),
          find.text('بني قرة'),
        ];
        for (final finder in textFinders) {
          expect(finder, findsOneWidget);
          final textColor = tester.widget<Text>(finder).style?.color;
          expect(textColor, theme.colorScheme.onSurface);
          if (isDark) {
            expect(textColor, isNot(Colors.black));
            expect(textColor!.computeLuminance(), greaterThan(0.75));
          } else {
            expect(textColor!.computeLuminance(), lessThan(0.15));
          }
        }

        expect(theme.cardColor, isDark ? AppColors.cardDark : AppColors.card);
      }
    },
  );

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
