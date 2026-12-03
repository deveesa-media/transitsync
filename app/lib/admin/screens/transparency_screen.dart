import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/models/ai_results.dart';
import '../../core/providers/ai_results_provider.dart';
import '../../core/services/transparency_service.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/utils/context_extensions.dart';
import '../../core/widgets/async_view.dart';
import '../../core/widgets/bordered_card.dart';
import '../../core/widgets/data_source_badge.dart';
import '../widgets/admin_page.dart';

class TransparencyScreen extends ConsumerWidget {
  const TransparencyScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => AdminPage(
    title: context.l10n.transparencyTitle,
    children: [
      AsyncView<List<SourceRecordCount>>(
        value: ref.watch(sourceRecordCountsProvider),
        onRetry: () => ref.invalidate(sourceRecordCountsProvider),
        builder: (counts) => _SourceBreakdown(
          counts: counts,
          service: ref.read(transparencyServiceProvider),
        ),
      ),
      AsyncView<SourceConfiguration>(
        value: ref.watch(sourceConfigurationProvider),
        onRetry: () => ref.invalidate(sourceConfigurationProvider),
        builder: (configuration) =>
            _SourceLicenses(configuration: configuration),
      ),
    ],
  );
}

class _SourceBreakdown extends StatelessWidget {
  const _SourceBreakdown({required this.counts, required this.service});

  final List<SourceRecordCount> counts;
  final TransparencyService service;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final total = counts.fold<int>(0, (sum, record) => sum + record.count);
    final integer = NumberFormat.decimalPattern(context.langCode);
    final percentage = NumberFormat.decimalPattern(context.langCode)
      ..maximumFractionDigits = 1;
    return BorderedCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.md,
        children: [
          Text(l10n.sourceBreakdownTitle, style: context.text.titleLarge),
          Text(l10n.sourceBreakdownNote, style: context.text.bodyMedium),
          for (final record in counts)
            Row(
              children: [
                DataSourceBadge(source: record.source.json),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Text(
                    l10n.sourceCountPercent(
                      integer.format(record.count),
                      percentage.format(
                        service.percentage(record.count, total),
                      ),
                    ),
                    style: context.text.bodyMedium,
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

class _SourceLicenses extends StatelessWidget {
  const _SourceLicenses({required this.configuration});

  final SourceConfiguration configuration;

  @override
  Widget build(BuildContext context) {
    final groups = <String, List<TransitSource>>{};
    for (final source in configuration.transitSources) {
      final key = '${source.publisher}|${source.license}|${source.url}';
      groups.putIfAbsent(key, () => []).add(source);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.md,
      children: [
        BorderedCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.md,
            children: [
              Text(
                context.l10n.sourceLicenseTitle,
                style: context.text.titleLarge,
              ),
              for (final sources in groups.values)
                ExpansionTile(
                  tilePadding: EdgeInsets.zero,
                  title: Text(
                    '${sources.first.publisher} · ${sources.first.license}',
                    style: context.text.titleMedium,
                  ),
                  subtitle: SelectableText(sources.first.url),
                  children: [
                    for (final source in sources)
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(source.name),
                        subtitle: source.notes == null
                            ? null
                            : Text(source.notes!),
                        trailing: DataSourceBadge(source: source.type),
                      ),
                  ],
                ),
            ],
          ),
        ),
        BorderedCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: AppSpacing.sm,
            children: [
              if (configuration.aiDataSource == 'simulation' ||
                  configuration.aiDataSource == 'synthetic')
                Text(
                  context.l10n.sourceAttribution,
                  style: context.text.titleMedium,
                )
              else
                Row(
                  spacing: AppSpacing.sm,
                  children: [
                    DataSourceBadge(source: configuration.aiDataSource),
                    Text(
                      context.l10n.sourceAttribution,
                      style: context.text.titleMedium,
                    ),
                  ],
                ),
            ],
          ),
        ),
      ],
    );
  }
}
