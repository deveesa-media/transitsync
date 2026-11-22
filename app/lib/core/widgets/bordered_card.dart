import 'package:flutter/material.dart';

import '../theme/app_spacing.dart';
import '../utils/context_extensions.dart';

/// Flat card with a thick outline and an optional hard (non-blurred) shadow.
/// Same look in day and night mode; no gradients, no glass.
class BorderedCard extends StatelessWidget {
  const BorderedCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(AppSpacing.md),
    this.color,
    this.onTap,
    this.hardShadow = false,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color? color;
  final VoidCallback? onTap;
  final bool hardShadow;

  @override
  Widget build(BuildContext context) {
    final transit = context.transit;
    final radius = BorderRadius.circular(AppSizes.radius);
    final content = Padding(padding: padding, child: child);

    Widget card = Material(
      color: color ?? context.colors.surface,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: radius,
        side: BorderSide(color: transit.outline, width: AppSizes.border),
      ),
      child: onTap == null ? content : InkWell(onTap: onTap, child: content),
    );

    if (hardShadow) {
      card = DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: radius,
          boxShadow: [BoxShadow(color: transit.hardShadow, offset: const Offset(4, 4))],
        ),
        child: card,
      );
    }
    return card;
  }
}
