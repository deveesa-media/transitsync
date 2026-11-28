import 'package:flutter/material.dart';

import '../../core/models/enums.dart';
import '../../core/models/network.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/context_extensions.dart';
import '../../core/widgets/bordered_card.dart';
import '../../core/widgets/crowd_badge.dart';
import '../../core/widgets/mode_ui.dart';

/// One line: code, name, how full it is, how many vehicles, health.
class LineLoadCard extends StatelessWidget {
  const LineLoadCard({super.key, required this.line});

  final LineStatus line;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final transit = context.transit;
    final crowdColor = line.crowd.color(transit);
    final delayed = line.health == LineHealth.delayed;
    final healthColor = delayed
        ? context.colors.onSurface
        : context.colors.primary;

    return BorderedCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.md,
        children: [
          Row(
            spacing: AppSpacing.md,
            children: [
              ModeIcon(mode: line.mode, size: 48),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      line.code,
                      style: AppNumbers.display(context, size: 28),
                    ),
                    Text(
                      line.name.of(context.langCode),
                      style: context.text.bodyMedium?.copyWith(
                        color: context.colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                spacing: 6,
                children: [
                  Icon(
                    delayed ? Icons.warning_amber_rounded : Icons.check_circle,
                    color: healthColor,
                  ),
                  Text(
                    delayed ? l10n.healthDelayed : l10n.healthNormal,
                    style: context.text.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ],
          ),
          Row(
            spacing: AppSpacing.md,
            children: [
              Expanded(
                child: LinearProgressIndicator(
                  value: line.loadPercent / 100,
                  minHeight: 16,
                  borderRadius: BorderRadius.circular(8),
                  color: crowdColor,
                  backgroundColor: context.colors.surfaceContainerHighest,
                ),
              ),
              Text(
                l10n.loadPercent(line.loadPercent),
                style: context.text.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          Wrap(
            spacing: AppSpacing.md,
            runSpacing: AppSpacing.sm,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              CrowdBadge(level: line.crowd),
              Text(
                l10n.vehiclesCount(line.vehicles),
                style: context.text.bodyLarge,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
