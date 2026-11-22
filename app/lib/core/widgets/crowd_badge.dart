import 'package:flutter/material.dart';

import '../../l10n/generated/app_localizations.dart';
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
    final l10n = context.l10n;
    final color = level.color(context.transit);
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
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color, width: 2),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 6,
        children: [
          Icon(level.icon, size: 18, color: color),
          Flexible(
            child: Text(
              label,
              style: context.text.bodyMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}
