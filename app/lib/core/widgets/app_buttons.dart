import 'package:flutter/material.dart';

import '../theme/app_button.dart';

/// Full-width button with an icon and label.
class BigButton extends StatelessWidget {
  const BigButton({
    super.key,
    required this.label,
    required this.icon,
    required this.onPressed,
    this.filled = true,
  });

  final String label;
  final IconData icon;
  final VoidCallback? onPressed;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final child = Text(label, textAlign: TextAlign.center);
    return filled
        ? AppButton.primary(onPressed: onPressed, icon: icon, child: child)
        : AppButton.secondary(onPressed: onPressed, icon: icon, child: child);
  }
}
