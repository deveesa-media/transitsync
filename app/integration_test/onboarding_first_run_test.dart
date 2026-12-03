import 'package:app/passenger/passenger_app.dart';
import 'package:app/passenger/screens/home_screen.dart';
import 'package:app/passenger/screens/onboarding_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('first-run Splash, onboarding Skip, and Home flow', (
    tester,
  ) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.clear();

    await tester.pumpWidget(const TransitSyncApp());
    await tester.pump();

    final train = find.byIcon(Icons.directions_subway);
    expect(train, findsOneWidget);
    final initialPosition = tester.getCenter(train);
    await tester.pump(const Duration(seconds: 1));
    expect(tester.getCenter(train), isNot(initialPosition));

    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byType(OnboardingScreen), findsOneWidget);
    expect(find.byType(HomeScreen), findsNothing);

    await tester.tap(find.byType(TextButton));
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }

    expect(find.byType(HomeScreen), findsOneWidget);
    expect(preferences.getBool('isOnboardingDone_v2'), isTrue);
    expect(tester.takeException(), isNull);
  });
}
