import 'package:flutter/material.dart';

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
  Widget build(BuildContext context) =>
      Icon(icon, key: ValueKey(state), size: size, color: color);
}
