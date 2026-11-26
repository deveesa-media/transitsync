import 'package:app/core/motion/appear_builder.dart';
import 'package:app/core/motion/motion_tokens.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('staggered reveals are limited to the first eight items', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Column(
          children: [
            for (var index = 0; index < 9; index++)
              StaggeredReveal(
                identity: 'row-$index',
                index: index,
                child: Text('Row $index'),
              ),
          ],
        ),
      ),
    );

    expect(find.byType(AppearBuilder), findsNWidgets(8));
  });

  testWidgets('reduced motion renders reveal at its final value immediately', (
    tester,
  ) async {
    var progress = 0.0;
    await tester.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: AppearBuilder(
            duration: MotionTokens.slow,
            builder: (context, value) {
              progress = value;
              return Text(value.toStringAsFixed(1));
            },
          ),
        ),
      ),
    );

    expect(progress, 1);
    await tester.pump(MotionTokens.slow);
    expect(progress, 1);
  });
}
