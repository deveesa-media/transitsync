import 'package:flutter/material.dart';

import '../../core/models/enums.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/utils/context_extensions.dart';
import '../../core/widgets/bordered_card.dart';
import '../../core/widgets/crowd_badge.dart';

/// "How was the ride?" Three big answers. This is how real crowd data would
/// come from passengers.
class RideFeedback extends StatefulWidget {
  const RideFeedback({super.key});

  @override
  State<RideFeedback> createState() => _RideFeedbackState();
}

class _RideFeedbackState extends State<RideFeedback> {
  bool _sent = false;

  void _send(CrowdLevel level) {
    // TODO(api): POST the answer to the backend (rate-limited per user).
    setState(() => _sent = true);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BorderedCard(
      child: _sent
          ? Row(
              spacing: 12,
              children: [
                Icon(Icons.check_circle, color: context.transit.crowdLow, size: 32),
                Expanded(
                  child: Text(l10n.rateThanks, style: context.text.titleMedium),
                ),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpacing.sm,
              children: [
                Text(l10n.rateTitle, style: context.text.titleLarge),
                for (final level in CrowdLevel.values)
                  OutlinedButton.icon(
                    onPressed: () => _send(level),
                    icon: Icon(level.icon, color: level.color(context.transit)),
                    label: Text(level.label(l10n)),
                  ),
              ],
            ),
    );
  }
}
