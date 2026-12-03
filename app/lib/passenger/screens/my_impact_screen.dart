import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/providers/carbon_impact_provider.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/utils/context_extensions.dart';
import '../../core/widgets/async_view.dart';
import '../../core/widgets/bordered_card.dart';
import '../../core/widgets/content_width.dart';
import '../../core/widgets/transit_app_bar.dart';
import '../../theme/app_theme.dart';

class MyImpactScreen extends ConsumerWidget {
  const MyImpactScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: TransitAppBar(title: Text(l10n.myImpactTitle)),
      body: SafeArea(
        top: false,
        child: ContentWidth(
          child: AsyncView(
            value: ref.watch(personalCarbonImpactProvider),
            onRetry: () => ref.invalidate(personalCarbonImpactProvider),
            builder: (summary) {
              if (!summary.hasData) {
                return ListView(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  children: [
                    BorderedCard(
                      child: Text(
                        l10n.carbonImpactEmpty,
                        style: context.text.bodyMedium,
                      ),
                    ),
                  ],
                );
              }
              final money = context.localizeDigits(
                summary.moneySavedEgp.abs().toStringAsFixed(2),
              );
              final count = context.localizeDigits(
                summary.journeyCount.toString(),
              );
              final distance = context.localizeDigits(
                summary.distanceKm.toStringAsFixed(1),
              );
              final duration = context.localizeDigits(
                summary.durationMinutes.toString(),
              );
              final co2 = summary.co2SavedKg == null
                  ? null
                  : context.localizeDigits(
                      summary.co2SavedKg!.toStringAsFixed(2),
                    );
              return ListView(
                padding: const EdgeInsets.all(AppSpacing.lg),
                children: [
                  BorderedCard(
                    child: Row(
                      children: [
                        const Icon(
                          Icons.eco,
                          color: AppColors.primary,
                          size: 40,
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            spacing: AppSpacing.xs,
                            children: [
                              Text(
                                l10n.carbonTitle,
                                style: context.text.bodyMedium,
                              ),
                              Text(
                                summary.moneySavedEgp >= 0
                                    ? l10n.carbonMoneySaved(money)
                                    : l10n.carbonMoneyExtra(money),
                                style: context.text.headlineSmall?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              if (co2 != null)
                                Text(l10n.carbonCo2Saved(co2))
                              else
                                Text(l10n.carbonCo2Unavailable),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  BorderedCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: AppSpacing.sm,
                      children: [
                        Text(l10n.carbonJourneyCount(count)),
                        Text(l10n.carbonDistanceTotal(distance)),
                        Text(l10n.carbonTripDuration(duration)),
                      ],
                    ),
                  ),
                  if (co2 != null)
                    FilledButton.icon(
                      onPressed: () => SharePlus.instance.share(
                        ShareParams(text: l10n.carbonShareText(co2)),
                      ),
                      icon: const Icon(Icons.share_outlined),
                      label: Text(l10n.carbonShareAction),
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
