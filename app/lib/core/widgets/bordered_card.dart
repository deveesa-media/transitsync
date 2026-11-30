import 'package:flutter/material.dart';

import '../theme/app_spacing.dart';
import 'app_card.dart';

/// Backwards-compatible wrapper around the theme-aware shared card.
class BorderedCard extends StatelessWidget {
  const BorderedCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(AppSpacing.md),
    this.margin = const EdgeInsets.only(bottom: 12),
    this.color,
    this.onTap,
    this.hardShadow = false,
    this.borderColor,
    this.borderWidth = 1.5,
    this.leftBorderWidth = 0,
    this.borderRadius = const BorderRadius.all(Radius.circular(16)),
    this.disableTapAnimation = false,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry margin;
  final Color? color;
  final VoidCallback? onTap;
  final bool hardShadow;
  final Color? borderColor;
  final double borderWidth;
  final double leftBorderWidth;
  final BorderRadius borderRadius;
  final bool disableTapAnimation;

  @override
  Widget build(BuildContext context) => AppCard(
    padding: padding,
    margin: margin,
    color: color,
    onTap: onTap,
    hardShadow: hardShadow,
    borderColor: borderColor,
    borderWidth: borderWidth,
    leftBorderWidth: leftBorderWidth,
    borderRadius: borderRadius,
    disableTapAnimation: disableTapAnimation,
    child: child,
  );
}
