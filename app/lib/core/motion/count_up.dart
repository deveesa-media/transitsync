import 'package:flutter/material.dart';
import 'package:intl/intl.dart' show NumberFormat;

import 'motion.dart';
import 'motion_tokens.dart';

/// Animates a number from 0 to [value] and lets you draw it any way you want.
class CountUpBuilder extends StatelessWidget {
  const CountUpBuilder({
    super.key,
    required this.value,
    required this.builder,
    this.duration = MotionTokens.countUp,
  });

  final double value;
  final Widget Function(BuildContext context, double current) builder;
  final Duration duration;

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) {
      return builder(context, value);
    }
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: value),
      duration: motion(duration),
      curve: MotionTokens.standardCurve,
      builder: (context, current, _) => builder(context, current),
    );
  }
}

/// A number that counts up when it appears.
class CountUp extends StatelessWidget {
  const CountUp({
    super.key,
    required this.value,
    required this.style,
    this.decimals = 0,
    this.grouping = false,
    this.duration = MotionTokens.countUp,
  });

  final double value;
  final TextStyle style;
  final int decimals;

  /// Thousands separators (14,210). Always Latin digits.
  final bool grouping;
  final Duration duration;

  @override
  Widget build(BuildContext context) {
    final formatter = NumberFormat.decimalPatternDigits(
      locale: 'en',
      decimalDigits: decimals,
    );
    return CountUpBuilder(
      value: value,
      duration: duration,
      builder: (context, current) => Text(
        grouping
            ? formatter.format(current)
            : current.toStringAsFixed(decimals),
        style: style,
      ),
    );
  }
}
