import 'package:flutter/material.dart';

import 'motion.dart';
import 'motion_tokens.dart';

class MotionIconSwitcher extends StatelessWidget {
  const MotionIconSwitcher({
    super.key,
    required this.icon,
    required this.state,
    this.size,
    this.color,
  });

  final IconData icon;
  final Object state;
  final double? size;
  final Color? color;

  @override
  Widget build(BuildContext context) => AnimatedSwitcher(
    duration: motion(context, MotionTokens.fast),
    switchInCurve: MotionTokens.standardCurve,
    switchOutCurve: MotionTokens.standardCurve,
    transitionBuilder: (child, animation) =>
        ScaleTransition(scale: animation, child: child),
    child: Icon(icon, key: ValueKey(state), size: size, color: color),
  );
}
