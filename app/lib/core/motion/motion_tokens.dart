import 'package:flutter/material.dart';

class MotionTokens {
  MotionTokens._();

  static const fast = Duration.zero;
  static const normal = Duration.zero;
  static const slow = Duration.zero;

  static const onboardingPage = Duration.zero;
  static const countUp = Duration.zero;
  static const comparisonBar = Duration.zero;
  static const demandChart = Duration.zero;
  static const performanceCount = Duration.zero;
  static const staggerStep = Duration.zero;
  static const staggerLimit = 8;

  static const Curve standardCurve = Curves.easeOutCubic;
  static const Curve emphasizedCurve = Curves.easeInOutCubic;
  static const Curve overshootCurve = Curves.easeOutBack;

  static final noAnimationChipStyle = ChipAnimationStyle(
    enableAnimation: AnimationStyle.noAnimation,
    selectAnimation: AnimationStyle.noAnimation,
    avatarDrawerAnimation: AnimationStyle.noAnimation,
    deleteDrawerAnimation: AnimationStyle.noAnimation,
  );

  static Duration staggerDelay(
    int index, {
    Duration initial = Duration.zero,
    Duration step = staggerStep,
  }) => Duration(
    milliseconds: initial.inMilliseconds + step.inMilliseconds * index,
  );
}
