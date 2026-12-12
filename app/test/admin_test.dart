import 'dart:convert';

import 'package:app/admin/auth_provider.dart';
import 'package:app/admin/firestore_admin_provider.dart';
import 'package:app/admin/firestore_admin_service.dart';
import 'package:app/admin/screens/fares_screen.dart';
import 'package:app/admin/screens/login_screen.dart';
import 'package:app/admin/screens/pending_coordinates_screen.dart';
import 'package:app/admin/screens/prices_screen.dart';
import 'package:app/admin/screens/schedules_screen.dart';
import 'package:app/admin/screens/stations_screen.dart';
import 'package:app/admin/screens/transport_settings_screen.dart';
import 'package:app/core/data/transport_mode_settings_service.dart';
import 'package:app/core/data/firestore_transit_service.dart';
import 'package:app/core/models/transport_mode_settings.dart';
import 'package:app/core/models/transit_data.dart';
import 'package:app/core/providers/firestore_fares_provider.dart';
import 'package:app/core/providers/transit_data_provider.dart';
import 'package:app/core/providers/transport_mode_settings_provider.dart';
import 'package:app/admin/screens/users_screen.dart';
import 'package:app/core/localization/app_languages.dart';
import 'package:app/data/real_stations.dart';
import 'package:app/l10n/generated/app_localizations.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  setUpAll(() {
    TestWidgetsFlutterBinding.ensureInitialized();
  });

  test('loads the real Cairo Metro station data for all three lines', () {
    expect(realMetroLines, hasLength(3));
    expect(realCairoMetroStations, hasLength(84));
    expect(
      realCairoMetroStations.where((station) => station.lineId == 'm1'),
      hasLength(35),
    );
    expect(
      realCairoMetroStations.where((station) => station.lineId == 'm2'),
      hasLength(20),
    );
    expect(
      realCairoMetroStations.where((station) => station.lineId == 'm3'),
      hasLength(29),
    );
    expect(realCairoMetroStations.first.name, 'Helwan');
    expect(
      realCairoMetroStations.any(
        (station) => station.name == 'Shubra El-Kheima',
      ),
      isTrue,
    );
    expect(
      realCairoMetroStations.any((station) => station.name == 'Adly Mansour'),
      isTrue,
    );
  });

  test('extracts coordinates from full Google Maps links only', () {
    expect(
      coordinatesFromGoogleMapsUrl(
        'https://www.google.com/maps/place/Station/@30.0444,31.2357,17z',
      ),
      {'lat': 30.0444, 'lng': 31.2357},
    );
    expect(
      coordinatesFromGoogleMapsUrl(
        'https://maps.google.com/?q=30.0444,31.2357',
      ),
      {'lat': 30.0444, 'lng': 31.2357},
    );
    expect(
      coordinatesFromGoogleMapsUrl('https://maps.app.goo.gl/short-link'),
      isNull,
    );
    expect(
      coordinatesFromGoogleMapsUrl(
        'https://evilgoogle.com/maps/@30.0444,31.2357,17z',
      ),
      isNull,
    );
    expect(
      coordinatesFromGoogleMapsUrl('https://www.google.com/maps/@91,31,17z'),
      isNull,
    );
  });

  testWidgets('pending-coordinate screen saves parsed coordinates', (
    tester,
  ) async {
    final service = _FakeFirestoreAdminService(
      stations: const [
        AdminStationRecord(
          id: 'pending-1',
          name: 'محطة تحتاج إحداثيات',
          lineId: 'line-1',
          lat: null,
          lng: null,
          order: 1,
          isActive: true,
        ),
      ],
      lines: const [],
    );
    final container = ProviderContainer(
      overrides: [firestoreAdminServiceProvider.overrideWithValue(service)],
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(
          home: Scaffold(body: PendingCoordinatesScreen()),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('المحطات الناقصة احداثيات'), findsOneWidget);
    expect(find.text('محطة تحتاج إحداثيات'), findsOneWidget);

    await tester.enterText(
      find.byKey(const ValueKey<String>('pending_coordinate_link_pending-1')),
      'https://www.google.com/maps/@30.0444,31.2357,17z',
    );
    await tester.tap(
      find.byKey(const ValueKey<String>('pending_coordinate_save_pending-1')),
    );
    await tester.pumpAndSettle();

    expect(service.savedExistingId, 'pending-1');
    expect(service.savedStation?.lat, 30.0444);
    expect(service.savedStation?.lng, 31.2357);
    expect(service.savedStation?.coordPending, isFalse);
    expect(
      service.savedStation?.toFirestore(),
      containsPair('coord_pending', false),
    );
  });

  testWidgets('station edits persist through the Firestore service', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final service = _FakeFirestoreAdminService(
      stations: const [
        AdminStationRecord(
          id: 'station-1',
          name: 'Station',
          englishName: 'Samalut',
          lineId: 'line-1',
          lat: 30,
          lng: 31,
          order: 1,
          isActive: true,
          region: 'إقليم جنوب الصعيد والبحر الأحمر',
          governorate: 'أسوان',
          city: 'أسوان',
        ),
        AdminStationRecord(
          id: 'station-2',
          name: 'محطة دراو',
          englishName: 'Daraw',
          lineId: 'line-2',
          lat: null,
          lng: null,
          order: 2,
          isActive: true,
          region: 'إقليم جنوب الصعيد والبحر الأحمر',
          governorate: 'أسوان',
          city: '',
        ),
        AdminStationRecord(
          id: 'station-3',
          name: 'أبو قرقاص',
          lineId: 'line-1',
          lat: 27.18,
          lng: 30.82,
          order: 3,
          isActive: true,
        ),
        AdminStationRecord(
          id: 'station-4',
          name: 'بني مزار',
          lineId: 'line-1',
          lat: 28.5,
          lng: 30.8,
          order: 4,
          isActive: true,
        ),
        AdminStationRecord(
          id: 'station-5',
          name: 'أسيوط',
          lineId: 'line-1',
          lat: 27.18,
          lng: 31.18,
          order: 5,
          isActive: true,
        ),
      ],
      lines: const [
        AdminLineRecord(
          id: 'line-1',
          name: 'Line 1',
          mode: 'train',
          color: '#000000',
          isActive: true,
        ),
        AdminLineRecord(
          id: 'line-2',
          name: 'Line 2',
          mode: 'train',
          color: '#000000',
          isActive: true,
        ),
      ],
    );
    final container = ProviderContainer(
      overrides: [
        adminAuthProvider.overrideWith(_TestAdminAuthNotifier.new),
        firestoreAdminServiceProvider.overrideWithValue(service),
      ],
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: appSupportedLocales,
          home: Scaffold(body: StationsScreen()),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.byKey(const ValueKey<String>('admin_complete_missing_stations')),
      findsNothing,
    );

    expect(find.text('تم العثور على 5 محطة'), findsOneWidget);
    await tester.enterText(
      find.byKey(const ValueKey<String>('admin_station_search')),
      'samalut',
    );
    await tester.pumpAndSettle();
    expect(find.text('تم العثور على 1 محطة'), findsOneWidget);
    expect(
      find.byKey(const ValueKey<String>('admin_station_station-1')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey<String>('admin_station_station-2')),
      findsNothing,
    );
    expect(
      find.byKey(const ValueKey<String>('admin_station_search_clear')),
      findsOneWidget,
    );
    await tester.tap(
      find.byKey(const ValueKey<String>('admin_station_search_clear')),
    );
    await tester.pumpAndSettle();
    expect(find.text('تم العثور على 5 محطة'), findsOneWidget);
    for (final (query, stationId) in [
      ('ابوقر', 'station-3'),
      ('بنى مزار', 'station-4'),
      ('اسيوط', 'station-5'),
    ]) {
      await tester.enterText(
        find.byKey(const ValueKey<String>('admin_station_search')),
        query,
      );
      await tester.pumpAndSettle();
      expect(find.text('تم العثور على 1 محطة'), findsOneWidget);
      expect(
        find.byKey(ValueKey<String>('admin_station_$stationId')),
        findsOneWidget,
      );
      await tester.tap(
        find.byKey(const ValueKey<String>('admin_station_search_clear')),
      );
      await tester.pumpAndSettle();
    }
    await tester.enterText(
      find.byKey(const ValueKey<String>('admin_station_search')),
      'دراو',
    );
    await tester.pumpAndSettle();
    expect(find.text('تم العثور على 1 محطة'), findsOneWidget);
    expect(
      find.byKey(const ValueKey<String>('admin_station_station-2')),
      findsOneWidget,
    );
    await tester.tap(
      find.byKey(const ValueKey<String>('admin_station_search_clear')),
    );
    await tester.pumpAndSettle();

    final lineFilter = tester.widget<DropdownButtonFormField<String?>>(
      find.byKey(const ValueKey<String>('admin_station_line_filter')),
    );
    lineFilter.onChanged?.call('line-2');
    await tester.pumpAndSettle();
    expect(find.text('تم العثور على 1 محطة'), findsOneWidget);
    expect(
      find.byKey(const ValueKey<String>('admin_station_station-1')),
      findsNothing,
    );
    expect(
      find.byKey(const ValueKey<String>('admin_station_station-2')),
      findsOneWidget,
    );
    await tester.enterText(
      find.byKey(const ValueKey<String>('admin_station_search')),
      'samalut',
    );
    await tester.pumpAndSettle();
    expect(find.text('تم العثور على 0 محطة'), findsOneWidget);
    await tester.tap(
      find.byKey(const ValueKey<String>('admin_station_search_clear')),
    );
    await tester.pumpAndSettle();
    tester
        .widget<DropdownButtonFormField<String?>>(
          find.byKey(const ValueKey<String>('admin_station_line_filter')),
        )
        .onChanged
        ?.call(null);
    await tester.pumpAndSettle();

    expect(find.text('أسوان'), findsNWidgets(2));
    await tester.tap(
      find.byKey(const ValueKey<String>('admin_station_edit_station-1')),
    );
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey<String>('admin_station_region')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey<String>('admin_station_governorate')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey<String>('admin_station_city')),
      findsOneWidget,
    );
    expect(find.text('إقليم جنوب الصعيد والبحر الأحمر'), findsOneWidget);
    expect(find.text('أسوان'), findsWidgets);
    await tester.enterText(find.byType(TextFormField).first, 'Updated Station');
    await tester.enterText(
      find.byKey(const ValueKey<String>('admin_station_city')),
      'دراو',
    );
    await tester.tap(find.byKey(const ValueKey<String>('admin_station_save')));
    await tester.pumpAndSettle();

    expect(service.savedStation?.name, 'Updated Station');
    expect(service.savedExistingId, 'station-1');
    expect(service.savedStation?.region, 'إقليم جنوب الصعيد والبحر الأحمر');
    expect(service.savedStation?.governorate, 'أسوان');
    expect(service.savedStation?.city, 'دراو');
    expect(
      service.savedStation?.toFirestore(),
      containsPair('lineId', 'line-1'),
    );
    expect(service.savedStation?.toFirestore(), containsPair('lat', 30));
    expect(service.savedStation?.toFirestore(), containsPair('lng', 31));
    expect(service.savedStation?.toFirestore(), containsPair('order', 1));
    expect(service.savedStation?.toFirestore(), containsPair('isActive', true));
    expect(tester.takeException(), isNull);

    await tester.tap(
      find.byKey(const ValueKey<String>('admin_station_edit_station-2')),
    );
    await tester.pumpAndSettle();
    expect(find.text('سيتم استخدام موقع تقريبي'), findsNothing);
    await tester.tap(
      find.text(
        AppLocalizations.of(tester.element(find.byType(StationsScreen))).cancel,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(
      find.byKey(const ValueKey<String>('admin_station_edit_station-2')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey<String>('admin_station_save')));
    await tester.pumpAndSettle();
    expect(find.text('ادخل احداثيات المحطة الدقيقة'), findsNWidgets(2));
    expect(service.savedStation?.id, 'station-1');
    await tester.enterText(
      find.byKey(const ValueKey<String>('admin_station_latitude')),
      '24.405',
    );
    await tester.enterText(
      find.byKey(const ValueKey<String>('admin_station_longitude')),
      '32.927',
    );
    await tester.tap(find.byKey(const ValueKey<String>('admin_station_save')));
    await tester.pumpAndSettle();
    expect(service.savedStation?.id, 'station-2');
    expect(service.savedStation?.lat, 24.405);
    expect(service.savedStation?.lng, 32.927);
    expect(service.savedStation?.city, 'أسوان');
  });

  testWidgets('prices screen saves inline price changes with fare metadata', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final fare = TransitFare(
      id: 'fare-1',
      fromGovernorateId: 'cairo',
      toGovernorateId: 'minya',
      fromNameAr: 'القاهرة',
      toNameAr: 'المنيا',
      mode: 'train',
      grade: 'First',
      price: 25,
      fareDate: DateTime.utc(2026, 3, 1),
      sourceUrl: 'https://example.com/fare',
      updatedBy: 'original-admin',
      updatedAt: DateTime.utc(2026, 3, 1),
    );
    final service = _FakeTransitFirestoreSource(fare);
    final container = ProviderContainer(
      overrides: [
        adminAuthProvider.overrideWith(_TestAdminAuthNotifier.new),
        firestoreTransitServiceProvider.overrideWithValue(service),
        adminFaresProvider.overrideWith((ref) => Stream.value([fare])),
      ],
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: appSupportedLocales,
          home: Scaffold(body: PricesScreen()),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const ValueKey<String>('admin_price_amount_fare-1')),
      '31.50',
    );
    await tester.tap(
      find.byKey(const ValueKey<String>('admin_price_save_fare-1')),
    );
    await tester.pumpAndSettle();

    expect(service.savedFare?['price'], 31.5);
    expect(service.savedFare?['fromGovernorateId'], 'cairo');
    expect(service.savedFare?['toGovernorateId'], 'minya');
    expect(service.savedFare?['sourceUrl'], 'https://example.com/fare');
    expect(service.savedFare?['changedBy'], 'test-admin');
  });

  testWidgets('demo mode displays Firestore prices without edit controls', (
    tester,
  ) async {
    final fare = TransitFare(
      id: 'fare-demo',
      fromGovernorateId: 'minya',
      toGovernorateId: 'cairo',
      fromNameAr: 'المنيا',
      toNameAr: 'القاهرة',
      mode: 'train',
      grade: 'First',
      price: 42,
      fareDate: DateTime.utc(2026, 12, 1),
      sourceUrl: 'https://example.com/fare',
      updatedBy: 'admin',
      updatedAt: DateTime.utc(2026, 12, 1),
    );
    final container = ProviderContainer(
      overrides: [
        firestoreTransitServiceProvider.overrideWithValue(
          _FakeTransitFirestoreSource(fare),
        ),
        adminFaresProvider.overrideWith((ref) => Stream.value([fare])),
      ],
    );
    container.read(adminDemoModeProvider.notifier).enterDemoMode();
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: appSupportedLocales,
          home: Scaffold(body: PricesScreen()),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('42.00'), findsOneWidget);
    expect(find.byKey(const ValueKey<String>('admin_add_price')), findsNothing);
    expect(
      find.byKey(const ValueKey<String>('admin_price_inline_fare-demo')),
      findsNothing,
    );
    expect(
      find.byKey(const ValueKey<String>('admin_price_edit_fare-demo')),
      findsNothing,
    );
  });

  testWidgets('fares screen creates a fare and refreshes from backend', (
    tester,
  ) async {
    const token = 'backend-admin-token';
    final fares = <Map<String, Object?>>[];
    http.Request? createRequest;
    final client = MockClient((request) async {
      if (request.url.path == '/api/admin/events') {
        return http.Response('{"events":[]}', 200);
      }
      if (request.method == 'GET' && request.url.path == '/api/fares') {
        return http.Response(jsonEncode({'items': fares}), 200);
      }
      if (request.method == 'POST' && request.url.path == '/api/admin/fares') {
        createRequest = request;
        final body = jsonDecode(request.body) as Map<String, Object?>;
        final fare = {
          ...body,
          'id': 'fare-1',
          'updated_at': '2026-03-27T00:00:00Z',
        };
        fares.add(fare);
        return http.Response(jsonEncode(fare), 201);
      }
      return http.Response('{"detail":"Unexpected request"}', 404);
    });
    final container = ProviderContainer(
      overrides: [
        adminAuthHttpClientProvider.overrideWithValue(client),
        adminAuthProvider.overrideWith(_TestAdminAuthNotifier.new),
      ],
    );
    addTearDown(container.dispose);
    addTearDown(client.close);
    await container
        .read(adminAuthProvider.notifier)
        .signIn('', '', apiToken: token);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: appSupportedLocales,
          home: Scaffold(body: FaresScreen()),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey<String>('admin_add_fare_band')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey<String>('admin_fare_mode')),
      'Metro',
    );
    await tester.enterText(
      find.byKey(const ValueKey<String>('admin_fare_min_stations')),
      '1',
    );
    await tester.enterText(
      find.byKey(const ValueKey<String>('admin_fare_max_stations')),
      '9',
    );
    await tester.enterText(
      find.byKey(const ValueKey<String>('admin_fare_price')),
      '10',
    );
    await tester.enterText(
      find.byKey(const ValueKey<String>('admin_fare_source')),
      'Official source',
    );
    await tester.tap(find.byKey(const ValueKey<String>('admin_fare_save')));
    await tester.pumpAndSettle();

    expect(createRequest?.headers['authorization'], 'Bearer $token');
    final body = jsonDecode(createRequest!.body) as Map<String, dynamic>;
    expect(body['mode'], 'Metro');
    expect(body['min_stations'], 1);
    expect(body['max_stations'], 9);
    expect(body['price_egp'], 10);
    expect(find.text('Metro'), findsOneWidget);
    expect(find.text('Official source'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('schedule screen loads schedule records from backend', (
    tester,
  ) async {
    const token = 'backend-admin-token';
    final client = MockClient((request) async {
      if (request.url.path == '/api/admin/events') {
        return http.Response('{"events":[]}', 200);
      }
      if (request.method == 'GET' && request.url.path == '/api/schedules') {
        return http.Response.bytes(
          utf8.encode(
            jsonEncode({
              'items': [
                {
                  'id': 'schedule-1',
                  'mode': 'Metro',
                  'line': 'Line 1',
                  'first_trip': '05:15',
                  'last_trip': '00:30',
                  'frequency_peak_min': 3,
                  'frequency_offpeak_min': 5,
                  'notes': 'Helwan - New Marg',
                  'updated_at': '2026-03-27T00:00:00Z',
                },
              ],
            }),
          ),
          200,
        );
      }
      return http.Response('{"detail":"Unexpected request"}', 404);
    });
    final container = ProviderContainer(
      overrides: [
        adminAuthHttpClientProvider.overrideWithValue(client),
        adminAuthProvider.overrideWith(_TestAdminAuthNotifier.new),
      ],
    );
    addTearDown(container.dispose);
    addTearDown(client.close);
    await container
        .read(adminAuthProvider.notifier)
        .signIn('', '', apiToken: token);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: appSupportedLocales,
          home: Scaffold(body: SchedulesScreen()),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Metro'), findsOneWidget);
    expect(find.text('Line 1'), findsOneWidget);
    expect(find.text('05:15'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('users page shows only the honest backend-pending empty state', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: appSupportedLocales,
        home: UsersScreen(),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.text(
        'No users yet. User accounts will appear after the backend is connected.',
      ),
      findsOneWidget,
    );
    expect(find.textContaining('User 1'), findsNothing);
  });

  testWidgets('admin login only requests Firebase email and password', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          adminFirebaseInitializationProvider.overrideWithValue(
            const AsyncData<void>(null),
          ),
        ],
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: appSupportedLocales,
          home: LoginScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('admin_login_email')), findsOneWidget);
    expect(find.byKey(const Key('admin_login_password')), findsOneWidget);
    expect(find.byKey(const Key('admin_login_api_token')), findsNothing);
  });

  testWidgets('demo admin replaces the login route without changing auth', (
    tester,
  ) async {
    final router = GoRouter(
      initialLocation: '/login',
      routes: [
        GoRoute(
          path: '/login',
          builder: (context, state) => const LoginScreen(),
        ),
        GoRoute(
          path: '/overview',
          builder: (context, state) =>
              const Scaffold(body: Text('Demo destination')),
        ),
      ],
    );
    addTearDown(router.dispose);
    final container = ProviderContainer(
      overrides: [
        adminFirebaseInitializationProvider.overrideWithValue(
          const AsyncData<void>(null),
        ),
      ],
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('admin_login_email')), findsOneWidget);
    expect(find.byKey(const Key('admin_login_password')), findsOneWidget);
    await tester.tap(find.byKey(const Key('admin_demo_login')));
    await tester.pumpAndSettle();

    expect(find.text('Demo destination'), findsOneWidget);
    expect(container.read(adminDemoModeProvider), isTrue);
    expect(container.read(adminAuthProvider), isFalse);
  });

  testWidgets('admin login waits for Firebase initialization', (tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: appSupportedLocales,
          home: LoginScreen(),
        ),
      ),
    );

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.byKey(const Key('admin_login_submit')), findsNothing);
  });

  testWidgets('admin login explains Firebase initialization errors', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          adminFirebaseInitializationProvider.overrideWithValue(
            AsyncError<void>(
              StateError('Firebase not configured'),
              StackTrace.empty,
            ),
          ),
        ],
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: appSupportedLocales,
          home: LoginScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.text(
        AppLocalizations.of(tester.element(find.byType(LoginScreen)))
            .adminFirebaseInitializationFailed,
      ),
      findsOneWidget,
    );
    expect(find.byKey(const Key('admin_login_submit')), findsNothing);
  });

  testWidgets('admin login shows UID, role, and document status on rejection', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          adminFirebaseInitializationProvider.overrideWithValue(
            const AsyncData<void>(null),
          ),
          adminAuthProvider.overrideWith(_RejectedAdminAuthNotifier.new),
        ],
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: appSupportedLocales,
          home: LoginScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('admin_login_email')),
      'admin@example.com',
    );
    await tester.enterText(
      find.byKey(const Key('admin_login_password')),
      'test-password',
    );
    await tester.tap(find.byKey(const Key('admin_login_submit')));
    await tester.pumpAndSettle();

    expect(
      find.text('UID: test-uid / role: admin / doc exists: true'),
      findsOneWidget,
    );
  });

  testWidgets('admin login explains Firestore authorization read failures', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          adminFirebaseInitializationProvider.overrideWithValue(
            const AsyncData<void>(null),
          ),
          adminAuthProvider.overrideWith(_LookupFailedAdminAuthNotifier.new),
        ],
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: appSupportedLocales,
          home: LoginScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('admin_login_email')),
      'admin@example.com',
    );
    await tester.enterText(
      find.byKey(const Key('admin_login_password')),
      'test-password',
    );
    await tester.tap(find.byKey(const Key('admin_login_submit')));
    await tester.pumpAndSettle();

    expect(
      find.text(
        'UID: test-uid / role: unavailable / '
        'doc exists: unknown / Firestore error: permission-denied',
      ),
      findsOneWidget,
    );
  });

  test('admin auth no longer retains a server API token', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    expect(container.read(adminAuthProvider.notifier).apiToken, isNull);
  });

  testWidgets('admin can change the Metro price and schedule settings', (
    tester,
  ) async {
    final store = _FakeTransportModeSettingsSource(
      settings: const [
        TransportModeSettings(
          transportType: TransportType.metro,
          priceEgp: 10,
          firstTrip: '05:00',
          lastTrip: '01:00',
          frequencyPeakMin: 3,
          frequencyOffpeakMin: 5,
        ),
      ],
    );
    final container = ProviderContainer(
      overrides: [
        adminAuthProvider.overrideWith(_TestAdminAuthNotifier.new),
        transportModeSettingsSourceProvider.overrideWithValue(store),
      ],
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(
          locale: Locale('ar'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: appSupportedLocales,
          home: Scaffold(body: TransportSettingsScreen()),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final priceField = find.byKey(
      const ValueKey<String>('transport-settings-price-metro'),
    );
    await tester.ensureVisible(priceField);
    await tester.enterText(priceField, '12');
    final saveButton = find.byKey(
      const ValueKey<String>('transport-settings-save-metro'),
    );
    await tester.ensureVisible(saveButton);
    await tester.tap(saveButton);
    await tester.pumpAndSettle();

    expect(store.savedSettings?.priceEgp, 12);
    expect(store.savedSettings?.firstTrip, '05:00');
    expect(store.savedSettings?.frequencyPeakMin, 3);
    expect(find.text('تم تحديث الإعدادات لـ ٢ محطة'), findsOneWidget);
  });
}

class _TestAdminAuthNotifier extends AdminAuthNotifier {
  String? _testApiToken;

  @override
  bool build() => false;

  @override
  Future<bool> signIn(String email, String password, {String? apiToken}) async {
    _testApiToken = apiToken;
    state = true;
    return true;
  }

  @override
  Future<void> signOut() async {
    state = false;
  }

  @override
  String? get apiToken => _testApiToken;

  @override
  String get currentAdminLabel => 'test-admin';
}

class _RejectedAdminAuthNotifier extends AdminAuthNotifier {
  @override
  bool build() => false;

  @override
  Future<bool> signIn(String email, String password, {String? apiToken}) async {
    throw const AdminNotAuthorizedException(
      uid: 'test-uid',
      role: 'admin',
      docExists: true,
    );
  }
}

class _LookupFailedAdminAuthNotifier extends AdminAuthNotifier {
  @override
  bool build() => false;

  @override
  Future<bool> signIn(String email, String password, {String? apiToken}) async {
    throw const AdminAuthorizationLookupException(
      uid: 'test-uid',
      code: 'permission-denied',
    );
  }
}

class _FakeTransitFirestoreSource implements TransitFirestoreSource {
  _FakeTransitFirestoreSource(this.fare);

  final TransitFare fare;
  Map<String, Object?>? savedFare;

  @override
  Stream<List<TransitFare>> watchFares({bool includeDeleted = false}) =>
      Stream.value([fare]);

  @override
  Future<void> saveFare({
    required String? id,
    required String fromGovernorateId,
    required String toGovernorateId,
    required String fromNameAr,
    required String toNameAr,
    required String mode,
    required String grade,
    required double price,
    required DateTime fareDate,
    required String sourceUrl,
    required String changedBy,
  }) async {
    savedFare = {
      'id': id,
      'fromGovernorateId': fromGovernorateId,
      'toGovernorateId': toGovernorateId,
      'fromNameAr': fromNameAr,
      'toNameAr': toNameAr,
      'mode': mode,
      'grade': grade,
      'price': price,
      'fareDate': fareDate,
      'sourceUrl': sourceUrl,
      'changedBy': changedBy,
    };
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeFirestoreAdminService extends FirestoreAdminService {
  _FakeFirestoreAdminService({required this.stations, required this.lines})
    : super(_UnreachableFirebaseFirestore());

  final List<AdminStationRecord> stations;
  final List<AdminLineRecord> lines;
  AdminStationRecord? savedStation;
  String? savedExistingId;

  @override
  Stream<List<AdminStationRecord>> watchStations() => Stream.value(stations);

  @override
  Stream<List<AdminLineRecord>> watchLines() => Stream.value(lines);

  @override
  Future<void> saveStation(
    AdminStationRecord station, {
    String? existingId,
  }) async {
    savedStation = station;
    savedExistingId = existingId;
  }
}

class _FakeTransportModeSettingsSource implements TransportModeSettingsSource {
  _FakeTransportModeSettingsSource({required this.settings});

  final List<TransportModeSettings> settings;
  TransportModeSettings? savedSettings;

  @override
  Stream<List<TransportModeSettings>> watchSettings() => Stream.value(settings);

  @override
  Future<int> saveSettings(
    TransportModeSettings settings, {
    required String changedBy,
  }) async {
    savedSettings = settings;
    return 2;
  }
}

class _UnreachableFirebaseFirestore implements FirebaseFirestore {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
