import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/config/emission_factors.dart';
import '../../core/providers/carbon_impact_provider.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/utils/context_extensions.dart';
import '../../core/widgets/async_view.dart';
import '../../core/widgets/bordered_card.dart';
import '../../core/widgets/content_width.dart';
import '../../core/widgets/transit_app_bar.dart';

class GreenImpactScreen extends ConsumerWidget {
  const GreenImpactScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: TransitAppBar(title: Text(l10n.carbonImpactTitle)),
      body: SafeArea(
        top: false,
        child: ContentWidth(
          child: AsyncView(
            value: ref.watch(carbonImpactProvider),
            onRetry: () => ref.invalidate(carbonImpactProvider),
            builder: (entries) {
              final total = entries.fold<double>(
                0,
                (sum, entry) => sum + entry.netSavingsKgCo2e,
              );
              return ListView(
                padding: const EdgeInsets.all(AppSpacing.lg),
                children: [
                  BorderedCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: AppSpacing.sm,
                      children: [
                        Text(
                          l10n.carbonImpactTitle,
                          style: context.text.titleLarge,
                        ),
                        Text(
                          l10n.carbonEstimateDisclaimer,
                          style: context.text.bodySmall,
                        ),
                        Text(
                          l10n.carbonTotal(total.toStringAsFixed(2)),
                          style: context.text.headlineSmall,
                        ),
                        if (total > 0)
                          Text(
                            l10n.carbonTreeEquivalent(
                              (total / EmissionFactors.urbanTreeKgCo2PerYear)
                                  .toStringAsFixed(2),
                            ),
                          ),
                        if (entries.isEmpty) Text(l10n.carbonImpactEmpty),
                        TextButton(
                          onPressed: () => showDialog<void>(
                            context: context,
                            builder: (dialogContext) => AlertDialog(
                              title: Text(l10n.carbonHowCalculated),
                              content: SingleChildScrollView(
                                child: Text(
                                  '${l10n.carbonFormula}\n\n${l10n.carbonFactorsSource}',
                                ),
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(dialogContext),
                                  child: Text(l10n.cancel),
                                ),
                              ],
                            ),
                          ),
                          child: Text(l10n.carbonHowCalculated),
                        ),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
