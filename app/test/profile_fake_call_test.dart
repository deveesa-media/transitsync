import 'package:app/core/models/transit_data.dart';
import 'package:app/core/providers/settings_provider.dart';
import 'package:app/core/providers/transit_data_provider.dart';
import 'package:app/core/services/fake_call_ringer.dart';
import 'package:app/l10n/generated/app_localizations.dart';
import 'package:app/passenger/screens/fake_call_screen.dart';
import 'package:app/passenger/screens/settings_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('fake call is reachable from Profile safety settings', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    final router = GoRouter(
      initialLocation: '/settings',
      routes: [
        GoRoute(
          path: '/settings',
          builder: (context, state) => const SettingsScreen(),
        ),
        GoRoute(
          path: '/fake-call',
          builder: (context, state) => const FakeCallScreen(),
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(preferences),
          transitDatasetProvider.overrideWith(
            (ref) async => TransitDataset(
              meta: const TransitMeta(
                schemaVersion: '1',
                datasetId: 'test',
                generatedAt: '',
                sources: [],
                stationCount: 0,
                lineCount: 0,
                routeCount: 0,
              ),
              stations: const [],
              lines: const [],
              routes: const [],
            ),
          ),
          fakeCallRingerProvider.overrideWithValue(_TestFakeCallRinger()),
        ],
        child: MaterialApp.router(
          routerConfig: router,
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Safety'), findsOneWidget);
    expect(find.text('Fake Call'), findsOneWidget);
    expect(find.byIcon(Icons.phone), findsOneWidget);
    await tester.ensureVisible(find.text('Fake Call'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Fake Call'));
    await tester.pumpAndSettle();

    expect(find.byType(FakeCallScreen), findsOneWidget);
    expect(find.text('Set up a scheduled call'), findsOneWidget);
  });
}

class _TestFakeCallRinger implements FakeCallRinger {
  @override
  Future<void> startLoop() async {}

  @override
  Future<void> stop() async {}

  @override
  Future<void> vibrate() async {}

  @override
  Future<void> dispose() async {}
}
