import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_spacing.dart';
import '../../core/utils/context_extensions.dart';
import '../../core/widgets/bordered_card.dart';

class RideFeedback extends StatelessWidget {
  const RideFeedback({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BorderedCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.sm,
        children: [
          Text(l10n.feedbackTitle, style: context.text.titleLarge),
          Text(l10n.feedbackIntro, style: context.text.bodyMedium),
          OutlinedButton.icon(
            onPressed: () => context.push('/settings/feedback'),
            icon: const Icon(Icons.rate_review_outlined),
            label: Text(l10n.feedbackOpenForm),
          ),
        ],
      ),
    );
  }
}
