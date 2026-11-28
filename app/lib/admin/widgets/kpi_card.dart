import 'package:flutter/material.dart';

import '../../core/motion/count_up.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/context_extensions.dart';
import '../../core/widgets/bordered_card.dart';

/// One big number with a plain label, like a departure board.
/// The number counts up when the card appears.
class KpiCard extends StatelessWidget {
  const KpiCard({
    super.key,
    required this.label,
    required this.number,
    required this.icon,
    this.decimals = 0,
    this.grouping = false,
    this.unit,
  });

  final String label;
  final double number;
  final int decimals;
  final bool grouping;
  final String? unit;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 250,
      child: BorderedCard(
        hardShadow: true,
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: AppSpacing.sm,
          children: [
            Row(
              spacing: AppSpacing.sm,
              children: [
                Icon(icon, color: context.colors.secondary),
                Expanded(
                  child: Text(
                    label,
                    style: context.text.bodyLarge?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              spacing: 6,
              children: [
                CountUp(
                  value: number,
                  decimals: decimals,
                  grouping: grouping,
                  style: AppNumbers.display(context, size: 48),
                ),
                if (unit != null) Text(unit!, style: context.text.titleMedium),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
