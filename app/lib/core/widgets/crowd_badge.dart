import 'package:flutter/material.dart';

import '../models/enums.dart';
import '../theme/app_colors.dart';
import '../utils/context_extensions.dart';

extension CrowdLevelUi on CrowdLevel {
  Color color(TransitColors t) => switch (this) {
    CrowdLevel.low => t.crowdLow,
    CrowdLevel.medium => t.crowdMedium,
    CrowdLevel.high => t.crowdHigh,
  };

  /// Different SHAPES, so the level is readable without color vision.
  IconData get icon => switch (this) {
    CrowdLevel.low => Icons.circle,
    CrowdLevel.medium => Icons.contrast,
    CrowdLevel.high => Icons.warning_amber_rounded,
  };

  String label(AppLocalizations l10n) => switch (this) {
    CrowdLevel.low => l10n.crowdLow,
    CrowdLevel.medium => l10n.crowdMedium,
    CrowdLevel.high => l10n.crowdHigh,
  };
}

/// Crowd level = color + icon + words (+ where the info comes from).
class CrowdBadge extends StatelessWidget {
  const CrowdBadge({super.key, required this.level, this.source});

  final CrowdLevel level;
  final CrowdSource? source;

  @override
  Widget build(BuildContext context) {
    final foreground = Theme.of(context).brightness == Brightness.dark
        ? Colors.white
        : AppColors.textOnCard;
    final l10n = context.l10n;
    final sourceText = switch (source) {
      CrowdSource.live => l10n.sourceLive,
      CrowdSource.predicted => l10n.sourcePredicted,
      null => null,
    };
    final label = sourceText == null
        ? level.label(l10n)
        : '${level.label(l10n)} · $sourceText';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: context.colors.primary,
        borderRadius: BorderRadius.circular(16),
        border: Border.fromBorderSide(
          BorderSide(color: context.colors.outline),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 6,
        children: [
          Icon(level.icon, size: 18, color: foreground),
          Flexible(
            child: Text(label, style: AppTextStyles.button(color: foreground)),
          ),
        ],
      ),
    );
  }
}
