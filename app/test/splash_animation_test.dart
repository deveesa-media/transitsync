import 'dart:async';
import 'dart:math' as math;

import 'package:app/core/motion/splash_overlay.dart';
import 'package:app/core/providers/startup_provider.dart';
import 'package:app/core/theme/app_colors.dart';
import 'package:app/offline_submission_app.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

const _animationDuration = Duration(milliseconds: 2800);
const _fadeDuration = Duration(milliseconds: 350);
const _trainKey = ValueKey<String>('splash_train');
const _nameKey = ValueKey<String>('splash_name');

Widget _app({
  required Completer<void> readiness,
  Widget? child,
  bool disableAnimations = false,
}) {
  return MaterialApp(
    builder: (context, child) => MediaQuery(
      data: MediaQuery.of(context)
          .copyWith(disableAnimations: disableAnimations),
      child: child ?? const SizedBox.shrink(),
    ),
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
  await tester.pump(_fadeDuration);
  await tester.pumpAndSettle();
}

double _inverseEaseInOutCubic(double value) {
  var low = 0.0;
  var high = 1.0;
  for (var iteration = 0; iteration < 24; iteration++) {
    final middle = (low + high) / 2;
    if (Curves.easeInOutCubic.transform(middle) < value) {
      low = middle;
    } else {
      high = middle;
    }
  }
  return (low + high) / 2;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('four keyed station rings are present', (tester) async {
    final readiness = Completer<void>();
    await tester.pumpWidget(_app(readiness: readiness));
    await tester.pump();

    for (var index = 0; index < 4; index++) {
      expect(find.byKey(ValueKey('splash_station_$index')), findsOneWidget);
    }

    await _finishSplash(tester, readiness);
  });

  testWidgets('exactly one upright train is present', (tester) async {
    final readiness = Completer<void>();
    await tester.pumpWidget(_app(readiness: readiness));
    await tester.pump();

    expect(find.byKey(_trainKey), findsOneWidget);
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

  testWidgets('train follows the S-route through the final station', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final readiness = Completer<void>();
    await tester.pumpWidget(_app(readiness: readiness));
    await tester.pump();

    final train = find.byKey(_trainKey);
    final box = tester.getRect(
      find.byKey(const ValueKey('splash_animation_box')),
    );
    await tester.pump(const Duration(milliseconds: 560));
    final at20 = tester.getRect(train).center;
    await tester.pump(const Duration(milliseconds: 840));
    final at50 = tester.getRect(train).center;
    await tester.pump(const Duration(milliseconds: 616));
    final at72 = tester.getRect(train).center;

    expect(at20.dx, lessThan(box.center.dx));
    expect(at20.dy, greaterThan(box.top + 120));
    expect(at50.dx, greaterThan(at20.dx));
    expect(at72.dx, greaterThan(at50.dx));
    expect(at72.dx, greaterThan(box.left + box.width * 0.8));
    expect(at72.dy, lessThan(box.top + 60));

    await _finishSplash(tester, readiness);
  });

  testWidgets('name is hidden at 50 percent and visible at completion', (
    tester,
  ) async {
    final readiness = Completer<void>();
    await tester.pumpWidget(_app(readiness: readiness));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 1400));
    expect(tester.widget<Opacity>(find.byKey(_nameKey)).opacity, 0);

    await tester.pump(const Duration(milliseconds: 1400));
    expect(tester.widget<Opacity>(find.byKey(_nameKey)).opacity, 1);

    await _finishSplash(tester, readiness);
  });

  testWidgets('splash uses the named project colors and system-bar styling', (
    tester,
  ) async {
    final readiness = Completer<void>();
    await tester.pumpWidget(_app(readiness: readiness));
    await tester.pump();

    expect(splashBackground.toARGB32(), 0xFF0B1626);
    expect(AppColors.primary.toARGB32(), 0xFFF59E0B);
    expect(splashText.toARGB32(), 0xFFFFFFFF);
    expect(
      tester
          .widget<Material>(
            find.byKey(const ValueKey<String>('splash_background')),
          )
          .color,
      splashBackground,
    );
    final train = tester.widget<Container>(find.byKey(_trainKey));
    expect((train.decoration! as BoxDecoration).color, AppColors.primary);
    final region = find
        .ancestor(
          of: find.byKey(const ValueKey<String>('splash_background')),
          matching: find.byType(AnnotatedRegion<SystemUiOverlayStyle>),
        )
        .first;
    final style = tester
        .widget<AnnotatedRegion<SystemUiOverlayStyle>>(region)
        .value;
    expect(style.statusBarColor, splashBackground);
    expect(style.systemNavigationBarColor, splashBackground);
    expect(style.statusBarIconBrightness, Brightness.light);
    expect(style.systemNavigationBarIconBrightness, Brightness.light);

    await _finishSplash(tester, readiness);
  });

  testWidgets('late readiness holds the final frame until it completes', (
    tester,
  ) async {
    final readiness = Completer<void>();
    await tester.pumpWidget(_app(readiness: readiness));
    await tester.pump(_animationDuration);

    expect(find.byKey(const ValueKey('splash_layer')), findsOneWidget);
    expect(tester.widget<Opacity>(find.byKey(_nameKey)).opacity, 1);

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

  testWidgets('application child retains its State after splash removal', (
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

  testWidgets('splash is mounted by the real passenger app root', (
    tester,
  ) async {
    final readiness = Completer<void>();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          startupReadinessProvider.overrideWith((ref) => readiness.future),
        ],
        child: const OfflineSubmissionApp(),
      ),
    );
    await tester.pump();
    expect(find.byKey(const ValueKey('splash_layer')), findsOneWidget);

    readiness.complete();
    await tester.idle();
    await tester.pump();
    for (var frame = 0; frame < 200; frame++) {
      await tester.pump(const Duration(milliseconds: 16));
    }
    expect(find.byKey(const ValueKey('splash_layer')), findsNothing);
  });

  testWidgets('tap skips motion but still waits for readiness', (tester) async {
    final readiness = Completer<void>();
    await tester.pumpWidget(_app(readiness: readiness));
    await tester.pump(const Duration(milliseconds: 100));

    await tester.tapAt(const Offset(10, 10));
    await tester.pump();
    expect(find.byKey(const ValueKey('splash_layer')), findsOneWidget);
    expect(tester.widget<Opacity>(find.byKey(_nameKey)).opacity, 1);
    expect(
      tester.getRect(find.byKey(_trainKey)).center.dx,
      greaterThan(
        tester
            .getRect(find.byKey(const ValueKey('splash_animation_box')))
            .center
            .dx,
      ),
    );

    readiness.complete();
    await tester.idle();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 349));
    expect(find.byKey(const ValueKey('splash_layer')), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 16));
    expect(find.byKey(const ValueKey('splash_layer')), findsNothing);
  });

  testWidgets('reduced motion holds a static final frame then fades out', (
    tester,
  ) async {
    final readiness = Completer<void>()..complete();
    await tester.pumpWidget(
      _app(readiness: readiness, disableAnimations: true),
    );
    await tester.pump();

    final box = tester.getRect(
      find.byKey(const ValueKey('splash_animation_box')),
    );
    final finalTrainCenter = tester.getRect(find.byKey(_trainKey)).center;
    expect(finalTrainCenter.dx, greaterThan(box.left + box.width * 0.8));
    expect(finalTrainCenter.dy, lessThan(box.top + 60));
    expect(tester.widget<Opacity>(find.byKey(_nameKey)).opacity, 1);

    await tester.pump(const Duration(milliseconds: 699));
    expect(find.byKey(const ValueKey('splash_layer')), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 1));
    expect(find.byKey(const ValueKey('splash_layer')), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 349));
    expect(find.byKey(const ValueKey('splash_layer')), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 16));
    expect(find.byKey(const ValueKey('splash_layer')), findsNothing);
  });

  testWidgets('train and ripples stay at least 104 pixels above the name', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final readiness = Completer<void>();
    await tester.pumpWidget(_app(readiness: readiness));
    await tester.pump();

    final samples = <double>{
      for (var index = 0; index <= 24; index++) index / 24,
      for (final station in const [0.0, 0.34, 0.67, 1.0])
        0.72 * _inverseEaseInOutCubic(station),
    }.toList()..sort();
    var previous = 0.0;
    var minimumDistance = double.infinity;
    for (final sample in samples) {
      final elapsed = Duration(
        microseconds: ((sample - previous) * _animationDuration.inMicroseconds)
            .round(),
      );
      await tester.pump(elapsed);
      previous = sample;

      final trainBottom = tester.getRect(find.byKey(_trainKey)).bottom;
      var lowestMotionEdge = trainBottom;
      for (var station = 0; station < 4; station++) {
        final rippleKey = ValueKey<String>('splash_ripple_$station');
        final opacity = tester.widget<Opacity>(find.byKey(rippleKey)).opacity;
        if (opacity > 0) {
          final rippleBottom = tester.getRect(find.byKey(rippleKey)).bottom + 2;
          lowestMotionEdge = math.max(lowestMotionEdge, rippleBottom);
        }
      }
      final nameTop = tester.getRect(find.byKey(_nameKey)).top;
      minimumDistance = math.min(minimumDistance, nameTop - lowestMotionEdge);
    }

    debugPrint(
      'Minimum train/ripple-to-name distance: '
      '${minimumDistance.toStringAsFixed(1)} px',
    );
    expect(minimumDistance, greaterThanOrEqualTo(104));
    await _finishSplash(tester, readiness);
  });

  testWidgets('readiness timeout removes the completed splash', (tester) async {
    final readiness = Completer<void>();
    await tester.pumpWidget(_app(readiness: readiness));
    await tester.pump(const Duration(seconds: 8));
    await tester.pump(_fadeDuration + const Duration(milliseconds: 16));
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
