import 'dart:convert';

import 'package:app/admin/auth_provider.dart';
import 'package:app/admin/firestore_admin_provider.dart';
import 'package:app/admin/firestore_admin_service.dart';
import 'package:app/admin/screens/fares_screen.dart';
import 'package:app/admin/screens/login_screen.dart';
import 'package:app/admin/screens/schedules_screen.dart';
import 'package:app/admin/screens/stations_screen.dart';
import 'package:app/admin/screens/users_screen.dart';
import 'package:app/core/localization/app_languages.dart';
import 'package:app/data/real_stations.dart';
import 'package:app/l10n/generated/app_localizations.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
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

  testWidgets('station edits persist through the Firestore service', (
    tester,
  ) async {
    final service = _FakeFirestoreAdminService(
      stations: const [
        AdminStationRecord(
          id: 'station-1',
          name: 'Station',
          lineId: 'line-1',
          lat: 30,
          lng: 31,
          order: 1,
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

    await tester.tap(
      find.byKey(const ValueKey<String>('admin_station_edit_station-1')),
    );
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).first, 'Updated Station');
    await tester.tap(find.byKey(const ValueKey<String>('admin_station_save')));
    await tester.pumpAndSettle();

    expect(service.savedStation?.name, 'Updated Station');
    expect(service.savedExistingId, 'station-1');
    expect(tester.takeException(), isNull);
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
      const ProviderScope(
        child: MaterialApp(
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

  test('admin auth no longer retains a server API token', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    expect(container.read(adminAuthProvider.notifier).apiToken, isNull);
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

class _UnreachableFirebaseFirestore implements FirebaseFirestore {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
