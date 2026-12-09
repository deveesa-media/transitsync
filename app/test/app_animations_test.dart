import 'dart:io';

import 'package:app/core/motion/app_animations.dart';
import 'package:app/core/widgets/logo_mark.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('page transition has no animation', () {
    final source = File('lib/core/motion/app_page.dart').readAsStringSync();
    expect(source.contains('transitionDuration: Duration.zero'), isTrue);
    expect(source.contains('reverseTransitionDuration: Duration.zero'), isTrue);
  });

  test('Android launch styles contain no animated splash icon', () {
    final root = Directory('android/app/src/main/res');
    for (final file
        in root
            .listSync(recursive: true)
            .whereType<File>()
            .where((file) => file.path.endsWith('.xml'))) {
      final text = file.readAsStringSync();
      expect(
        text.contains('windowSplashScreenAnimatedIcon'),
        isFalse,
        reason: file.path,
      );
      expect(
        text.contains('windowSplashScreenIconBackgroundColor'),
        isFalse,
        reason: file.path,
      );
    }
  });

  testWidgets('Home logo uses app_logo Hero tag', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: LogoMark(showName: false, size: 40)),
    );
    expect(
      find.descendant(
        of: find.byType(LogoMark),
        matching: find.byWidgetPredicate(
          (widget) => widget is Hero && widget.tag == 'app_logo',
        ),
      ),
      findsOneWidget,
    );
  });

  testWidgets('reduced motion bypasses ScaleOnAppear transform', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(disableAnimations: true),
          child: child!,
        ),
        home: const ScaleOnAppear(child: SizedBox(width: 100, height: 100)),
      ),
    );
    await tester.pump();
    expect(find.byType(SizedBox), findsOneWidget);
    expect(find.byType(Transform), findsNothing);
  });
}
