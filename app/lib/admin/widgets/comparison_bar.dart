import 'package:flutter/material.dart';

import '../../core/motion/motion.dart';
import '../../core/motion/motion_tokens.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/context_extensions.dart';

/// A labelled horizontal bar that grows when it appears. Used for
/// "now vs suggested" and "traditional vs TransitSync". The number is
/// always written next to it.
class ComparisonBar extends StatelessWidget {
  const ComparisonBar({
    super.key,
    required this.label,
    required this.value,
    required this.max,
    required this.color,
    required this.valueText,
  });

  final String label;
  final double value;
  final double max;
  final Color color;
  final String valueText;

  @override
  Widget build(BuildContext context) {
    final fraction = max <= 0 ? 0.0 : (value / max).clamp(0.02, 1.0).toDouble();
    return Row(
      spacing: 12,
      children: [
        SizedBox(
          width: 140,
          child: Text(
            label,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: context.text.bodyMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        Expanded(
          child: Container(
            height: 28,
            decoration: BoxDecoration(
              color: context.colors.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(8),
            ),
            child: TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: 0, end: fraction),
              duration: motion(context, MotionTokens.comparisonBar),
              curve: MotionTokens.standardCurve,
              builder: (context, animated, _) => FractionallySizedBox(
                alignment: AlignmentDirectional.centerStart,
                widthFactor: animated,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ),
          ),
        ),
        SizedBox(
          width: 64,
          child: Text(
            valueText,
            textAlign: TextAlign.end,
            style: AppNumbers.display(context, size: 22),
          ),
        ),
      ],
    );
  }
}
