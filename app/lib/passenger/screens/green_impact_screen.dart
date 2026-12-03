import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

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
      appBar: TransitAppBar(title: Text(l10n.communityImpactTitle)),
      body: SafeArea(
        top: false,
        child: ContentWidth(
          child: AsyncView(
            value: ref.watch(communityCarbonImpactProvider),
            onRetry: () => ref.invalidate(communityCarbonImpactProvider),
            builder: (summary) {
              if (!summary.hasData) {
                return ListView(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  children: [BorderedCard(child: Text(l10n.carbonImpactEmpty))],
                );
              }
              return ListView(
                padding: const EdgeInsets.all(AppSpacing.lg),
                children: [
                  BorderedCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: AppSpacing.sm,
                      children: [
                        Text(
                          l10n.myImpactCo2Saved,
                          style: context.text.titleMedium,
                        ),
                        Text(
                          l10n.myImpactCo2Amount(
                            context.localizeDigits(
                              summary.co2SavedKg!.toStringAsFixed(1),
                            ),
                          ),
                          style: context.text.headlineSmall,
                        ),
                        Text(
                          l10n.carbonJourneyCount(
                            context.localizeDigits(
                              summary.journeyCount.toString(),
                            ),
                          ),
                        ),
                        Text(
                          l10n.carbonDistanceTotal(
                            context.localizeDigits(
                              summary.distanceKm!.toStringAsFixed(1),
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
        ),
      ),
    );
  }
}
