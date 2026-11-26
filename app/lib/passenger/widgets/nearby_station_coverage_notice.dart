import 'package:flutter/material.dart';

import '../../core/config/app_config.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/utils/context_extensions.dart';

class NearbyStationCoverageNotice extends StatelessWidget {
  const NearbyStationCoverageNotice({
    super.key,
    required this.distanceMeters,
    required this.onChooseManually,
    required this.onHelpAddStation,
  });

  final double distanceMeters;
  final VoidCallback onChooseManually;
  final VoidCallback onHelpAddStation;

  @override
  Widget build(BuildContext context) {
    if (distanceMeters <= AppConfig.nearbyStationCoverageWarningMeters) {
      return const SizedBox.shrink();
    }

    final l10n = context.l10n;
    return Card(
      color: context.colors.errorContainer,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.nearestStationOutOfRange(
                (distanceMeters / 1000).toStringAsFixed(1),
              ),
              style: context.text.bodyMedium?.copyWith(
                color: context.colors.onErrorContainer,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            OutlinedButton.icon(
              onPressed: onChooseManually,
              icon: const Icon(Icons.search),
              label: Text(l10n.chooseStationManually),
            ),
            TextButton.icon(
              onPressed: onHelpAddStation,
              icon: const Icon(Icons.add_location_alt_outlined),
              label: Text(l10n.helpAddYourStation),
            ),
          ],
        ),
      ),
    );
  }
}
