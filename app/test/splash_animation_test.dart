import 'dart:async';

import 'package:app/core/motion/splash_overlay.dart';
import 'package:app/core/theme/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

const _shortDuration = Duration(seconds: 1);
const _splashLayerKey = ValueKey<String>('splash_layer');
const _animationBoxKey = ValueKey<String>('splash_animation_box');
const _trainKey = ValueKey<String>('splash_train');
const _nameKey = ValueKey<String>('splash_name');
const _underlineKey = ValueKey<String>('splash_underline');

Widget _app({
  required Completer<void> readiness,
  Duration duration = _shortDuration,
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
        duration: duration,
        child: child ?? const ColoredBox(color: Colors.blue),
      ),
    ),
  );
}

Future<void> _pumpAndFinish(
  WidgetTester tester,
  Completer<void> readiness, {
  Duration duration = _shortDuration,
}) async {
  if (!readiness.isCompleted) readiness.complete();
  await tester.pump();
  await tester.pump(duration);
  await tester.pumpAndSettle();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('four keyed station rings are laid out on the route', (
    tester,
  ) async {
    final readiness = Completer<void>();
    await tester.pumpWidget(_app(readiness: readiness));
    await tester.pump();

    for (var index = 0; index < 4; index++) {
      expect(
        find.byKey(ValueKey<String>('splash_station_$index')),
        findsOneWidget,
      );
    }

    await _pumpAndFinish(tester, readiness);
  });

  testWidgets('exactly one 60 by 60 train is present', (tester) async {
    final readiness = Completer<void>();
    await tester.pumpWidget(_app(readiness: readiness));
    await tester.pump();

    final train = find.byKey(_trainKey);
    expect(train, findsOneWidget);
    expect(tester.getSize(train), const Size(60, 60));

    await _pumpAndFinish(tester, readiness);
  });

  testWidgets('train follows the route from bottom-left to top-right', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final readiness = Completer<void>();
    const duration = Duration(milliseconds: 2800);
    await tester.pumpWidget(_app(readiness: readiness, duration: duration));
    await tester.pump();

    final box = find.byKey(_animationBoxKey);
    expect(tester.getSize(box), const Size(360, 220));
    final boxOrigin = tester.getTopLeft(box);
    final train = find.byKey(_trainKey);

    await tester.pump(const Duration(milliseconds: 560));
    final atTwentyPercent = tester.getCenter(train) - boxOrigin;
    expect(atTwentyPercent.dx, lessThan(100));
    expect(atTwentyPercent.dy, greaterThan(120));

    await tester.pump(const Duration(milliseconds: 840));
    final atFiftyPercent = tester.getCenter(train) - boxOrigin;
    expect(atFiftyPercent.dx, greaterThan(atTwentyPercent.dx));

    await tester.pump(const Duration(milliseconds: 616));
    final atSeventyTwoPercent = tester.getCenter(train) - boxOrigin;
    expect(atSeventyTwoPercent.dx, greaterThan(270));
    expect(atSeventyTwoPercent.dy, lessThan(60));
    expect(atSeventyTwoPercent.dy, lessThan(atTwentyPercent.dy));

    await _pumpAndFinish(tester, readiness, duration: duration);
  });

  testWidgets('name stays hidden at 50 percent and is visible at 100 percent', (
    tester,
  ) async {
    final readiness = Completer<void>();
    await tester.pumpWidget(_app(readiness: readiness));
    await tester.pump(const Duration(milliseconds: 500));

    expect(tester.widget<Opacity>(find.byKey(_nameKey)).opacity, 0);

    await tester.pump(const Duration(milliseconds: 500));
    expect(tester.widget<Opacity>(find.byKey(_nameKey)).opacity, 1);

    await _pumpAndFinish(tester, readiness);
  });

  testWidgets('train has no rotated Transform ancestor', (tester) async {
    final readiness = Completer<void>();
    await tester.pumpWidget(_app(readiness: readiness));
    await tester.pump(const Duration(milliseconds: 500));

    final transforms = find
        .ancestor(of: find.byKey(_trainKey), matching: find.byType(Transform))
        .evaluate();
    expect(transforms, isNotEmpty);
    for (final element in transforms) {
      final matrix = (element.widget as Transform).transform;
      expect(matrix.storage[1], 0);
      expect(matrix.storage[4], 0);
    }

    await _pumpAndFinish(tester, readiness);
  });

  testWidgets('background and system bars use the splash palette', (
    tester,
  ) async {
    final readiness = Completer<void>();
    await tester.pumpWidget(_app(readiness: readiness));
    await tester.pump();

    expect(
      tester
          .widget<Material>(
            find.byKey(const ValueKey<String>('splash_background')),
          )
          .color,
      const Color(0xFF0E2E38),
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
    expect(style.statusBarColor, AppColors.splashBackground);
    expect(style.systemNavigationBarColor, AppColors.splashBackground);
    final train = tester.widget<Container>(find.byKey(_trainKey));
    expect((train.decoration! as BoxDecoration).color, AppColors.appOrange);
    expect(AppColors.splashText, const Color(0xFFFFFFFF));

    await tester.pump(_shortDuration);
    final title = tester.widget<Text>(find.text('TransitSync'));
    expect(title.style?.color, AppColors.splashText);
    expect(title.style?.fontSize, 40);
    expect(title.style?.fontWeight, FontWeight.bold);
    final underline = find.byKey(_underlineKey);
    expect(
      tester.widget<DecoratedBox>(underline).decoration,
      const BoxDecoration(
        color: AppColors.appOrange,
        borderRadius: BorderRadius.all(Radius.circular(3)),
      ),
    );
    expect(tester.getSize(underline), const Size(72, 6));

    await _pumpAndFinish(tester, readiness);
  });

  testWidgets('late readiness holds the final frame until it completes', (
    tester,
  ) async {
    final readiness = Completer<void>();
    await tester.pumpWidget(_app(readiness: readiness));
    await tester.pump(_shortDuration);

    expect(find.byKey(_splashLayerKey), findsOneWidget);
    expect(tester.widget<Opacity>(find.byKey(_nameKey)).opacity, 1);

    readiness.complete();
    await tester.pump();
    await tester.pumpAndSettle();
    expect(find.byKey(_splashLayerKey), findsNothing);
  });

  testWidgets('app child retains its State after the splash is removed', (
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

    await _pumpAndFinish(tester, readiness);

    expect(find.byKey(_splashLayerKey), findsNothing);
    expect(identical(childKey.currentState, originalState), isTrue);
  });

  testWidgets('tap skips the animation but waits to remove until ready', (
    tester,
  ) async {
    final readiness = Completer<void>();
    await tester.pumpWidget(_app(readiness: readiness));
    await tester.pump(const Duration(milliseconds: 100));

    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();
    expect(find.byKey(_splashLayerKey), findsOneWidget);
    expect(tester.widget<Opacity>(find.byKey(_nameKey)).opacity, 1);

    readiness.complete();
    await tester.pump();
    await tester.pumpAndSettle();
    expect(find.byKey(_splashLayerKey), findsNothing);
  });

  testWidgets('reduced motion shows the final frame and holds it for 700ms', (
    tester,
  ) async {
    final readiness = Completer<void>();
    await tester.pumpWidget(
      _app(readiness: readiness, disableAnimations: true),
    );
    await tester.pump();

    final box = find.byKey(_animationBoxKey);
    final train = find.byKey(_trainKey);
    final center = tester.getCenter(train) - tester.getTopLeft(box);
    expect(center.dx, greaterThan(270));
    expect(center.dy, lessThan(60));
    expect(tester.widget<Opacity>(find.byKey(_nameKey)).opacity, 1);

    await tester.pump(const Duration(milliseconds: 699));
    expect(find.byKey(_splashLayerKey), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 1));
    expect(find.byKey(_splashLayerKey), findsOneWidget);

    readiness.complete();
    await tester.pump();
    await tester.pumpAndSettle();
    expect(find.byKey(_splashLayerKey), findsNothing);
  });

  testWidgets('readiness wait is capped at eight seconds', (tester) async {
    final readiness = Completer<void>();
    await tester.pumpWidget(_app(readiness: readiness));
    await tester.pump(const Duration(seconds: 8));
    await tester.pumpAndSettle();

    expect(find.byKey(_splashLayerKey), findsNothing);
  });
}

class _PersistentChild extends StatefulWidget {
  const _PersistentChild({super.key});

  @override
  State<_PersistentChild> createState() => _PersistentChildState();
}

class _PersistentChildState extends State<_PersistentChild> {
  @override
  Widget build(BuildContext context) => const Text('App child');
}
