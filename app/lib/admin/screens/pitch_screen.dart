import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../core/models/ai_results.dart';
import '../../core/providers/ai_results_provider.dart';
import '../../core/services/ai_comparison_service.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/utils/context_extensions.dart';
import '../../core/widgets/async_view.dart';
import '../../core/widgets/bordered_card.dart';
import '../../core/widgets/data_source_badge.dart';
import '../widgets/admin_page.dart';

class PitchScreen extends ConsumerWidget {
  const PitchScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return AdminPage(
      title: l10n.pitchTitle,
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth >= 760
                ? (constraints.maxWidth - AppSpacing.lg) / 2
                : constraints.maxWidth;
            return Wrap(
              spacing: AppSpacing.lg,
              runSpacing: AppSpacing.lg,
              children: [
                SizedBox(
                  width: width,
                  child: _PitchStoryCard(
                    title: l10n.pitchProblemTitle,
                    body: l10n.pitchProblemBody,
                    icon: Icons.warning_amber_outlined,
                  ),
                ),
                SizedBox(
                  width: width,
                  child: _PitchStoryCard(
                    title: l10n.pitchSolutionTitle,
                    body: l10n.pitchSolutionBody,
                    icon: Icons.route_outlined,
                  ),
                ),
              ],
            );
          },
        ),
        AsyncView<AiResultsBundle>(
          value: ref.watch(aiResultsProvider),
          onRetry: () => ref.invalidate(aiResultsProvider),
          builder: (results) => _PitchImpact(results: results),
        ),
        Align(
          alignment: AlignmentDirectional.centerEnd,
          child: FilledButton.icon(
            onPressed: () => context.go('/ai'),
            icon: const Icon(Icons.auto_awesome_outlined),
            label: Text(l10n.pitchViewAi),
          ),
        ),
      ],
    );
  }
}

class _PitchStoryCard extends StatelessWidget {
  const _PitchStoryCard({
    required this.title,
    required this.body,
    required this.icon,
  });

  final String title;
  final String body;
  final IconData icon;

  @override
  Widget build(BuildContext context) => BorderedCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.md,
      children: [
        Icon(icon, size: 36),
        Text(title, style: context.text.titleLarge),
        Text(body, style: context.text.bodyLarge),
      ],
    ),
  );
}

class _PitchImpact extends StatelessWidget {
  const _PitchImpact({required this.results});

  final AiResultsBundle results;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final summary = const AiComparisonService().summarize(
      results.modelComparison,
      split: 'test',
    );
    final number = NumberFormat.decimalPattern(context.langCode)
      ..maximumFractionDigits = 2;
    return BorderedCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.md,
        children: [
          Row(
            spacing: AppSpacing.sm,
            children: [
              Expanded(
                child: Text(
                  l10n.pitchImpactTitle,
                  style: context.text.titleLarge,
                ),
              ),
              DataSourceBadge(source: results.metrics.dataSource),
            ],
          ),
          Text(l10n.pitchImpactBody, style: context.text.bodyLarge),
          if (summary == null)
            Text(l10n.pitchNoComparison)
          else ...[
            if (summary.bestBaseline case final baseline?)
              Text(
                l10n.pitchBaseline(
                  baseline.model,
                  number.format(baseline.wapePercent),
                ),
                style: context.text.titleMedium,
              ),
            Text(
              l10n.pitchBestModel(
                summary.bestModel.model,
                number.format(summary.bestModel.wapePercent),
              ),
              style: context.text.titleMedium,
            ),
            if (summary.relativeWapeReduction case final reduction?)
              Text(
                l10n.pitchRelativeImprovement(number.format(reduction)),
                style: context.text.bodyLarge,
              ),
          ],
          Text(l10n.pitchSyntheticFootnote, style: context.text.bodyMedium),
        ],
      ),
    );
  }
}
