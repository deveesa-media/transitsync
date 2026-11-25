import 'package:flutter/material.dart';

import '../theme/app_spacing.dart';
import '../utils/context_extensions.dart';

class SkeletonLoader extends StatelessWidget {
  const SkeletonLoader({super.key});

  @override
  Widget build(BuildContext context) => Semantics(
    label: context.l10n.loading,
    child: ExcludeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.md,
        children: [
          const _SkeletonBlock(width: 180, height: 22),
          for (var index = 0; index < 3; index++)
            _SkeletonBlock(
              height: index == 0 ? 92 : 72,
              width: double.infinity,
            ),
        ],
      ),
    ),
  );
}

class _SkeletonBlock extends StatelessWidget {
  const _SkeletonBlock({required this.width, required this.height});

  final double width;
  final double height;

  @override
  Widget build(BuildContext context) => Container(
    width: width,
    height: height,
    decoration: BoxDecoration(
      color: context.colors.surfaceContainerHighest,
      borderRadius: BorderRadius.circular(AppSizes.radius),
      border: Border.all(
        color: context.transit.outline.withValues(alpha: 0.35),
        width: AppSizes.border,
      ),
    ),
  );
}
