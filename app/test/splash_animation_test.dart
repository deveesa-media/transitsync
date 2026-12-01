import 'dart:async';

import 'package:app/core/motion/splash_overlay.dart';
import 'package:app/core/theme/app_colors.dart' as palette;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

const _animationDuration = Duration(milliseconds: 2600);
const _trainKey = ValueKey<String>('splash_train');

Widget _app({
  required Completer<void> readiness,
  Widget? child,
  bool disableAnimations = false,
}) {
  return MaterialApp(
    builder: disableAnimations
        ? (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(disableAnimations: true),
            child: child ?? const SizedBox.shrink(),
          )
        : null,
    home: SizedBox.expand(
      child: SplashOverlay.forTesting(
        readinessFuture: readiness.future,
        child: child ?? const SizedBox.expand(),
      ),
    ),
  );
}

Future<void> _finishSplash(
  WidgetTester tester,
  Completer<void> readiness,
) async {
  if (!readiness.isCompleted) readiness.complete();
  await tester.idle();
  await tester.pump();
  await tester.pump(_animationDuration);
  await tester.pumpAndSettle();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('train and name sequence exists without a logo', (tester) async {
    final readiness = Completer<void>();
    await tester.pumpWidget(_app(readiness: readiness));
    await tester.pump();
    expect(find.byKey(_trainKey), findsOneWidget);
    expect(find.byType(Image), findsNothing);
    expect(
      tester.widget<Opacity>(find.byKey(const ValueKey('splash_name'))).opacity,
      0,
    );

    await _finishSplash(tester, readiness);
  });

  testWidgets('exactly one train is present', (tester) async {
    final readiness = Completer<void>();
    await tester.pumpWidget(_app(readiness: readiness));
    await tester.pump();

    expect(find.byKey(_trainKey), findsOneWidget);

    await _finishSplash(tester, readiness);
  });

  testWidgets('splash contains no logo and contains the train and name', (
    tester,
  ) async {
    final readiness = Completer<void>();
    await tester.pumpWidget(_app(readiness: readiness));
    await tester.pump();

    expect(find.byType(Image), findsNothing);
    expect(find.byKey(_trainKey), findsOneWidget);
    expect(find.text('TransitSync'), findsOneWidget);

    await _finishSplash(tester, readiness);
  });

  testWidgets('train follows left-to-right across the track', (tester) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final readiness = Completer<void>();
    await tester.pumpWidget(_app(readiness: readiness));
    await tester.pump();

    final screenWidth =
        tester.view.physicalSize.width / tester.view.devicePixelRatio;
    final train = find.byKey(_trainKey);
    await tester.pump(const Duration(milliseconds: 800));
    final at800 = tester.getRect(train).left;
    expect(at800, greaterThan(0));
    expect(at800, lessThan(screenWidth));

    await tester.pump(const Duration(milliseconds: 800));
    final at1600 = tester.getRect(train).left;
    expect(at1600, greaterThan(screenWidth - 100));

    await _finishSplash(tester, readiness);
  });

  testWidgets('name starts after 1600 ms and is visible at completion', (
    tester,
  ) async {
    final readiness = Completer<void>();
    await tester.pumpWidget(_app(readiness: readiness));
    await tester.pump();
    expect(
      tester.widget<Opacity>(find.byKey(const ValueKey('splash_name'))).opacity,
      0,
    );
    await tester.pump(const Duration(milliseconds: 1300));
    expect(
      tester.widget<Opacity>(find.byKey(const ValueKey('splash_name'))).opacity,
      0,
    );
    await tester.pump(const Duration(milliseconds: 1000));
    expect(
      tester.widget<Opacity>(find.byKey(const ValueKey('splash_name'))).opacity,
      closeTo(1.0, 0.0001),
    );

    await _finishSplash(tester, readiness);
  });

  testWidgets('train has no rotated Transform ancestor', (tester) async {
    final readiness = Completer<void>();
    await tester.pumpWidget(_app(readiness: readiness));
    await tester.pump(const Duration(milliseconds: 500));

    final transforms = find
        .ancestor(of: find.byKey(_trainKey), matching: find.byType(Transform))
        .evaluate();
    for (final element in transforms) {
      final matrix = (element.widget as Transform).transform;
      expect(matrix.storage[1], 0);
      expect(matrix.storage[4], 0);
    }

    await _finishSplash(tester, readiness);
  });

  testWidgets('splash uses requested colors and system-bar styling', (
    tester,
  ) async {
    final readiness = Completer<void>();
    await tester.pumpWidget(_app(readiness: readiness));
    await tester.pump();

    const background = Color(0xFF0B1626);
    expect(palette.splashBackground, background);
    expect(palette.splashAccent, const Color(0xFFFFB300));
    expect(palette.splashText, const Color(0xFFFFFFFF));
    expect(
      tester
          .widget<Material>(
            find.byKey(const ValueKey<String>('splash_background')),
          )
          .color,
      background,
    );
    final region = find
        .ancestor(
          of: find.byKey(const ValueKey<String>('splash_background')),
          matching: find.byType(AnnotatedRegion<SystemUiOverlayStyle>),
        )
        .first;
    final style = tester
        .widget<AnnotatedRegion<SystemUiOverlayStyle>>(region)
        .value;
    expect(style.statusBarColor, background);
    expect(style.systemNavigationBarColor, background);
    expect(style.statusBarIconBrightness, Brightness.light);
    expect(style.systemNavigationBarIconBrightness, Brightness.light);

    await _finishSplash(tester, readiness);
  });

  testWidgets('train stays in the track above the name', (tester) async {
    final readiness = Completer<void>();
    await tester.pumpWidget(_app(readiness: readiness));
    await tester.pump(const Duration(milliseconds: 1600));

    final trainRect = tester.getRect(find.byKey(_trainKey));
    final nameRect = tester.getRect(find.text('TransitSync'));
    expect(trainRect.bottom, lessThan(nameRect.top));

    await _finishSplash(tester, readiness);
  });

  testWidgets('late readiness holds the final frame until it completes', (
    tester,
  ) async {
    final readiness = Completer<void>();
    await tester.pumpWidget(_app(readiness: readiness));
    await tester.pump(_animationDuration);

    expect(find.byKey(const ValueKey('splash_layer')), findsOneWidget);
    expect(
      tester.widget<Opacity>(find.byKey(const ValueKey('splash_name'))).opacity,
      1,
    );

    await tester.pump(const Duration(milliseconds: 350));
    expect(find.byKey(const ValueKey('splash_layer')), findsOneWidget);
    readiness.complete();
    await tester.idle();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 349));
    expect(find.byKey(const ValueKey('splash_layer')), findsOneWidget);
    expect(
      tester
          .widget<Opacity>(find.byKey(const ValueKey('splash_overlay_opacity')))
          .opacity,
      greaterThan(0),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('splash_layer')), findsNothing);
  });

  testWidgets('app child retains its State after splash removal', (
    tester,
  ) async {
    final readiness = Completer<void>();
    final childKey = GlobalKey<_PersistentChildState>();
    await tester.pumpWidget(
      _app(
        readiness: readiness,
        child: _PersistentChild(key: childKey),
      ),
    );
    await tester.pump();
    final originalState = childKey.currentState;
    expect(originalState, isNotNull);

    await _finishSplash(tester, readiness);

    expect(find.byKey(const ValueKey('splash_layer')), findsNothing);
    expect(identical(childKey.currentState, originalState), isTrue);
  });

  testWidgets('tap skips the motion but still waits for readiness', (
    tester,
  ) async {
    final readiness = Completer<void>();
    await tester.pumpWidget(_app(readiness: readiness));
    await tester.pump(const Duration(milliseconds: 100));

    await tester.tapAt(const Offset(10, 10));
    await tester.pump();
    expect(find.byKey(const ValueKey('splash_layer')), findsOneWidget);
    expect(
      tester.widget<Opacity>(find.byKey(const ValueKey('splash_name'))).opacity,
      1,
    );

    readiness.complete();
    await tester.idle();
    await tester.pump();
    expect(
      tester
          .widget<Opacity>(find.byKey(const ValueKey('splash_overlay_opacity')))
          .opacity,
      1,
    );
    await tester.pump(const Duration(milliseconds: 349));
    expect(
      tester
          .widget<Opacity>(find.byKey(const ValueKey('splash_overlay_opacity')))
          .opacity,
      greaterThan(0),
    );
    expect(find.byKey(const ValueKey('splash_layer')), findsOneWidget);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('splash_layer')), findsNothing);
  });

  testWidgets('reduced motion shows the final frame immediately', (
    tester,
  ) async {
    final readiness = Completer<void>()..complete();
    await tester.pumpWidget(
      _app(readiness: readiness, disableAnimations: true),
    );
    await tester.pump();
    expect(find.byKey(const ValueKey('splash_layer')), findsNothing);
  });

  testWidgets('readiness timeout eventually removes the completed splash', (
    tester,
  ) async {
    final readiness = Completer<void>();
    await tester.pumpWidget(_app(readiness: readiness));
    await tester.pump(const Duration(seconds: 8));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('splash_layer')), findsNothing);
  });

  testWidgets('splash exposes only its TransitSync semantics label', (
    tester,
  ) async {
    final readiness = Completer<void>();
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(_app(readiness: readiness));
    await tester.pump();

    expect(find.bySemanticsLabel('TransitSync'), findsOneWidget);

    await _finishSplash(tester, readiness);
    semantics.dispose();
  });
}

class _PersistentChild extends StatefulWidget {
  const _PersistentChild({super.key});

  @override
  State<_PersistentChild> createState() => _PersistentChildState();
}

class _PersistentChildState extends State<_PersistentChild> {
  @override
  Widget build(BuildContext context) => const SizedBox.expand();
}
