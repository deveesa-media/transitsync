import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/utils/context_extensions.dart';
import '../../core/providers/transit_data_provider.dart';
import '../admin_form_validation.dart';
import '../admin_strings.dart';
import '../admin_transit_catalog.dart';
import '../auth_provider.dart';
import '../widgets/admin_form_page.dart';

class AddFareScreen extends ConsumerStatefulWidget {
  const AddFareScreen({super.key});

  @override
  ConsumerState<AddFareScreen> createState() => _AddFareScreenState();
}

class _AddFareScreenState extends ConsumerState<AddFareScreen> {
  final _priceController = TextEditingController();
  final _dateController = TextEditingController(text: '2026-07-01');
  String? _fromId;
  String? _toId;
  String _source = adminSources.first;
  String? _error;
  bool _saving = false;

  @override
  void dispose() {
    _priceController.dispose();
    _dateController.dispose();
    super.dispose();
  }

  Future<void> _save(AdminTransitCatalog catalog) async {
    final validation = validateAdminFare(
      fromId: _fromId ?? '',
      toId: _toId ?? '',
      priceText: _priceController.text,
    );
    final fareDate = DateTime.tryParse(_dateController.text.trim());
    if (validation != null || fareDate == null) {
      setState(() => _error = validation ?? context.l10n.adminFareDateInvalid);
      return;
    }

    final from = catalog.stations.firstWhere(
      (station) => station.id == _fromId,
    );
    final to = catalog.stations.firstWhere((station) => station.id == _toId);
    setState(() {
      _error = null;
      _saving = true;
    });
    try {
      await ref
          .read(firestoreTransitServiceProvider)
          .saveFare(
            id: null,
            fromGovernorateId: from.id,
            toGovernorateId: to.id,
            fromNameAr: from.nameAr.isEmpty ? from.nameEn : from.nameAr,
            toNameAr: to.nameAr.isEmpty ? to.nameEn : to.nameAr,
            mode: 'train',
            grade: 'standard',
            price: double.parse(_priceController.text.trim()),
            fareDate: fareDate,
            sourceUrl: _source,
            changedBy: ref.read(adminAuthProvider.notifier).currentAdminLabel,
          );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.green.shade700,
          content: Text(context.l10n.adminFareSaved),
        ),
      );
      context.go('/prices');
    } on Exception catch (error) {
      if (!mounted) return;
      debugPrint('Saving admin fare failed: $error');
      setState(() => _error = context.l10n.adminFareSaveError);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final catalog = ref.watch(adminTransitCatalogProvider);
    final l10n = context.l10n;
    return AdminFormPage(
      title: l10n.adminAddTrainFareTitle,
      children: [
        catalog.when(
          loading: () => Text(l10n.adminLoadingStations),
          error: (error, _) => Text(
            l10n.adminCouldNotLoadStations,
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
          data: (data) {
            final trainStations = data.stations
                .where((station) => station.mode == 'train')
                .toList(growable: false);
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                DropdownButtonFormField<String>(
                  initialValue: _fromId,
                  isExpanded: true,
                  decoration: InputDecoration(labelText: l10n.fromStation),
                  items: [
                    for (final station in trainStations)
                      DropdownMenuItem(
                        value: station.id,
                        child: Text(_stationLabel(context, station)),
                      ),
                  ],
                  onChanged: (value) => setState(() => _fromId = value),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: _toId,
                  isExpanded: true,
                  decoration: InputDecoration(labelText: l10n.toStation),
                  items: [
                    for (final station in trainStations)
                      DropdownMenuItem(
                        value: station.id,
                        child: Text(_stationLabel(context, station)),
                      ),
                  ],
                  onChanged: (value) => setState(() => _toId = value),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _priceController,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: InputDecoration(
                    labelText: l10n.adminFarePriceLabel,
                  ),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: _source,
                  isExpanded: true,
                  decoration: InputDecoration(labelText: l10n.adminSource),
                  items: [
                    for (final source in adminSources)
                      DropdownMenuItem(value: source, child: Text(source)),
                  ],
                  onChanged: (value) =>
                      setState(() => _source = value ?? _source),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _dateController,
                  decoration: InputDecoration(
                    labelText: l10n.adminFareDateLabel,
                    hintText: l10n.adminDateFormatHint,
                  ),
                ),
                if (_error != null) ...[
                  const SizedBox(height: 12),
                  Text(
                    localizeAdminFormError(l10n, _error!),
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ],
                const SizedBox(height: 20),
                FilledButton(
                  onPressed: _saving ? null : () => _save(data),
                  child: Text(_saving ? l10n.adminSaving : l10n.adminSaveFare),
                ),
              ],
            );
          },
        ),
      ],
    );
  }
}

String _stationLabel(BuildContext context, AdminTransitStation station) {
  final name = station.nameAr.isNotEmpty ? station.nameAr : station.nameEn;
  return '$name - ${AdminStrings.of(context).cityName(station.city)}';
}
