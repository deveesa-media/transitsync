import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/models/analytics.dart';
import '../../core/motion/appear_builder.dart';
import '../../core/motion/count_up.dart';
import '../../core/motion/motion_tokens.dart';
import '../../core/providers/transit_providers.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/context_extensions.dart';
import '../../core/widgets/async_view.dart';
import '../../core/widgets/bordered_card.dart';
import '../widgets/admin_page.dart';
import '../widgets/comparison_bar.dart';

/// The "before / after" screen: the proof that TransitSync helps.
class PerformanceScreen extends ConsumerWidget {
  const PerformanceScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return AdminPage(
      title: l10n.perfTitle,
      children: [
        AsyncView<List<PerformanceMetric>>(
          value: ref.watch(performanceProvider),
          onRetry: () => ref.invalidate(performanceProvider),
          builder: (metrics) {
            if (metrics.isEmpty) return const SizedBox.shrink();
            final hero = metrics.first;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpacing.md,
              children: [
                BorderedCard(
                  color: context.colors.primary,
                  hardShadow: true,
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: AppSpacing.sm,
                    children: [
                      CountUpBuilder(
                        value: hero.improvementPercent.toDouble(),
                        duration: MotionTokens.performanceCount,
                        builder: (context, current) => Text(
                          l10n.improvedBy(current.round()),
                          style: AppNumbers.display(
                            context,
                            size: 56,
                            color: context.colors.onPrimary,
                          ),
                        ),
                      ),
                      Text(
                        _title(l10n, hero.id),
                        style: context.text.titleLarge?.copyWith(
                          color: context.colors.onPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
                for (var i = 0; i < metrics.length; i++)
                  Reveal(
                    delay: MotionTokens.staggerDelay(
                      i,
                      initial: MotionTokens.fast,
                    ),
                    child: _MetricCard(metric: metrics[i]),
                  ),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: AppSpacing.sm,
                  children: [
                    Icon(
                      Icons.info_outline,
                      color: context.colors.onSurfaceVariant,
                    ),
                    Expanded(
                      child: Text(
                        l10n.simulatedNote,
                        style: context.text.bodyMedium?.copyWith(
                          color: context.colors.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            );
          },
        ),
      ],
    );
  }
}

String _title(AppLocalizations l10n, PerformanceMetricId id) => switch (id) {
  PerformanceMetricId.avgWait => l10n.metricAvgWait,
  PerformanceMetricId.utilization => l10n.metricUtilization,
  PerformanceMetricId.crowdedHours => l10n.metricCrowded,
};

class _MetricCard extends StatelessWidget {
  const _MetricCard({required this.metric});

  final PerformanceMetric metric;

  String _fmt(double v) =>
      v == v.roundToDouble() ? '${v.round()}' : v.toStringAsFixed(1);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final maxValue = math.max(metric.traditional, metric.transitSync);
    return BorderedCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.md,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  _title(l10n, metric.id),
                  style: context.text.titleLarge,
                ),
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                spacing: 6,
                children: [
                  Icon(Icons.trending_up, color: context.transit.crowdLow),
                  Text(
                    l10n.improvedBy(metric.improvementPercent),
                    style: context.text.titleMedium,
                  ),
                ],
              ),
            ],
          ),
          ComparisonBar(
            label: l10n.perfTraditional,
            value: metric.traditional,
            max: maxValue,
            color: context.colors.onSurfaceVariant,
            valueText: _fmt(metric.traditional),
          ),
          ComparisonBar(
            label: l10n.perfTransitSync,
            value: metric.transitSync,
            max: maxValue,
            color: context.colors.secondary,
            valueText: _fmt(metric.transitSync),
          ),
        ],
      ),
    );
  }
}
