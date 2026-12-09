import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/providers/carbon_impact_provider.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/utils/context_extensions.dart';
import '../../core/widgets/async_view.dart';
import '../../core/widgets/bordered_card.dart';
import '../../core/widgets/content_width.dart';
import '../../core/widgets/transit_app_bar.dart';
import '../../theme/app_theme.dart';

// Projection target only; this is not derived from real user activity:
// 10,000 users * 5% * 10 km * (0.12 - 0.04) kg/km * 365 / 1,000
// = 146 tons CO2/year. The stated inputs do not yield 292 tons; that figure
// would require 20 km per shifted user per day (for example, a 10 km return leg).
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
              final isDark = Theme.of(context).brightness == Brightness.dark;
              final primaryTextColor = isDark
                  ? AppColors.textOnCardDark
                  : AppColors.textOnCard;
              final secondaryTextColor = isDark
                  ? AppColors.mutedOnCardDark
                  : AppColors.mutedOnCard;
              if (!summary.hasData) {
                return ListView(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  children: [
                    BorderedCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const Icon(
                            Icons.eco_outlined,
                            color: AppColors.primary,
                            size: 56,
                          ),
                          const SizedBox(height: AppSpacing.md),
                          Text(
                            l10n.carbonImpactEmpty,
                            style: context.text.titleLarge?.copyWith(
                              color: primaryTextColor,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          Text(
                            l10n.carbonImpactEmptyExplainer,
                            style: context.text.bodyMedium?.copyWith(
                              color: secondaryTextColor,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: AppSpacing.md),
                          Text(
                            l10n.carbonJourneyCount('0'),
                            style: context.text.bodyMedium?.copyWith(
                              color: secondaryTextColor,
                            ),
                          ),
                          Text(
                            l10n.carbonDistanceTotal('0'),
                            style: context.text.bodyMedium?.copyWith(
                              color: secondaryTextColor,
                            ),
                          ),
                          Text(
                            l10n.carbonMoneySaved('0'),
                            style: context.text.bodyMedium?.copyWith(
                              color: secondaryTextColor,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.md),
                          FilledButton.icon(
                            onPressed: () => context.go('/search'),
                            icon: const Icon(Icons.route_outlined),
                            label: Text(l10n.navigationPlanTrip),
                          ),
                        ],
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
                                style: context.text.bodyMedium?.copyWith(
                                  color: secondaryTextColor,
                                ),
                              ),
                              Text(
                                summary.moneySavedEgp >= 0
                                    ? l10n.carbonMoneySaved(money)
                                    : l10n.carbonMoneyExtra(money),
                                style: context.text.headlineSmall?.copyWith(
                                  fontWeight: FontWeight.w700,
                                  color: primaryTextColor,
                                ),
                              ),
                              if (co2 != null)
                                Text(
                                  l10n.carbonCo2Saved(co2),
                                  style: context.text.bodyMedium?.copyWith(
                                    color: secondaryTextColor,
                                  ),
                                )
                              else
                                Text(
                                  l10n.carbonCo2Unavailable,
                                  style: context.text.bodyMedium?.copyWith(
                                    color: secondaryTextColor,
                                  ),
                                ),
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
                        Text(
                          l10n.carbonJourneyCount(count),
                          style: context.text.bodyMedium?.copyWith(
                            color: secondaryTextColor,
                          ),
                        ),
                        Text(
                          l10n.carbonDistanceTotal(distance),
                          style: context.text.bodyMedium?.copyWith(
                            color: secondaryTextColor,
                          ),
                        ),
                        Text(
                          l10n.carbonTripDuration(duration),
                          style: context.text.bodyMedium?.copyWith(
                            color: secondaryTextColor,
                          ),
                        ),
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
