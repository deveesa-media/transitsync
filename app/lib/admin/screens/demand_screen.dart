import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' show NumberFormat;

import '../../core/models/analytics.dart';
import '../../core/motion/appear_builder.dart';
import '../../core/motion/motion_tokens.dart';
import '../../core/providers/transit_providers.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/utils/context_extensions.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/async_view.dart';
import '../../core/widgets/bordered_card.dart';
import '../widgets/admin_page.dart';

class DemandScreen extends ConsumerStatefulWidget {
  const DemandScreen({super.key});

  @override
  ConsumerState<DemandScreen> createState() => _DemandScreenState();
}

class _DemandScreenState extends ConsumerState<DemandScreen> {
  String? _selectedCode;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AdminPage(
      title: l10n.demandTitle,
      children: [
        AsyncView<List<LineDemand>>(
          value: ref.watch(demandProvider),
          onRetry: () => ref.invalidate(demandProvider),
          builder: (lines) {
            if (lines.isEmpty) return const SizedBox.shrink();
            final selected = lines.firstWhere(
              (line) => line.code == _selectedCode,
              orElse: () => lines.first,
            );
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpacing.lg,
              children: [
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  children: [
                    for (final line in lines)
                      ChoiceChip(
                        label: Text(line.code),
                        selected: line.code == selected.code,
                        showCheckmark: true,
                        selectedColor: context.colors.primary,
                        backgroundColor: context.colors.surface,
                        side: BorderSide(
                          color: context.transit.outline,
                          width: 2,
                        ),
                        labelStyle: context.text.titleMedium?.copyWith(
                          color: line.code == selected.code
                              ? context.colors.onPrimary
                              : null,
                        ),
                        onSelected: (_) =>
                            setState(() => _selectedCode = line.code),
                      ),
                  ],
                ),
                BorderedCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: AppSpacing.md,
                    children: [
                      Text(
                        l10n.peakHourLabel(
                          formatClock(selected.peak.hour * 60),
                        ),
                        style: context.text.titleLarge,
                      ),
                      const _Legend(),
                      SizedBox(
                        height: 340,
                        child: AppearBuilder(
                          key: ValueKey(selected.code),
                          duration: MotionTokens.demandChart,
                          curve: MotionTokens.emphasizedCurve,
                          builder: (context, t) => ClipRect(
                            clipper: _RevealClipper(t),
                            child: _DemandChart(line: selected),
                          ),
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
}

/// Shows only the left part of the chart: the line seems to draw itself.
class _RevealClipper extends CustomClipper<Rect> {
  const _RevealClipper(this.fraction);

  final double fraction;

  @override
  Rect getClip(Size size) =>
      Rect.fromLTWH(0, 0, size.width * fraction.clamp(0.0, 1.0), size.height);

  @override
  bool shouldReclip(_RevealClipper oldClipper) =>
      oldClipper.fraction != fraction;
}

class _Legend extends StatelessWidget {
  const _Legend();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    Widget item(Color color, String label, {bool dashed = false}) => Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 8,
      children: [
        Container(
          width: 28,
          height: dashed ? 0 : 5,
          decoration: BoxDecoration(
            color: dashed ? null : color,
            border: dashed
                ? Border(top: BorderSide(color: color, width: 4))
                : null,
          ),
        ),
        Text(label, style: context.text.bodyMedium),
      ],
    );

    return Wrap(
      spacing: AppSpacing.lg,
      runSpacing: AppSpacing.sm,
      children: [
        item(context.colors.secondary, l10n.legendPredicted, dashed: true),
        item(context.colors.onSurface, l10n.legendActual),
      ],
    );
  }
}

class _DemandChart extends StatelessWidget {
  const _DemandChart({required this.line});

  final LineDemand line;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final labelStyle = context.text.bodyMedium?.copyWith(
      color: colors.onSurfaceVariant,
      fontSize: 13,
    );
    final compact = NumberFormat.compact(locale: 'en');

    final predicted = <FlSpot>[
      for (final p in line.points)
        FlSpot(p.hour.toDouble(), p.predicted.toDouble()),
    ];
    final actual = <FlSpot>[
      for (final p in line.points)
        if (p.actual != null) FlSpot(p.hour.toDouble(), p.actual!.toDouble()),
    ];

    // Keep the time axis left-to-right in every language.
    return Directionality(
      textDirection: TextDirection.ltr,
      child: LineChart(
        LineChartData(
          minX: 0,
          maxX: 23,
          minY: 0,
          borderData: FlBorderData(show: false),
          gridData: FlGridData(
            drawVerticalLine: false,
            getDrawingHorizontalLine: (value) =>
                FlLine(color: colors.outlineVariant, strokeWidth: 1.5),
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
                interval: 3,
                reservedSize: 32,
                getTitlesWidget: (value, meta) => Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    formatClock(value.toInt() * 60),
                    style: labelStyle,
                  ),
                ),
              ),
            ),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 48,
                getTitlesWidget: (value, meta) =>
                    Text(compact.format(value), style: labelStyle),
              ),
            ),
          ),
          lineBarsData: [
            LineChartBarData(
              spots: predicted,
              isCurved: true,
              color: colors.secondary,
              barWidth: 4,
              isStrokeCapRound: true,
              dashArray: [8, 6],
              dotData: const FlDotData(show: false),
            ),
            LineChartBarData(
              spots: actual,
              isCurved: true,
              color: colors.onSurface,
              barWidth: 4,
              isStrokeCapRound: true,
              dotData: const FlDotData(show: false),
            ),
          ],
        ),
      ),
    );
  }
}
