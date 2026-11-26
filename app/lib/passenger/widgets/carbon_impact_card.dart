import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/models/trip.dart';
import '../../core/providers/carbon_impact_provider.dart';
import '../../core/providers/transit_providers.dart';
import '../../core/services/carbon_service.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/utils/context_extensions.dart';
import '../../core/widgets/bordered_card.dart';

class CarbonImpactCard extends ConsumerWidget {
  const CarbonImpactCard({super.key, required this.trip});

  final Trip trip;

  Future<void> _record(
    BuildContext context,
    WidgetRef ref,
    CarbonEstimate estimate,
  ) async {
    final l10n = context.l10n;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.carbonRecordTitle),
        content: Text(l10n.carbonRecordConfirmation),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(l10n.carbonRecordTrip),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;

    final bool recorded;
    try {
      recorded = await ref
          .read(carbonImpactServiceProvider)
          .recordOnce(
            tripId: trip.id,
            netSavingsKgCo2e: estimate.netSavingsKgCo2e,
          );
    } on StateError {
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(l10n.carbonRecordFailure)));
      }
      return;
    } on Exception {
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(l10n.carbonLedgerError)));
      }
      return;
    }
    ref.invalidate(carbonImpactProvider);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          recorded ? l10n.carbonRecordSuccess : l10n.carbonAlreadyRecorded,
        ),
      ),
    );
  }

  Future<void> _showCalculation(BuildContext context) => showDialog<void>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(context.l10n.carbonHowCalculated),
      content: SingleChildScrollView(
        child: Text(
          '${context.l10n.carbonFormula}\n\n${context.l10n.carbonFactorsSource}',
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext),
          child: Text(context.l10n.cancel),
        ),
      ],
    ),
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final stations = ref.watch(stationsProvider);
    final estimate = switch (stations) {
      AsyncData(:final value) => const CarbonService().estimate(
        trip,
        stations: value,
      ),
      _ => null,
    };
    final ledger = ref.watch(carbonImpactProvider);
    final entries = switch (ledger) {
      AsyncData(:final value) => value,
      _ => null,
    };
    final recorded = entries?.any((entry) => entry.tripId == trip.id) ?? false;

    return BorderedCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.sm,
        children: [
          Text(l10n.carbonTitle, style: context.text.titleLarge),
          Text(
            l10n.carbonStraightLineEstimate,
            style: context.text.bodySmall?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          Text(l10n.carbonEstimateDisclaimer, style: context.text.bodySmall),
          if (estimate == null)
            Text(l10n.carbonUnavailable, style: context.text.bodyMedium)
          else ...[
            Text(
              estimate.netSavingsKgCo2e >= 0
                  ? l10n.carbonSavings(
                      estimate.netSavingsKgCo2e.toStringAsFixed(2),
                    )
                  : l10n.carbonAdded(
                      estimate.netSavingsKgCo2e.abs().toStringAsFixed(2),
                    ),
              style: context.text.headlineSmall,
            ),
            if (estimate.netSavingsKgCo2e > 0)
              Text(
                l10n.carbonTreeEquivalent(
                  estimate.treeYearsEquivalent.toStringAsFixed(2),
                ),
                style: context.text.bodyMedium,
              ),
            if (ledger.hasError)
              Text(l10n.carbonLedgerError, style: context.text.bodyMedium),
            if (ledger.isLoading)
              const Center(child: CircularProgressIndicator()),
            if (ledger.hasError)
              TextButton(
                onPressed: () => ref.invalidate(carbonImpactProvider),
                child: Text(l10n.retry),
              ),
            OutlinedButton.icon(
              onPressed: recorded || entries == null
                  ? null
                  : () => _record(context, ref, estimate),
              icon: const Icon(Icons.eco_outlined),
              label: Text(
                recorded ? l10n.carbonAlreadyRecorded : l10n.carbonRecordTrip,
              ),
            ),
          ],
          TextButton(
            onPressed: () => _showCalculation(context),
            child: Text(l10n.carbonHowCalculated),
          ),
        ],
      ),
    );
  }
}
