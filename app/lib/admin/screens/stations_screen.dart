import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_spacing.dart';
import '../../core/widgets/bordered_card.dart';
import '../../data/real_stations.dart';
import '../admin_strings.dart';
import '../stations_provider.dart';
import '../widgets/admin_page.dart';

class StationsScreen extends ConsumerStatefulWidget {
  const StationsScreen({super.key});

  @override
  ConsumerState<StationsScreen> createState() => _StationsScreenState();
}

class _StationsScreenState extends ConsumerState<StationsScreen> {
  Future<void> _editStation([RealMetroStation? station]) async {
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => _StationEditorDialog(
        station: station,
        onSave: (name, lineId) async {
          final stations = ref.read(adminStationsProvider.notifier);
          if (station == null) {
            await stations.add(name: name, lineId: lineId);
          } else {
            await stations.updateStation(
              station.id,
              name: name,
              lineId: lineId,
            );
          }
        },
      ),
    );
  }

  Future<void> _deleteStation(RealMetroStation station) async {
    final strings = AdminStrings.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(strings.deleteStation),
        content: Text(strings.stationName(station)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(strings.cancel),
          ),
          FilledButton(
            key: const ValueKey<String>('admin_station_delete_confirm'),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(strings.delete),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await ref.read(adminStationsProvider.notifier).delete(station.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final stations = ref.watch(adminStationsProvider);
    final strings = AdminStrings.of(context);
    return AdminPage(
      title: strings.cairoMetroStations,
      children: [
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: FilledButton.icon(
            key: const ValueKey<String>('admin_add_station'),
            onPressed: () => _editStation(),
            icon: const Icon(Icons.add),
            label: Text(strings.addRealStation),
          ),
        ),
        stations.when(
          data: (items) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.sm,
            children: [
              if (items.isEmpty) Text(strings.noStations),
              for (final station in items)
                BorderedCard(
                  key: ValueKey<String>('admin_station_${station.id}'),
                  margin: EdgeInsets.zero,
                  padding: EdgeInsets.zero,
                  child: ListTile(
                    title: Text(strings.stationName(station)),
                    subtitle: Text(strings.lineName(station.lineId)),
                    trailing: Wrap(
                      spacing: AppSpacing.xs,
                      children: [
                        IconButton(
                          key: ValueKey<String>(
                            'admin_station_edit_${station.id}',
                          ),
                          tooltip:
                              '${strings.editStation} ${strings.stationName(station)}',
                          onPressed: () => _editStation(station),
                          icon: const Icon(Icons.edit_outlined),
                        ),
                        IconButton(
                          key: ValueKey<String>(
                            'admin_station_delete_${station.id}',
                          ),
                          tooltip:
                              '${strings.delete} ${strings.stationName(station)}',
                          onPressed: () => _deleteStation(station),
                          icon: const Icon(Icons.delete_outline),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (_, _) => Text(strings.couldNotLoadStations),
        ),
      ],
    );
  }
}

class _StationEditorDialog extends StatefulWidget {
  const _StationEditorDialog({required this.station, required this.onSave});

  final RealMetroStation? station;
  final Future<void> Function(String name, String lineId) onSave;

  @override
  State<_StationEditorDialog> createState() => _StationEditorDialogState();
}

class _StationEditorDialogState extends State<_StationEditorDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  var _initialized = false;
  late String _selectedLineId =
      widget.station?.lineId ?? realMetroLines.first.id;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    final station = widget.station;
    if (station != null) {
      _nameController.text = AdminStrings.of(context).stationName(station);
    }
    _initialized = true;
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final strings = AdminStrings.of(context);
    return AlertDialog(
      title: Text(
        widget.station == null ? strings.addRealStation : strings.editStation,
      ),
      content: SizedBox(
        width: 360,
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                key: const ValueKey<String>('admin_station_name'),
                controller: _nameController,
                decoration: InputDecoration(labelText: strings.realStationName),
                validator: (value) => value == null || value.trim().isEmpty
                    ? strings.enterStationName
                    : null,
              ),
              const SizedBox(height: AppSpacing.md),
              DropdownButtonFormField<String>(
                key: const ValueKey<String>('admin_station_line'),
                initialValue: _selectedLineId,
                isExpanded: true,
                decoration: InputDecoration(labelText: strings.metroLine),
                items: [
                  for (final line in realMetroLines)
                    DropdownMenuItem(
                      value: line.id,
                      child: Text(
                        strings.lineName(line.id),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                ],
                onChanged: (value) {
                  if (value != null) setState(() => _selectedLineId = value);
                },
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(strings.cancel),
        ),
        FilledButton(
          key: const ValueKey<String>('admin_station_save'),
          onPressed: () async {
            if (!(_formKey.currentState?.validate() ?? false)) return;
            final station = widget.station;
            final localizedName = station == null
                ? null
                : strings.stationName(station);
            final name =
                station != null && _nameController.text == localizedName
                ? station.name
                : _nameController.text;
            await widget.onSave(name, _selectedLineId);
            if (!context.mounted) return;
            Navigator.pop(context);
          },
          child: Text(strings.save),
        ),
      ],
    );
  }
}
