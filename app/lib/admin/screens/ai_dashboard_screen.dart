import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/widgets.dart' as widgets;
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../core/models/ai_results.dart';
import '../../core/providers/ai_results_provider.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/utils/context_extensions.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/async_view.dart';
import '../../core/widgets/app_field_shadow.dart';
import '../../core/widgets/bordered_card.dart';
import '../../core/widgets/data_source_badge.dart';
import '../widgets/admin_page.dart';

class AiDashboardScreen extends ConsumerStatefulWidget {
  const AiDashboardScreen({super.key});

  @override
  ConsumerState<AiDashboardScreen> createState() => _AiDashboardScreenState();
}

String _compact(BuildContext context, num value) =>
    NumberFormat.compact(locale: context.langCode).format(value);

String _percent(BuildContext context, num value) =>
    (NumberFormat.decimalPattern(
      context.langCode,
    )..maximumFractionDigits = 2).format(value);

class _AiDashboardScreenState extends ConsumerState<AiDashboardScreen> {
  String? _selectedPeriod;
  String? _selectedRoute;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AdminPage(
      title: l10n.aiDashboardTitle,
      children: [
        AsyncView<AiResultsBundle>(
          value: ref.watch(aiResultsProvider),
          onRetry: () => ref.invalidate(aiResultsProvider),
          builder: (results) {
            final periods = results.modelComparison
                .map((row) => row.split)
                .toSet()
                .toList();
            final selectedPeriod = periods.contains(_selectedPeriod)
                ? _selectedPeriod!
                : periods.contains('test')
                ? 'test'
                : periods.firstOrNull;
            final routes = results.peakHours.map((row) => row.routeId).toList();
            final selectedRoute = routes.contains(_selectedRoute)
                ? _selectedRoute!
                : routes.firstOrNull;
            final modelRows =
                results.modelComparison
                    .where((row) => row.split == selectedPeriod)
                    .toList()
                  ..sort((a, b) => a.wapePercent.compareTo(b.wapePercent));
            final peakHours = results.peakHours
                .where((row) => row.routeId == selectedRoute)
                .firstOrNull;
            final ranking = results.routeRanking
                .where((row) => row.routeId == selectedRoute)
                .firstOrNull;

            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpacing.lg,
              children: [
                _SyntheticNotice(source: results.metrics.dataSource),
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  children: [
                    OutlinedButton.icon(
                      onPressed: () => context.push('/nearby'),
                      icon: const Icon(Icons.near_me_outlined),
                      label: Text(l10n.nearestStationButton),
                    ),
                    OutlinedButton.icon(
                      onPressed: () => context.push('/transparency'),
                      icon: const Icon(Icons.info_outline),
                      label: Text(l10n.transparencyTitle),
                    ),
                  ],
                ),
                _StoredMetrics(metrics: results.metrics),
                BorderedCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: AppSpacing.md,
                    children: [
                      _SectionHeading(
                        title: l10n.aiModelComparisonTitle,
                        source: results.metrics.dataSource,
                      ),
                      Text(l10n.aiPeriodFilter, style: context.text.titleSmall),
                      Wrap(
                        spacing: AppSpacing.sm,
                        children: [
                          for (final period in periods)
                            ChoiceChip(
                              label: Text(_periodLabel(context, period)),
                              selected: period == selectedPeriod,
                              labelStyle: context.text.bodyMedium?.copyWith(
                                color: period == selectedPeriod
                                    ? context.colors.onPrimary
                                    : context.colors.onSurfaceVariant,
                              ),
                              onSelected: (_) =>
                                  setState(() => _selectedPeriod = period),
                            ),
                        ],
                      ),
                      if (modelRows.isEmpty)
                        Text(l10n.aiHourlyUnavailable)
                      else ...[
                        if (selectedPeriod != null)
                          Text(
                            l10n.aiBestModel(modelRows.first.model),
                            style: context.text.titleMedium,
                          ),
                        _WapeChart(rows: modelRows),
                        for (var index = 0; index < modelRows.length; index++)
                          Text(
                            '${index + 1}. ${modelRows[index].model} · '
                            '${_percent(context, modelRows[index].wapePercent)}%',
                            style: context.text.bodyMedium,
                          ),
                      ],
                    ],
                  ),
                ),
                BorderedCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: AppSpacing.md,
                    children: [
                      _SectionHeading(
                        title: l10n.aiPeakHoursTitle,
                        source: results.metrics.dataSource,
                      ),
                      if (routes.isNotEmpty)
                        AppFieldShadow(
                          child: DropdownButtonFormField<String>(
                            initialValue: selectedRoute,
                            iconEnabledColor: context.colors.onSurface,
                            style: context.text.bodyMedium?.copyWith(
                              color: context.colors.onSurface,
                            ),
                            decoration: InputDecoration(
                              labelText: l10n.aiRouteFilter,
                            ),
                            items: [
                              for (final route in routes)
                                DropdownMenuItem(
                                  value: route,
                                  child: Text(
                                    route,
                                    style: context.text.bodyMedium?.copyWith(
                                      color: context.colors.onSurface,
                                    ),
                                  ),
                                ),
                            ],
                            onChanged: (route) =>
                                setState(() => _selectedRoute = route),
                          ),
                        ),
                      if (peakHours != null)
                        for (
                          var index = 0;
                          index < peakHours.peakHours.length;
                          index++
                        )
                          Text(
                            l10n.aiPeakHour(
                              formatClock(peakHours.peakHours[index] * 60),
                              _compact(
                                context,
                                peakHours.averagePassengers[index],
                              ),
                            ),
                            style: context.text.bodyLarge,
                          ),
                      if (ranking != null) ...[
                        const Divider(),
                        Text(
                          l10n.aiRouteRankingTitle,
                          style: context.text.titleMedium,
                        ),
                        Text(
                          l10n.aiAveragePerHour(
                            _compact(context, ranking.averagePerHour),
                          ),
                        ),
                        Text(
                          l10n.aiMaxHour(
                            _compact(context, ranking.maximumInOneHour),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                _UnavailableCard(
                  title: l10n.aiForecastCapacityTitle,
                  message: l10n.aiForecastUnavailable,
                ),
                _UnavailableCard(
                  title: l10n.aiHeatmapTitle,
                  message: l10n.aiHourlyUnavailable,
                ),
                BorderedCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: AppSpacing.md,
                    children: [
                      Text(
                        l10n.comparisonTitle,
                        style: context.text.titleLarge,
                      ),
                      Text(l10n.comparisonUnavailable),
                      Align(
                        alignment: AlignmentDirectional.centerEnd,
                        child: TextButton.icon(
                          onPressed: () => context.push('/comparison'),
                          icon: const Icon(Icons.open_in_new),
                          label: Text(l10n.comparisonTitle),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ],
    );
  }

  String _periodLabel(BuildContext context, String period) => switch (period) {
    'test' => context.l10n.aiTestPeriod,
    'validation' => context.l10n.aiValidationPeriod,
    _ => period,
  };
}

class _StoredMetrics extends StatelessWidget {
  const _StoredMetrics({required this.metrics});

  final AiMetrics metrics;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final formatter = NumberFormat.decimalPattern(context.langCode)
      ..maximumFractionDigits = 2;
    return BorderedCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.md,
        children: [
          Text(metrics.modelName, style: context.text.titleLarge),
          Text(
            l10n.aiTrainPeriod(metrics.trainPeriod[0], metrics.trainPeriod[1]),
            style: context.text.bodyMedium,
          ),
          Wrap(
            spacing: AppSpacing.lg,
            runSpacing: AppSpacing.md,
            children: [
              _Metric(
                label: 'MAE',
                value: formatter.format(metrics.testMetrics['MAE']!),
              ),
              _Metric(
                label: 'RMSE',
                value: formatter.format(metrics.testMetrics['RMSE']!),
              ),
              _Metric(
                label: 'R²',
                value: formatter.format(metrics.testMetrics['R2']!),
              ),
              _Metric(
                label: 'WAPE',
                value: '${formatter.format(metrics.testMetrics['WAPE_%']!)}%',
              ),
            ],
          ),
          DataSourceBadge(source: metrics.dataSource),
        ],
      ),
    );
  }
}

class _Metric extends StatelessWidget {
  const _Metric({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 140,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: context.text.bodySmall),
        Text(value, style: context.text.titleLarge),
      ],
    ),
  );
}

class _SyntheticNotice extends StatelessWidget {
  const _SyntheticNotice({required this.source});

  final String source;

  @override
  Widget build(BuildContext context) => BorderedCard(
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.sm,
      children: [
        DataSourceBadge(source: source),
        Expanded(
          child: Text(
            context.l10n.aiSyntheticNotice,
            style: context.text.bodyMedium,
          ),
        ),
      ],
    ),
  );
}

class _SectionHeading extends StatelessWidget {
  const _SectionHeading({required this.title, required this.source});

  final String title;
  final String source;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(child: Text(title, style: context.text.titleLarge)),
      DataSourceBadge(source: source),
    ],
  );
}

class _UnavailableCard extends StatelessWidget {
  const _UnavailableCard({required this.title, required this.message});

  final String title;
  final String message;

  @override
  Widget build(BuildContext context) => BorderedCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.sm,
      children: [
        Text(title, style: context.text.titleLarge),
        Text(message, style: context.text.bodyMedium),
      ],
    ),
  );
}

class _WapeChart extends StatelessWidget {
  const _WapeChart({required this.rows});

  final List<ModelComparisonRow> rows;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final maximum = rows
        .map((row) => row.wapePercent)
        .reduce((first, second) => first > second ? first : second);
    final number = NumberFormat.decimalPattern(context.langCode)
      ..maximumFractionDigits = 1;
    return SizedBox(
      height: 240,
      child: Directionality(
        textDirection: widgets.TextDirection.ltr,
        child: BarChart(
          BarChartData(
            minY: 0,
            maxY: maximum * 1.2,
            borderData: FlBorderData(show: false),
            gridData: FlGridData(
              drawVerticalLine: false,
              getDrawingHorizontalLine: (value) =>
                  FlLine(color: colors.outlineVariant, strokeWidth: 1),
            ),
            titlesData: FlTitlesData(
              topTitles: const AxisTitles(
                sideTitles: SideTitles(showTitles: false),
              ),
              rightTitles: const AxisTitles(
                sideTitles: SideTitles(showTitles: false),
              ),
              bottomTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  interval: 1,
                  reservedSize: 28,
                  getTitlesWidget: (value, meta) => Text(
                    '${value.toInt() + 1}',
                    style: context.text.bodySmall,
                  ),
                ),
              ),
              leftTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: 44,
                  getTitlesWidget: (value, meta) =>
                      Text(number.format(value), style: context.text.bodySmall),
                ),
              ),
            ),
            barTouchData: BarTouchData(
              touchTooltipData: BarTouchTooltipData(
                getTooltipItem: (group, groupIndex, rod, rodIndex) =>
                    BarTooltipItem(
                      '${rows[groupIndex].model}\n'
                      '${number.format(rod.toY)}%',
                      context.text.bodySmall!,
                    ),
              ),
            ),
            barGroups: [
              for (var index = 0; index < rows.length; index++)
                BarChartGroupData(
                  x: index,
                  barRods: [
                    BarChartRodData(
                      toY: rows[index].wapePercent,
                      color: colors.primary,
                      width: 14,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}
