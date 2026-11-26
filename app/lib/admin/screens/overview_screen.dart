import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/models/analytics.dart';
import '../../core/models/network.dart';
import '../../core/motion/appear_builder.dart';
import '../../core/motion/motion_tokens.dart';
import '../../core/providers/transit_providers.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/utils/context_extensions.dart';
import '../../core/widgets/async_view.dart';
import '../../core/widgets/backend_pending_notice.dart';
import '../widgets/admin_page.dart';
import '../widgets/kpi_card.dart';
import '../widgets/line_load_card.dart';

class OverviewScreen extends ConsumerWidget {
  const OverviewScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;

    return AdminPage(
      title: l10n.navOverview,
      children: [
        AsyncView<OverviewStats>(
          value: ref.watch(overviewProvider),
          onRetry: () => ref.invalidate(overviewProvider),
          builder: (stats) => Wrap(
            spacing: AppSpacing.lg,
            runSpacing: AppSpacing.lg,
            children: [
              Reveal(
                child: KpiCard(
                  label: l10n.kpiPassengers,
                  number: stats.passengersToday.toDouble(),
                  grouping: true,
                  icon: Icons.groups,
                ),
              ),
              Reveal(
                delay: MotionTokens.staggerDelay(1),
                child: KpiCard(
                  label: l10n.kpiAvgWait,
                  number: stats.avgWaitMinutes,
                  decimals: 1,
                  unit: l10n.minUnit,
                  icon: Icons.timer_outlined,
                ),
              ),
              Reveal(
                delay: MotionTokens.staggerDelay(2),
                child: KpiCard(
                  label: l10n.kpiBusyLines,
                  number: stats.busyLines.toDouble(),
                  icon: Icons.warning_amber_rounded,
                ),
              ),
              Reveal(
                delay: MotionTokens.staggerDelay(3),
                child: KpiCard(
                  label: l10n.kpiFleetUse,
                  number: stats.fleetUsePercent.toDouble(),
                  unit: '%',
                  icon: Icons.directions_bus_outlined,
                ),
              ),
            ],
          ),
        ),
        Text(l10n.busiestLines, style: context.text.headlineSmall),
        AsyncView<List<LineStatus>>(
          value: ref.watch(lineStatusProvider),
          onRetry: () => ref.invalidate(lineStatusProvider),
          builder: (lines) {
            final busiest = [...lines]
              ..sort((a, b) => b.loadPercent.compareTo(a.loadPercent));
            return Column(
              spacing: AppSpacing.md,
              children: [
                for (var i = 0; i < busiest.take(3).length; i++)
                  Reveal(
                    delay: MotionTokens.staggerDelay(
                      i,
                      initial: MotionTokens.normal,
                    ),
                    child: LineLoadCard(line: busiest[i]),
                  ),
              ],
            );
          },
        ),
        Text(l10n.cityCarbonTitle, style: context.text.headlineSmall),
        const BackendPendingNotice(),
      ],
    );
  }
}
