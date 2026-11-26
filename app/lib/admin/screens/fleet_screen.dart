import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/models/analytics.dart';
import '../../core/motion/appear_builder.dart';
import '../../core/motion/motion_tokens.dart';
import '../../core/providers/transit_providers.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/context_extensions.dart';
import '../../core/widgets/async_view.dart';
import '../../core/widgets/bordered_card.dart';
import '../../core/widgets/mode_ui.dart';
import '../widgets/admin_page.dart';
import '../widgets/comparison_bar.dart';

class FleetScreen extends ConsumerWidget {
  const FleetScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return AdminPage(
      title: l10n.fleetTitle,
      children: [
        AsyncView<List<FleetAllocation>>(
          value: ref.watch(fleetProvider),
          onRetry: () => ref.invalidate(fleetProvider),
          builder: (items) {
            var maxValue = 1;
            var moved = 0;
            for (final item in items) {
              maxValue = math.max(
                maxValue,
                math.max(item.current, item.suggested),
              );
              if (item.delta > 0) moved += item.delta;
            }
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpacing.md,
              children: [
                BorderedCard(
                  color: context.colors.primary,
                  hardShadow: true,
                  child: Row(
                    spacing: AppSpacing.md,
                    children: [
                      Icon(
                        Icons.swap_horiz,
                        color: context.colors.onPrimary,
                        size: 32,
                      ),
                      Expanded(
                        child: Text(
                          l10n.fleetSummary(moved),
                          style: context.text.titleMedium?.copyWith(
                            color: context.colors.onPrimary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                for (var i = 0; i < items.length; i++)
                  Reveal(
                    delay: MotionTokens.staggerDelay(
                      i,
                      initial: MotionTokens.fast,
                    ),
                    child: _FleetRow(
                      item: items[i],
                      maxValue: maxValue.toDouble(),
                    ),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }
}

class _FleetRow extends StatelessWidget {
  const _FleetRow({required this.item, required this.maxValue});

  final FleetAllocation item;
  final double maxValue;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final delta = item.delta;
    final deltaText = delta > 0
        ? '+$delta'
        : (delta < 0 ? '\u2212${delta.abs()}' : '0');
    return BorderedCard(
      child: Column(
        spacing: AppSpacing.md,
        children: [
          Row(
            spacing: AppSpacing.md,
            children: [
              ModeIcon(mode: item.mode, size: 40),
              Expanded(
                child: Text(
                  item.code,
                  style: AppNumbers.display(context, size: 26),
                ),
              ),
              Text(deltaText, style: AppNumbers.display(context, size: 28)),
            ],
          ),
          ComparisonBar(
            label: l10n.fleetNow,
            value: item.current.toDouble(),
            max: maxValue,
            color: context.colors.onSurfaceVariant,
            valueText: '${item.current}',
          ),
          ComparisonBar(
            label: l10n.fleetSuggested,
            value: item.suggested.toDouble(),
            max: maxValue,
            color: context.colors.secondary,
            valueText: '${item.suggested}',
          ),
        ],
      ),
    );
  }
}
