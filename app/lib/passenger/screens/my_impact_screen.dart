import 'package:flutter/material.dart';

import '../../core/theme/app_spacing.dart';
import '../../core/widgets/bordered_card.dart';
import '../../core/widgets/content_width.dart';
import '../../core/widgets/transit_app_bar.dart';
import '../../theme/app_theme.dart';

class MyImpactScreen extends StatelessWidget {
  const MyImpactScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: const TransitAppBar(title: Text('أثري الأخضر')),
    body: SafeArea(
      top: false,
      child: ContentWidth(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              BorderedCard(
                child: Row(
                  children: [
                    const Icon(Icons.eco, color: AppColors.primary, size: 40),
                    const SizedBox(width: AppSpacing.md),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'CO2 saved',
                          style: TextStyle(
                            color:
                                Theme.of(context).brightness == Brightness.dark
                                ? AppColors.bodyOnScaffoldDark
                                : AppColors.textOnCard,
                            fontSize: 14,
                          ),
                        ),
                        Text(
                          '12.5 kg',
                          style: TextStyle(
                            color:
                                Theme.of(context).brightness == Brightness.dark
                                ? AppColors.textOnCardDark
                                : AppColors.textOnCard,
                            fontSize: 24,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const Row(
                children: [
                  Expanded(
                    child: _ImpactStatCard(title: 'رحلاتك', value: '24 رحلة'),
                  ),
                  SizedBox(width: AppSpacing.xs),
                  Expanded(
                    child: _ImpactStatCard(title: 'وفرت', value: '320 جنيه'),
                  ),
                  SizedBox(width: AppSpacing.xs),
                  Expanded(
                    child: _ImpactStatCard(title: 'مشيت', value: '18 كم'),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                'آخر رحلاتك الموفرة',
                style: TextStyle(
                  color: Theme.of(context).brightness == Brightness.dark
                      ? AppColors.textOnScaffoldDark
                      : AppColors.tealColor,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              for (final trip in const [
                (date: '27 نوفمبر 2026', co2: '0.8 kg CO2'),
                (date: '25 نوفمبر 2026', co2: '0.6 kg CO2'),
                (date: '22 نوفمبر 2026', co2: '0.5 kg CO2'),
              ])
                BorderedCard(
                  margin: const EdgeInsets.only(bottom: AppSpacing.sm),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.directions_transit,
                        color: AppColors.primary,
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(child: Text(trip.date)),
                      Text(trip.co2),
                    ],
                  ),
                ),
              const SizedBox(height: AppSpacing.sm),
              FilledButton.icon(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('تم نسخ تأثيرك الأخضر')),
                  );
                },
                icon: const Icon(Icons.share_outlined),
                label: const Text('شارك تأثيرك'),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class _ImpactStatCard extends StatelessWidget {
  const _ImpactStatCard({required this.title, required this.value});

  final String title;
  final String value;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final titleColor = isDark ? AppColors.textOnCardDark : AppColors.textOnCard;
    return BorderedCard(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 12),
      margin: EdgeInsets.zero,
      child: Column(
        children: [
          Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyle(color: titleColor, fontSize: 14),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            value,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: titleColor,
              fontSize: 14,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
