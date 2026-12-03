import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_spacing.dart';
import '../../core/utils/context_extensions.dart';
import '../../core/widgets/bordered_card.dart';
import '../firestore_admin_provider.dart';
import '../firestore_admin_service.dart';
import '../widgets/admin_page.dart';

class StationsScreen extends ConsumerWidget {
  const StationsScreen({super.key});

  Future<void> _editStation(
    BuildContext context,
    WidgetRef ref, [
    AdminStationRecord? station,
  ]) async {
    final values = await showDialog<_StationFormValue>(
      context: context,
      builder: (_) => _StationEditorDialog(station: station),
    );
    if (values == null || !context.mounted) return;
    try {
      await ref
          .read(firestoreAdminServiceProvider)
          .saveStation(values.toRecord(station), existingId: station?.id);
    } catch (error) {
      if (context.mounted) _showError(context, error);
    }
  }

  Future<void> _deleteStation(
    BuildContext context,
    WidgetRef ref,
    AdminStationRecord station,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(context.l10n.adminDeleteStationTitle),
        content: Text(station.name),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(context.l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(context.l10n.trustedContactsDelete),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    try {
      await ref.read(firestoreAdminServiceProvider).deleteStation(station.id);
    } catch (error) {
      if (context.mounted) _showError(context, error);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stations = ref.watch(firestoreAdminStationsProvider);
    final linesById = {
      for (final line
          in ref.watch(firestoreAdminLinesProvider).asData?.value ??
              const <AdminLineRecord>[])
        line.id: line.name,
    };
    final l10n = context.l10n;
    return AdminPage(
      title: l10n.adminStationsLabel,
      children: [
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: FilledButton.icon(
            key: const ValueKey<String>('admin_add_station'),
            onPressed: () => _editStation(context, ref),
            icon: const Icon(Icons.add),
            label: Text(l10n.adminAddRealStation),
          ),
        ),
        stations.when(
          data: (items) => items.isEmpty
              ? Text(l10n.adminNoStations)
              : Column(
                  children: [
                    for (final station in items)
                      BorderedCard(
                        key: ValueKey<String>('admin_station_${station.id}'),
                        margin: const EdgeInsets.only(bottom: AppSpacing.sm),
                        padding: EdgeInsets.zero,
                        child: ListTile(
                          title: Text(station.name),
                          subtitle: Text(
                            '${linesById[station.lineId] ?? station.lineId} · ${station.lat?.toString() ?? '-'}, ${station.lng?.toString() ?? '-'} · ${station.order}',
                          ),
                          trailing: Wrap(
                            spacing: 0,
                            children: [
                              IconButton(
                                key: ValueKey<String>(
                                  'admin_station_edit_${station.id}',
                                ),
                                tooltip: l10n.adminEditStation,
                                onPressed: () =>
                                    _editStation(context, ref, station),
                                icon: const Icon(Icons.edit_outlined),
                              ),
                              IconButton(
                                key: ValueKey<String>(
                                  'admin_station_delete_${station.id}',
                                ),
                                tooltip: l10n.adminDeleteStationTitle,
                                onPressed: () =>
                                    _deleteStation(context, ref, station),
                                icon: const Icon(Icons.delete_outline),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, _) => Text(
            'Could not load stations: $error',
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
        ),
      ],
    );
  }
}

class _StationFormValue {
  const _StationFormValue({
    required this.name,
    required this.lineId,
    required this.lat,
    required this.lng,
    required this.order,
    required this.isActive,
  });

  final String name;
  final String lineId;
  final double? lat;
  final double? lng;
  final int order;
  final bool isActive;

  AdminStationRecord toRecord(AdminStationRecord? existing) {
    final lineIds = <String>{
      ...?existing?.lineIds,
      if (existing != null) existing.lineId,
      lineId,
    }.toList();
    return AdminStationRecord(
      id: existing?.id ?? '',
      name: name,
      lineId: lineId,
      lineIds: lineIds,
      lat: lat,
      lng: lng,
      order: order,
      isActive: isActive,
      governorate: existing?.governorate,
      transportType: existing?.transportType,
      transportTypes: existing?.transportTypes,
    );
  }
}

class _StationEditorDialog extends ConsumerStatefulWidget {
  const _StationEditorDialog({required this.station});

  final AdminStationRecord? station;

  @override
  ConsumerState<_StationEditorDialog> createState() =>
      _StationEditorDialogState();
}

class _StationEditorDialogState extends ConsumerState<_StationEditorDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _latController;
  late final TextEditingController _lngController;
  late final TextEditingController _orderController;
  String? _selectedLineId;
  late bool _isActive;

  @override
  void initState() {
    super.initState();
    final station = widget.station;
    _nameController = TextEditingController(text: station?.name ?? '');
    _selectedLineId = station?.lineId;
    _latController = TextEditingController(
      text: station?.lat?.toString() ?? '',
    );
    _lngController = TextEditingController(
      text: station?.lng?.toString() ?? '',
    );
    _orderController = TextEditingController(
      text: station?.order.toString() ?? '',
    );
    _isActive = station?.isActive ?? true;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _latController.dispose();
    _lngController.dispose();
    _orderController.dispose();
    super.dispose();
  }

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    Navigator.pop(
      context,
      _StationFormValue(
        name: _nameController.text.trim(),
        lineId: _selectedLineId ?? '',
        lat: _optionalDouble(_latController.text),
        lng: _optionalDouble(_lngController.text),
        order: int.parse(_orderController.text.trim()),
        isActive: _isActive,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isEditing = widget.station != null;
    final lines = ref.watch(firestoreAdminLinesProvider);
    final hasSelectedLine =
        lines.asData?.value.any((line) => line.id == _selectedLineId) ?? false;
    return AlertDialog(
      title: Text(isEditing ? l10n.adminEditStation : l10n.adminAddRealStation),
      content: SizedBox(
        width: 440,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              spacing: AppSpacing.sm,
              children: [
                TextFormField(
                  controller: _nameController,
                  decoration: InputDecoration(
                    labelText: l10n.adminRealStationName,
                  ),
                  validator: _required,
                ),
                lines.when(
                  data: _lineDropdown,
                  loading: () => const LinearProgressIndicator(),
                  error: (error, _) => Text(
                    'Could not load lines: $error',
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ),
                TextFormField(
                  controller: _latController,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                    signed: true,
                  ),
                  decoration: const InputDecoration(labelText: 'Latitude'),
                  validator: _optionalCoordinate,
                ),
                TextFormField(
                  controller: _lngController,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                    signed: true,
                  ),
                  decoration: const InputDecoration(labelText: 'Longitude'),
                  validator: _optionalCoordinate,
                ),
                TextFormField(
                  controller: _orderController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Order'),
                  validator: (value) => _number(value, int.parse),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Active'),
                  value: _isActive,
                  onChanged: (value) => setState(() => _isActive = value),
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          key: const ValueKey<String>('admin_station_save'),
          onPressed: hasSelectedLine ? _save : null,
          child: Text(l10n.trustedContactsSave),
        ),
      ],
    );
  }

  String? _required(String? value) => value == null || value.trim().isEmpty
      ? context.l10n.adminRequiredField
      : null;

  Widget _lineDropdown(List<AdminLineRecord> lines) {
    final selectedLineId = lines.any((line) => line.id == _selectedLineId)
        ? _selectedLineId
        : null;
    return DropdownButtonFormField<String>(
      key: const ValueKey<String>('admin_station_line'),
      initialValue: selectedLineId,
      decoration: InputDecoration(labelText: context.l10n.adminLineLabel),
      items: [
        for (final line in lines)
          DropdownMenuItem<String>(value: line.id, child: Text(line.name)),
      ],
      onChanged: (lineId) => setState(() => _selectedLineId = lineId),
      validator: (value) =>
          value == null ? context.l10n.adminRequiredField : null,
    );
  }

  String? _number<T>(String? value, T Function(String) parse) {
    if (value == null || value.trim().isEmpty) {
      return context.l10n.adminRequiredField;
    }

    try {
      parse(value.trim());
      return null;
    } on FormatException {
      return context.l10n.adminRequiredField;
    }
  }

  String? _optionalCoordinate(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    return double.tryParse(value.trim()) == null
        ? context.l10n.adminRequiredField
        : null;
  }

  double? _optionalDouble(String value) {
    final trimmed = value.trim();
    return trimmed.isEmpty ? null : double.parse(trimmed);
  }
}

void _showError(BuildContext context, Object error) {
  ScaffoldMessenger.of(
    context,
  ).showSnackBar(SnackBar(content: Text('Firestore operation failed: $error')));
}
