import 'dart:async';

import 'package:app/core/motion/splash_overlay.dart';
import 'package:app/core/providers/startup_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> _pumpSplash(WidgetTester tester, Future<void> readiness) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [startupReadinessProvider.overrideWith((ref) => readiness)],
      child: const MaterialApp(
        home: SplashOverlay(child: ColoredBox(color: Colors.white)),
      ),
    ),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('ready data still waits for the full minimum splash duration', (
    tester,
  ) async {
    await _pumpSplash(tester, Future<void>.value());

    await tester.pump(const Duration(milliseconds: 2599));
    expect(find.text('TransitSync'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 1));
    await tester.pump(const Duration(milliseconds: 380));
    await tester.pumpAndSettle();

    expect(find.text('TransitSync'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('slow data keeps the splash visible after its animation ends', (
    tester,
  ) async {
    final readiness = Completer<void>();
    await _pumpSplash(tester, readiness.future);

    await tester.pump(const Duration(milliseconds: 2600));
    expect(find.text('TransitSync'), findsOneWidget);

    readiness.complete();
    await tester.pump();
    await tester.pumpAndSettle();

    expect(find.text('TransitSync'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('startup timeout uses fallback but still fades out', (
    tester,
  ) async {
    await _pumpSplash(tester, Completer<void>().future);

    await tester.pump(const Duration(seconds: 6));
    expect(find.text('TransitSync'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 380));
    await tester.pumpAndSettle();

    expect(find.text('TransitSync'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
