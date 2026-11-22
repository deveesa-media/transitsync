import 'package:flutter/material.dart';

import '../theme/app_spacing.dart';

/// Full-width button, 64dp high, icon + word (never an icon alone).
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
    final size = const Size.fromHeight(AppSizes.bigButton);
    final text = Text(label, textAlign: TextAlign.center);
    final iconWidget = Icon(icon, size: 28);
    return filled
        ? FilledButton.icon(
            onPressed: onPressed,
            style: FilledButton.styleFrom(minimumSize: size),
            icon: iconWidget,
            label: text,
          )
        : OutlinedButton.icon(
            onPressed: onPressed,
            style: OutlinedButton.styleFrom(minimumSize: size),
            icon: iconWidget,
            label: text,
          );
  }
}
