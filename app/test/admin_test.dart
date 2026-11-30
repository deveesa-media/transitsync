import 'package:app/admin/auth_provider.dart';
import 'package:app/admin/router.dart';
import 'package:app/admin/screens/login_screen.dart';
import 'package:app/admin/screens/stations_screen.dart';
import 'package:app/admin/screens/users_screen.dart';
import 'package:app/admin/stations_provider.dart';
import 'package:app/core/providers/settings_provider.dart';
import 'package:app/data/real_stations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late SharedPreferences preferences;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    preferences = await SharedPreferences.getInstance();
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

  test('station CRUD persists across provider container recreation', () async {
    ProviderContainer createContainer() => ProviderContainer(
      overrides: [sharedPreferencesProvider.overrideWithValue(preferences)],
    );

    final firstContainer = createContainer();
    addTearDown(firstContainer.dispose);
    final initial = await firstContainer.read(adminStationsProvider.future);
    expect(initial, hasLength(84));

    final notifier = firstContainer.read(adminStationsProvider.notifier);
    await notifier.add(name: 'Test station name', lineId: 'm1');
    final created = firstContainer
        .read(adminStationsProvider)
        .requireValue
        .last;
    await notifier.updateStation(
      created.id,
      name: 'Updated station name',
      lineId: 'm2',
    );
    await notifier.delete(created.id);
    expect(
      firstContainer
          .read(adminStationsProvider)
          .requireValue
          .any((station) => station.id == created.id),
      isFalse,
    );

    final secondContainer = createContainer();
    addTearDown(secondContainer.dispose);
    final restored = await secondContainer.read(adminStationsProvider.future);
    expect(restored, hasLength(84));
    expect(restored.any((station) => station.id == created.id), isFalse);
    expect(restored.first.name, 'Helwan');
  });

  testWidgets('station screen adds a named station to a selected line', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [sharedPreferencesProvider.overrideWithValue(preferences)],
        child: const MaterialApp(home: StationsScreen()),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey<String>('admin_add_station')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey<String>('admin_station_name')),
      'New real station',
    );
    await tester.tap(find.byKey(const ValueKey<String>('admin_station_save')));
    await tester.pumpAndSettle();

    expect(find.text('New real station'), findsOneWidget);
    final addedStationTile = find.ancestor(
      of: find.text('New real station'),
      matching: find.byType(ListTile),
    );
    expect(addedStationTile, findsOneWidget);
    expect(
      find.descendant(
        of: addedStationTile,
        matching: find.text('Line 1 · Helwan – New El-Marg'),
      ),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('users page shows only the honest backend-pending empty state', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: UsersScreen()));
    await tester.pumpAndSettle();

    expect(
      find.text('No users yet - real users will appear after backend'),
      findsOneWidget,
    );
    expect(find.textContaining('User 1'), findsNothing);
  });

  testWidgets('test credentials sign in through the admin login form', (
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
              const Scaffold(body: Text('Admin overview loaded')),
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(
      ProviderScope(child: MaterialApp.router(routerConfig: router)),
    );
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('admin_login_email')),
      AdminAuthNotifier.testEmail,
    );
    await tester.enterText(
      find.byKey(const Key('admin_login_password')),
      AdminAuthNotifier.testPassword,
    );
    await tester.tap(find.byKey(const Key('admin_login_submit')));
    await tester.pumpAndSettle();

    expect(find.text('Admin overview loaded'), findsOneWidget);
  });

  test('admin router remains active when authentication changes', () async {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    final router = container.read(adminRouterProvider);
    await container
        .read(adminAuthProvider.notifier)
        .signIn(AdminAuthNotifier.testEmail, AdminAuthNotifier.testPassword);

    expect(container.read(adminRouterProvider), same(router));
  });

  test('validates and retains the server admin token in memory', () async {
    http.Request? request;
    final client = MockClient((value) async {
      request = value;
      return http.Response('{"events":[]}', 200);
    });
    final container = ProviderContainer(
      overrides: [adminAuthHttpClientProvider.overrideWithValue(client)],
    );
    addTearDown(container.dispose);
    addTearDown(client.close);

    final signedIn = await container
        .read(adminAuthProvider.notifier)
        .signIn('', '', apiToken: 'server-secret');

    expect(signedIn, isTrue);
    expect(container.read(adminAuthProvider), isTrue);
    expect(request?.headers['authorization'], 'Bearer server-secret');
    expect(
      container.read(adminAuthProvider.notifier).apiToken,
      'server-secret',
    );
    container.read(adminAuthProvider.notifier).signOut();
    expect(container.read(adminAuthProvider.notifier).apiToken, isNull);
  });
}
