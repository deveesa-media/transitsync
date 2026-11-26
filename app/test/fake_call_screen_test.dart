import 'package:app/core/providers/settings_provider.dart';
import 'package:app/passenger/screens/fake_call_screen.dart';
import 'package:app/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> _pumpFakeCall(
  WidgetTester tester,
  SharedPreferences preferences,
) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [sharedPreferencesProvider.overrideWithValue(preferences)],
      child: const MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: Locale('en'),
        home: FakeCallScreen(),
      ),
    ),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('saved delay leads to the incoming call after the fake timer', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    await _pumpFakeCall(tester, preferences);

    final callerField = tester.widget<TextFormField>(
      find.byKey(const ValueKey('fake-call-name')),
    );
    final delayField = tester.widget<TextFormField>(
      find.byKey(const ValueKey('fake-call-delay')),
    );
    expect(callerField.controller!.text, 'ماما');
    expect(delayField.controller!.text, '10');

    await tester.enterText(
      find.byKey(const ValueKey('fake-call-name')),
      'Auntie',
    );
    await tester.enterText(find.byKey(const ValueKey('fake-call-delay')), '2');
    await tester.tap(find.text('Start countdown'));
    await tester.pump();
    await tester.pump();

    expect(preferences.getString('settings.fakeCallName'), 'Auntie');
    expect(preferences.getInt('settings.fakeCallDelaySeconds'), 2);
    expect(find.text('Call starts in 2 seconds.'), findsOneWidget);

    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Call starts in 1 second.'), findsOneWidget);
    expect(find.text('Incoming call'), findsNothing);

    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Incoming call'), findsOneWidget);
    expect(find.text('Auntie'), findsOneWidget);
    expect(find.text('Answer'), findsOneWidget);
    expect(find.text('Decline'), findsOneWidget);

    await tester.tap(find.text('Answer'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 2));
    expect(find.text('Call duration: 0:02'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('background expiry is reported only after returning in-app', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    await _pumpFakeCall(tester, preferences);
    await tester.enterText(find.byKey(const ValueKey('fake-call-delay')), '1');
    await tester.tap(find.text('Start countdown'));
    await tester.pump();
    await tester.pump();

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Incoming call'), findsNothing);

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();
    expect(
      find.text(
        'Your pretend call timer ended while the app was in the background. '
        'No system notification was sent.',
      ),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });
}
