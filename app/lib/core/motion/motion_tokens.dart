import 'package:flutter/animation.dart';

class MotionTokens {
  MotionTokens._();

  static const fast = Duration(milliseconds: 180);
  static const normal = Duration(milliseconds: 380);
  static const slow = Duration(milliseconds: 500);

  static const onboardingPage = Duration(milliseconds: 220);
  static const countUp = Duration(milliseconds: 1000);
  static const comparisonBar = Duration(milliseconds: 900);
  static const demandChart = Duration(milliseconds: 1300);
  static const performanceCount = Duration(milliseconds: 1400);
  static const splashMinimum = Duration(milliseconds: 2600);
  static const reducedMotionSplash = Duration(milliseconds: 400);
  static const splashTimeout = Duration(seconds: 6);
  static const staggerStep = Duration(milliseconds: 80);
  static const staggerLimit = 8;

  static const Curve standardCurve = Curves.easeOutCubic;
  static const Curve emphasizedCurve = Curves.easeInOutCubic;
  static const Curve overshootCurve = Curves.easeOutBack;

  static Duration staggerDelay(int index, {Duration initial = Duration.zero}) =>
      Duration(
        milliseconds:
            initial.inMilliseconds + staggerStep.inMilliseconds * index,
      );
}
