import 'package:flutter/material.dart';

import '../../core/config/app_config.dart';
import '../../core/theme/app_button.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/utils/context_extensions.dart';
import '../../core/widgets/bordered_card.dart';
import '../../theme/app_theme.dart';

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
    return BorderedCard(
      padding: EdgeInsets.zero,
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(width: 4, color: AppColors.primary),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      l10n.mapLimitedCoverage,
                      style: AppTextStyles.cardTitle(
                        color: context.colors.onSurface,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      l10n.nearestStationOutOfRange(
                        (distanceMeters / 1000).toStringAsFixed(1),
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.cardBody(
                        color: context.colors.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    AppButton.secondary(
                      onPressed: onChooseManually,
                      icon: Icons.search,
                      child: Text(l10n.chooseStationManually),
                    ),
                    const SizedBox(height: 12),
                    AppButton.primary(
                      onPressed: onHelpAddStation,
                      icon: Icons.add_location_alt_outlined,
                      child: Text(l10n.helpAddYourStation),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
