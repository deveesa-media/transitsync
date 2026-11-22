import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/models/analytics.dart';
import '../../core/models/network.dart';
import '../../core/providers/transit_providers.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/utils/context_extensions.dart';
import '../../core/widgets/async_view.dart';
import '../widgets/admin_page.dart';
import '../widgets/kpi_card.dart';
import '../widgets/line_load_card.dart';

class OverviewScreen extends ConsumerWidget {
  const OverviewScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final number = NumberFormat.decimalPattern('en');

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
              KpiCard(
                label: l10n.kpiPassengers,
                value: number.format(stats.passengersToday),
                icon: Icons.groups,
              ),
              KpiCard(
                label: l10n.kpiAvgWait,
                value: stats.avgWaitMinutes.toStringAsFixed(1),
                unit: l10n.minUnit,
                icon: Icons.timer_outlined,
              ),
              KpiCard(
                label: l10n.kpiBusyLines,
                value: '${stats.busyLines}',
                icon: Icons.warning_amber_rounded,
              ),
              KpiCard(
                label: l10n.kpiFleetUse,
                value: '${stats.fleetUsePercent}',
                unit: '%',
                icon: Icons.directions_bus_outlined,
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
                for (final line in busiest.take(3)) LineLoadCard(line: line),
              ],
            );
          },
        ),
      ],
    );
  }
}
