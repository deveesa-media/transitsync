import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/models/trip.dart';
import '../../core/providers/carbon_impact_provider.dart';
import '../../core/services/carbon_impact_service.dart';
import '../../core/services/carbon_service.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/utils/context_extensions.dart';
import '../../core/widgets/bordered_card.dart';

class CarbonImpactCard extends ConsumerWidget {
  const CarbonImpactCard({super.key, required this.trip});

  final Trip trip;

  Future<void> _record(BuildContext context, WidgetRef ref) async {
    final actual = await showDialog<_CompletedJourneyValues>(
      context: context,
      builder: (_) => const _CompletedJourneyDialog(),
    );
    if (actual == null || !context.mounted) return;

    final co2SavedKg = const CarbonService().co2SavedKg(
      trip: trip,
      actualDistanceKm: actual.distanceKm,
    );
    final modes = trip.modes;
    final bool recorded;
    try {
      recorded = await ref
          .read(carbonImpactServiceProvider)
          .recordCompletedJourney(
            tripId: trip.id,
            distanceKm: actual.distanceKm,
            durationMinutes: actual.durationMinutes,
            ticketFareEgp: actual.ticketFareEgp,
            alternativeFareEgp: actual.alternativeFareEgp,
            mode: modes.isEmpty
                ? 'unknown'
                : modes.map((mode) => mode.name).join(','),
            co2SavedKg: co2SavedKg,
          );
    } on FormatException {
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(context.l10n.carbonLedgerError)));
      }
      return;
    } on StateError {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.carbonRecordFailure)),
        );
      }
      return;
    }

    ref.invalidate(carbonImpactProvider);
    ref.invalidate(personalCarbonImpactProvider);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          recorded
              ? context.l10n.carbonRecordSuccess
              : context.l10n.carbonAlreadyRecorded,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final entries = ref.watch(carbonImpactProvider);
    return BorderedCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.sm,
        children: [
          Text(l10n.carbonTitle, style: context.text.titleLarge),
          Text(l10n.carbonActualValuesHint, style: context.text.bodySmall),
          entries.when(
            data: (items) {
              CarbonImpactEntry? entry;
              for (final item in items) {
                if (item.tripId == trip.id) {
                  entry = item;
                  break;
                }
              }
              if (entry == null) {
                return OutlinedButton.icon(
                  key: const ValueKey<String>('carbon_complete_trip'),
                  onPressed: () => _record(context, ref),
                  icon: const Icon(Icons.eco_outlined),
                  label: Text(l10n.carbonRecordTrip),
                );
              }
              return _RecordedImpact(entry: entry);
            },
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (error, stackTrace) => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(l10n.carbonLedgerError, style: context.text.bodyMedium),
                TextButton(
                  onPressed: () => ref.invalidate(carbonImpactProvider),
                  child: Text(l10n.retry),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RecordedImpact extends StatelessWidget {
  const _RecordedImpact({required this.entry});

  final CarbonImpactEntry entry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final amount = context.localizeDigits(
      entry.moneySavedEgp.abs().toStringAsFixed(2),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.sm,
      children: [
        Text(
          entry.moneySavedEgp >= 0
              ? l10n.carbonMoneySaved(amount)
              : l10n.carbonMoneyExtra(amount),
          style: context.text.headlineSmall,
        ),
        if (entry.co2SavedKg case final co2SavedKg?)
          Text(
            l10n.carbonCo2Saved(
              context.localizeDigits(co2SavedKg.toStringAsFixed(2)),
            ),
            style: context.text.titleMedium,
          )
        else
          Text(l10n.carbonCo2Unavailable, style: context.text.bodyMedium),
        Text(
          l10n.carbonDistanceTotal(
            context.localizeDigits(entry.distanceKm.toStringAsFixed(1)),
          ),
        ),
        Text(
          l10n.carbonTripDuration(
            context.localizeDigits(entry.durationMinutes.toString()),
          ),
        ),
        Text(
          l10n.carbonTicketPaid(
            context.localizeDigits(entry.ticketFareEgp.toStringAsFixed(2)),
          ),
        ),
        Text(
          l10n.carbonAlternativeFare(
            context.localizeDigits(entry.alternativeFareEgp.toStringAsFixed(2)),
          ),
        ),
        if (entry.co2SavedKg != null)
          Text(l10n.carbonFactorsSource, style: context.text.bodySmall),
      ],
    );
  }
}

class _CompletedJourneyValues {
  const _CompletedJourneyValues({
    required this.distanceKm,
    required this.durationMinutes,
    required this.ticketFareEgp,
    required this.alternativeFareEgp,
  });

  final double distanceKm;
  final int durationMinutes;
  final double ticketFareEgp;
  final double alternativeFareEgp;
}

class _CompletedJourneyDialog extends StatefulWidget {
  const _CompletedJourneyDialog();

  @override
  State<_CompletedJourneyDialog> createState() =>
      _CompletedJourneyDialogState();
}

class _CompletedJourneyDialogState extends State<_CompletedJourneyDialog> {
  final _formKey = GlobalKey<FormState>();
  final _distanceController = TextEditingController();
  final _durationController = TextEditingController();
  final _ticketFareController = TextEditingController();
  final _alternativeFareController = TextEditingController();

  @override
  void dispose() {
    _distanceController.dispose();
    _durationController.dispose();
    _ticketFareController.dispose();
    _alternativeFareController.dispose();
    super.dispose();
  }

  double? _parseNumber(String value) {
    var normalized = value
        .trim()
        .replaceAll('٠', '0')
        .replaceAll('١', '1')
        .replaceAll('٢', '2')
        .replaceAll('٣', '3')
        .replaceAll('٤', '4')
        .replaceAll('٥', '5')
        .replaceAll('٦', '6')
        .replaceAll('٧', '7')
        .replaceAll('٨', '8')
        .replaceAll('٩', '9')
        .replaceAll('۰', '0')
        .replaceAll('۱', '1')
        .replaceAll('۲', '2')
        .replaceAll('۳', '3')
        .replaceAll('۴', '4')
        .replaceAll('۵', '5')
        .replaceAll('۶', '6')
        .replaceAll('۷', '7')
        .replaceAll('۸', '8')
        .replaceAll('۹', '9')
        .replaceAll('٬', '')
        .replaceAll('٫', '.');
    final comma = normalized.lastIndexOf(',');
    final period = normalized.lastIndexOf('.');
    if (comma >= 0 && period >= 0) {
      normalized = comma > period
          ? normalized.replaceAll('.', '').replaceFirst(',', '.')
          : normalized.replaceAll(',', '');
    } else if (comma >= 0) {
      normalized = const {'de', 'es', 'fr', 'it'}.contains(context.langCode)
          ? normalized.replaceFirst(',', '.')
          : normalized.replaceAll(',', '');
    }
    return double.tryParse(normalized);
  }

  String? _validatePositiveNumber(String? value) {
    final number = value == null ? null : _parseNumber(value);
    if (number == null || !number.isFinite || number <= 0) {
      return context.l10n.carbonPositiveValueRequired;
    }
    return null;
  }

  String? _validateFare(String? value) {
    final number = value == null ? null : _parseNumber(value);
    if (number == null || !number.isFinite || number < 0) {
      return context.l10n.carbonFareValueRequired;
    }
    return null;
  }

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final distanceKm = _parseNumber(_distanceController.text)!;
    final durationMinutes = _parseNumber(_durationController.text)!.toInt();
    final ticketFareEgp = _parseNumber(_ticketFareController.text)!;
    final alternativeFareEgp = _parseNumber(_alternativeFareController.text)!;
    Navigator.of(context).pop(
      _CompletedJourneyValues(
        distanceKm: distanceKm,
        durationMinutes: durationMinutes,
        ticketFareEgp: ticketFareEgp,
        alternativeFareEgp: alternativeFareEgp,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AlertDialog(
      title: Text(l10n.carbonRecordTitle),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: AppSpacing.sm,
            children: [
              Text(l10n.carbonActualValuesHint),
              TextFormField(
                key: const ValueKey<String>('carbon_actual_distance'),
                controller: _distanceController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: InputDecoration(
                  labelText: l10n.carbonActualDistance,
                ),
                validator: _validatePositiveNumber,
              ),
              TextFormField(
                key: const ValueKey<String>('carbon_actual_duration'),
                controller: _durationController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: l10n.carbonActualDuration,
                ),
                validator: (value) {
                  final error = _validatePositiveNumber(value);
                  if (error != null) return error;
                  final parsed = _parseNumber(value!);
                  return parsed != parsed!.roundToDouble()
                      ? l10n.carbonDurationValueRequired
                      : null;
                },
              ),
              TextFormField(
                key: const ValueKey<String>('carbon_ticket_fare'),
                controller: _ticketFareController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: InputDecoration(labelText: l10n.carbonTicketFare),
                validator: _validateFare,
              ),
              TextFormField(
                key: const ValueKey<String>('carbon_alternative_fare'),
                controller: _alternativeFareController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: InputDecoration(
                  labelText: l10n.carbonAlternativeFareInput,
                ),
                validator: _validateFare,
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          key: const ValueKey<String>('carbon_save_completed_trip'),
          onPressed: _save,
          child: Text(l10n.carbonSaveCompletedTrip),
        ),
      ],
    );
  }
}
