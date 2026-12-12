import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/utils/context_extensions.dart';
import '../admin_form_validation.dart';
import '../admin_strings.dart';
import '../admin_transit_catalog.dart';
import '../firestore_admin_provider.dart';
import '../firestore_admin_service.dart';
import '../widgets/admin_form_page.dart';

class AddStationScreen extends ConsumerStatefulWidget {
  const AddStationScreen({super.key, this.station});

  final AdminTransitStation? station;

  @override
  ConsumerState<AddStationScreen> createState() => _AddStationScreenState();
}

class _AddStationScreenState extends ConsumerState<AddStationScreen> {
  late final TextEditingController _nameArController;
  late final TextEditingController _nameEnController;
  late final TextEditingController _latController;
  late final TextEditingController _lngController;
  late String _mode;
  late String _city;
  late String _source;
  bool _saving = false;
  List<String> _errors = const [];

  @override
  void initState() {
    super.initState();
    final station = widget.station;
    _nameArController = TextEditingController(text: station?.nameAr ?? '');
    _nameEnController = TextEditingController(text: station?.nameEn ?? '');
    _latController = TextEditingController(
      text: station?.lat?.toString() ?? '',
    );
    _lngController = TextEditingController(
      text: station?.lng?.toString() ?? '',
    );
    final mode = station?.mode.toLowerCase();
    _mode = adminTransportModes.contains(mode)
        ? mode!
        : mode == 'bus'
        ? 'metro'
        : 'train';
    _city = station?.city ?? 'Cairo';
    _source = station?.source != null && adminSources.contains(station?.source)
        ? station!.source!
        : 'OpenStreetMap';
  }

  @override
  void dispose() {
    _nameArController.dispose();
    _nameEnController.dispose();
    _latController.dispose();
    _lngController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final errors = validateAdminStation(
      nameAr: _nameArController.text,
      nameEn: _nameEnController.text,
      mode: _mode,
      city: _city,
      lat: _latController.text,
      lng: _lngController.text,
      source: _source,
    );
    setState(() => _errors = errors);
    if (errors.isNotEmpty || _saving) return;

    final latitude = double.tryParse(_latController.text.trim());
    final longitude = double.tryParse(_lngController.text.trim());
    final station = AdminStationRecord(
      id: widget.station?.id ?? '',
      name: _nameArController.text.trim(),
      englishName: _nameEnController.text.trim(),
      lineId: _mode,
      lineIds: [_mode],
      lat: latitude,
      lng: longitude,
      order: 0,
      isActive: true,
      city: _city,
      transportType: _mode,
      transportTypes: [_mode],
      coordPending: latitude == null,
      source: _source,
      status: latitude == null ? 'TODO_MANUAL' : 'verified',
      verified: latitude != null,
    );

    setState(() => _saving = true);
    try {
      await ref
          .read(firestoreAdminServiceProvider)
          .saveStation(station, existingId: widget.station?.id);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.green.shade700,
          content: Text(context.l10n.adminStationSaved(station.name)),
        ),
      );
      if (context.canPop()) {
        context.pop();
      } else {
        context.go('/stations');
      }
    } on Exception catch (_) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Theme.of(context).colorScheme.error,
          content: Text(context.l10n.adminStationSaveError),
        ),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final catalog = ref.watch(adminTransitCatalogProvider);
    final l10n = context.l10n;
    return AdminFormPage(
      title: l10n.adminAddStationTitle,
      children: [
        if (_errors.isNotEmpty)
          _ErrorList(
            errors: _errors
                .map((error) => localizeAdminFormError(l10n, error))
                .toList(growable: false),
          ),
        TextFormField(
          controller: _nameArController,
          decoration: InputDecoration(labelText: l10n.adminStationArabicName),
          textInputAction: TextInputAction.next,
        ),
        const SizedBox(height: 12),
        TextFormField(
          controller: _nameEnController,
          decoration: InputDecoration(labelText: l10n.adminStationEnglishName),
          textInputAction: TextInputAction.next,
        ),
        const SizedBox(height: 12),
        DropdownButtonFormField<String>(
          initialValue: _mode,
          isExpanded: true,
          decoration: InputDecoration(labelText: l10n.adminTransportMode),
          items: [
            for (final mode in adminTransportModes)
              DropdownMenuItem(
                value: mode,
                child: Text(_modeLabel(context, mode)),
              ),
          ],
          onChanged: (value) => setState(() => _mode = value ?? _mode),
        ),
        const SizedBox(height: 12),
        DropdownButtonFormField<String>(
          initialValue: _city,
          isExpanded: true,
          decoration: InputDecoration(labelText: l10n.adminCity),
          items: [
            for (final city in adminCities)
              DropdownMenuItem(
                value: city,
                child: Text(AdminStrings.of(context).cityName(city)),
              ),
          ],
          onChanged: (value) => setState(() => _city = value ?? _city),
        ),
        const SizedBox(height: 12),
        TextFormField(
          controller: _latController,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(labelText: l10n.adminLatitudeOptional),
        ),
        const SizedBox(height: 12),
        TextFormField(
          controller: _lngController,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(labelText: l10n.adminLongitudeOptional),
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
          onChanged: (value) => setState(() => _source = value ?? _source),
        ),
        const SizedBox(height: 20),
        FilledButton(
          onPressed: _saving ? null : _save,
          child: Text(_saving ? l10n.adminSaving : l10n.adminAddStationTitle),
        ),
        if (widget.station == null)
          catalog.when(
            data: (data) => Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Text(
                l10n.adminStationCount(data.stations.length),
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
            loading: () => const SizedBox.shrink(),
            error: (error, _) => Text(
              l10n.adminCouldNotLoadStations,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ),
      ],
    );
  }
}

class _ErrorList extends StatelessWidget {
  const _ErrorList({required this.errors});

  final List<String> errors;

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 12),
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: Theme.of(context).colorScheme.errorContainer,
      borderRadius: BorderRadius.circular(10),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [for (final error in errors) Text(error)],
    ),
  );
}

String _modeLabel(BuildContext context, String mode) => switch (mode) {
  'train' => context.l10n.modeTrain,
  'metro' => context.l10n.modeMetro,
  'monorail' => context.l10n.modeMonorail,
  'lrt' => context.l10n.modeElectricTrain,
  'brt' => context.l10n.modeBrt,
  _ => '',
};
