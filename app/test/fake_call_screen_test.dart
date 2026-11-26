import 'package:app/core/providers/settings_provider.dart';
import 'package:app/core/services/fake_call_ringer.dart';
import 'package:app/passenger/screens/fake_call_screen.dart';
import 'package:app/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> _pumpFakeCall(
  WidgetTester tester,
  SharedPreferences preferences,
  FakeCallRinger ringer,
) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(preferences),
        fakeCallRingerProvider.overrideWithValue(ringer),
      ],
      child: const MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: Locale('en'),
        home: FakeCallScreen(),
      ),
    ),
  );
}

Future<void> _startIncomingCall(
  WidgetTester tester,
  SharedPreferences preferences,
  FakeCallRinger ringer,
) async {
  await _pumpFakeCall(tester, preferences, ringer);
  await tester.enterText(find.byKey(const ValueKey('fake-call-delay')), '1');
  await tester.tap(find.text('Start countdown'));
  await tester.pump();
  await tester.pump();
  await tester.pump(const Duration(seconds: 1));
}

class _FakeCallRinger implements FakeCallRinger {
  _FakeCallRinger({this.failAudio = false});

  final bool failAudio;
  int ringtoneStarts = 0;
  int ringtoneStops = 0;
  int vibrations = 0;

  @override
  Future<void> startLoop() async {
    ringtoneStarts++;
    if (failAudio) throw Exception('Simulated audio failure');
  }

  @override
  Future<void> stop() async {
    ringtoneStops++;
  }

  @override
  Future<void> vibrate() async {
    vibrations++;
  }

  @override
  Future<void> dispose() async {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('saved delay leads to the incoming call after the fake timer', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    final ringer = _FakeCallRinger(failAudio: true);
    await _pumpFakeCall(tester, preferences, ringer);

    final callerField = tester.widget<TextFormField>(
      find.byKey(const ValueKey('fake-call-name')),
    );
    final delayField = tester.widget<TextFormField>(
      find.byKey(const ValueKey('fake-call-delay')),
    );
    expect(callerField.controller!.text, 'اتصال وارد');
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
    expect(ringer.ringtoneStarts, 1);
    expect(ringer.vibrations, 1);

    await tester.pump(const Duration(seconds: 2));
    expect(ringer.vibrations, 3);

    await tester.tap(find.text('Answer'));
    await tester.pump();
    expect(ringer.ringtoneStops, 1);
    await tester.pump(const Duration(seconds: 2));
    expect(ringer.vibrations, 3);
    expect(find.text('Call duration: 0:02'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('background expiry is reported only after returning in-app', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    final ringer = _FakeCallRinger();
    await _pumpFakeCall(tester, preferences, ringer);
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
        'The scheduled call timer ended while the app was in the background. '
        'No system notification was sent.',
      ),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('declining stops ringtone and repeated vibration', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    final ringer = _FakeCallRinger();
    await _startIncomingCall(tester, preferences, ringer);

    expect(ringer.ringtoneStarts, 1);
    expect(ringer.vibrations, 1);
    await tester.tap(find.text('Decline'));
    await tester.pump();
    expect(ringer.ringtoneStops, 1);

    await tester.pump(const Duration(seconds: 2));
    expect(ringer.vibrations, 1);
  });

  testWidgets('leaving the screen stops ringing effects', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    final ringer = _FakeCallRinger();
    await _startIncomingCall(tester, preferences, ringer);

    await tester.pumpWidget(const SizedBox.shrink());

    expect(ringer.ringtoneStops, 1);
    await tester.pump(const Duration(seconds: 2));
    expect(ringer.vibrations, 1);
  });
}
