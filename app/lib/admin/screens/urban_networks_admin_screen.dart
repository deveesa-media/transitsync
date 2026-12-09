import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/data/urban_transit_network_service.dart';
import '../../core/models/urban_transit_network.dart';
import '../../core/providers/urban_transit_network_provider.dart';
import '../../core/providers/transport_mode_settings_provider.dart';
import '../../core/utils/context_extensions.dart';
import '../../core/widgets/app_map.dart';
import '../widgets/admin_data_table.dart';
import 'metro_preview_screen.dart';

class UrbanNetworksAdminScreen extends ConsumerStatefulWidget {
  const UrbanNetworksAdminScreen({super.key});

  @override
  ConsumerState<UrbanNetworksAdminScreen> createState() =>
      _UrbanNetworksAdminScreenState();
}

class _UrbanNetworksAdminScreenState
    extends ConsumerState<UrbanNetworksAdminScreen> {
  UrbanTransportMode _mode = UrbanTransportMode.metro;
  String? _lineId;

  @override
  Widget build(BuildContext context) {
    final network = ref.watch(urbanTransitAdminNetworkProvider);
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surfaceContainerLowest,
      appBar: AppBar(
        title: Text(context.l10n.adminUrbanNetworksTitle),
        centerTitle: false,
        actions: [
          IconButton(
            tooltip: context.l10n.retry,
            onPressed: () => ref.invalidate(urbanTransitAdminNetworkProvider),
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: network.when(
        data: (data) => _buildEditor(context, data),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) {
          debugPrint('Loading urban transit admin data failed: $error');
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(context.l10n.adminUrbanNetworksLoadError),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: () =>
                      ref.invalidate(urbanTransitAdminNetworkProvider),
                  child: Text(context.l10n.retry),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildEditor(BuildContext context, UrbanTransitNetworkData data) {
    final lines = data.linesFor(_mode);
    final line =
        lines.where((item) => item.id == _lineId).firstOrNull ??
        (lines.isEmpty ? null : lines.first);
    final stations =
        line?.stations.toList(growable: true) ?? <NetworkStation>[];
    final stationListStatus = line == null
        ? null
        : line.stationListStatus == 'مسودة - مخفية'
        ? context.l10n.adminUrbanDraftHidden
        : line.stationListStatus ??
              (line.isVerified ? null : context.l10n.adminUrbanDraftHidden);
    final theme = Theme.of(context);
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Center(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 12),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  SizedBox(
                    width: constraints.maxWidth < 640 ? double.infinity : 230,
                    child: DropdownButtonFormField<UrbanTransportMode>(
                      key: const ValueKey('urban-admin-mode'),
                      initialValue: _mode,
                      isExpanded: true,
                      decoration: InputDecoration(
                        labelText: context.l10n.adminUrbanModeLabel,
                      ),
                      items: [
                        for (final mode in UrbanTransportMode.values)
                          DropdownMenuItem(
                            value: mode,
                            child: Text(_urbanModeLabel(context, mode)),
                          ),
                      ],
                      onChanged: (mode) {
                        if (mode == null) return;
                        setState(() {
                          _mode = mode;
                          _lineId = null;
                        });
                      },
                    ),
                  ),
                  SizedBox(
                    width: constraints.maxWidth < 640 ? double.infinity : 440,
                    child: DropdownButtonFormField<String>(
                      key: ValueKey<String>('urban-admin-line-${_mode.json}'),
                      initialValue: line?.id,
                      isExpanded: true,
                      decoration: InputDecoration(
                        labelText: context.l10n.adminLineLabel,
                      ),
                      items: [
                        for (final item in lines)
                          DropdownMenuItem(
                            value: item.id,
                            child: Text(item.name),
                          ),
                      ],
                      onChanged: lines.isEmpty
                          ? null
                          : (value) => setState(() => _lineId = value),
                    ),
                  ),
                  FilledButton.icon(
                    key: const ValueKey('urban-admin-edit-service'),
                    onPressed: line == null
                        ? null
                        : () => _editService(context, data, line),
                    icon: const Icon(Icons.tune),
                    label: Text(context.l10n.adminUrbanSchedulesAndFares),
                  ),
                  if (_mode == UrbanTransportMode.metro)
                    OutlinedButton.icon(
                      key: const ValueKey('urban-admin-metro-preview'),
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => MetroPreviewScreen(network: data),
                        ),
                      ),
                      icon: const Icon(Icons.route_outlined),
                      label: Text(context.l10n.adminUrbanMetroPreview),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              line?.name ?? context.l10n.adminUrbanNoLines,
                              style: theme.textTheme.titleMedium,
                            ),
                          ),
                          FilledButton.icon(
                            key: const ValueKey('urban-admin-add-station'),
                            onPressed: line == null
                                ? null
                                : () => _addStation(context, line, stations),
                            icon: const Icon(Icons.add),
                            label: Text(context.l10n.adminAddRealStation),
                          ),
                        ],
                      ),
                      if (stationListStatus != null) ...[
                        const SizedBox(height: 8),
                        Text(
                          stationListStatus,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.tertiary,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              if (line != null)
                Card(
                  clipBehavior: Clip.antiAlias,
                  child: AdminDataTable(
                    height: 520,
                    minWidth: constraints.maxWidth - 80,
                    columns: [
                      DataColumn(label: Text(context.l10n.adminOrder)),
                      DataColumn(
                        label: Text(context.l10n.adminRealStationName),
                      ),
                      DataColumn(
                        label: Text(context.l10n.adminStationCoordinates),
                      ),
                      DataColumn(label: Text(context.l10n.adminActions)),
                    ],
                    rows: [
                      for (var index = 0; index < stations.length; index++)
                        _stationRow(context, line, stations, index),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  DataRow _stationRow(
    BuildContext context,
    NetworkLine line,
    List<NetworkStation> stations,
    int index,
  ) {
    final station = stations[index];
    final coordinateText = !station.hasCoordinates
        ? context.l10n.stationCoordinatePending
        : '${station.lat!.toStringAsFixed(5)}, ${station.lng!.toStringAsFixed(5)}';
    return DataRow(
      key: ValueKey<String>('urban-admin-station-${station.id}'),
      cells: [
        DataCell(Text('${index + 1}')),
        DataCell(Text(station.name)),
        DataCell(Text(coordinateText)),
        DataCell(
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                tooltip: context.l10n.adminUrbanMoveUp,
                onPressed: index == 0
                    ? null
                    : () => _moveStation(line, stations, index, index - 1),
                icon: const Icon(Icons.arrow_upward),
              ),
              IconButton(
                tooltip: context.l10n.adminUrbanMoveDown,
                onPressed: index == stations.length - 1
                    ? null
                    : () => _moveStation(line, stations, index, index + 1),
                icon: const Icon(Icons.arrow_downward),
              ),
              IconButton(
                tooltip: context.l10n.adminEditStation,
                onPressed: () => _editStation(context, line, stations, index),
                icon: const Icon(Icons.edit_outlined),
              ),
              IconButton(
                tooltip: context.l10n.deleteItem,
                onPressed: () => _deleteStation(context, line, stations, index),
                icon: const Icon(Icons.delete_outline),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _addStation(
    BuildContext context,
    NetworkLine line,
    List<NetworkStation> stations,
  ) async {
    final l10n = context.l10n;
    final station = await _showStationDialog(context, line.mode, line.id);
    if (station == null || !context.mounted || !mounted) return;
    if (stations.any(
      (item) =>
          normalizeNetworkStationName(item.name) ==
          normalizeNetworkStationName(station.name),
    )) {
      _showMessage(l10n.adminUrbanStationAlreadyExists);
      return;
    }
    await _saveStations(line, [...stations, station]);
  }

  Future<void> _editStation(
    BuildContext context,
    NetworkLine line,
    List<NetworkStation> stations,
    int index,
  ) async {
    final updated = await _showStationDialog(
      context,
      line.mode,
      line.id,
      existing: stations[index],
    );
    if (updated == null || !context.mounted || !mounted) return;
    final changed = stations.toList();
    changed[index] = updated;
    await _saveStations(line, changed);
  }

  Future<void> _deleteStation(
    BuildContext context,
    NetworkLine line,
    List<NetworkStation> stations,
    int index,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      animationStyle: AnimationStyle.noAnimation,
      builder: (context) => AlertDialog(
        title: Text(context.l10n.adminDeleteStationTitle),
        content: Text(
          context.l10n.adminUrbanDeleteStationConfirm(stations[index].name),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(context.l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(context.l10n.deleteItem),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted || !mounted) return;
    final changed = stations.toList()..removeAt(index);
    await _saveStations(line, changed);
  }

  Future<void> _moveStation(
    NetworkLine line,
    List<NetworkStation> stations,
    int from,
    int to,
  ) async {
    final changed = stations.toList();
    final item = changed.removeAt(from);
    changed.insert(to, item);
    await _saveStations(line, changed);
  }

  Future<void> _saveStations(
    NetworkLine line,
    List<NetworkStation> stations,
  ) async {
    final l10n = context.l10n;
    try {
      await ref
          .read(urbanTransitNetworkSourceProvider)
          .saveLineStations(line.mode, line.id, stations);
      ref.invalidate(urbanTransitNetworkProvider);
      ref.invalidate(urbanTransitAdminNetworkProvider);
      if (mounted) _showMessage(l10n.adminUrbanStationsSaved);
    } on Object catch (error, stackTrace) {
      debugPrint('Saving urban stations failed: $error\n$stackTrace');
      if (mounted) _showMessage(l10n.adminUrbanStationsSaveError);
    }
  }

  Future<void> _editService(
    BuildContext context,
    UrbanTransitNetworkData data,
    NetworkLine line,
  ) async {
    final l10n = context.l10n;
    final modeSettings = data.settingsFor(line.mode);
    final result = await showDialog<_ServiceEditResult>(
      context: context,
      animationStyle: AnimationStyle.noAnimation,
      builder: (context) => _ServiceEditDialog(
        mode: line.mode,
        fareBands: data.faresFor(line.mode),
        settings: NetworkOperatingSettings(
          firstTrip: line.firstTrip ?? modeSettings.firstTrip,
          lastTrip: line.lastTrip ?? modeSettings.lastTrip,
          peakFrequency: line.peakFrequency ?? modeSettings.peakFrequency,
          offPeakFrequency:
              line.offPeakFrequency ?? modeSettings.offPeakFrequency,
        ),
      ),
    );
    if (result == null || !mounted) return;
    try {
      final source = ref.read(urbanTransitNetworkSourceProvider);
      if (line.mode == UrbanTransportMode.metro) {
        await source.saveLine(
          NetworkLine(
            id: line.id,
            name: line.name,
            color: line.color,
            mode: line.mode,
            stations: line.stations,
            firstTrip: result.settings.firstTrip,
            lastTrip: result.settings.lastTrip,
            peakFrequency: result.settings.peakFrequency,
            offPeakFrequency: result.settings.offPeakFrequency,
          ),
        );
      }
      await source.saveOperatingSettings(
        line.mode,
        result.settings,
        result.fareBands,
        changedBy: 'admin',
      );
      ref.invalidate(urbanTransitNetworkProvider);
      ref.invalidate(urbanTransitAdminNetworkProvider);
      ref.invalidate(transportModeSettingsProvider);
      if (mounted) _showMessage(l10n.adminUrbanServiceSaved);
    } on Object catch (error, stackTrace) {
      debugPrint('Saving urban service settings failed: $error\n$stackTrace');
      if (mounted) _showMessage(l10n.adminUrbanServiceSaveError);
    }
  }

  Future<NetworkStation?> _showStationDialog(
    BuildContext context,
    UrbanTransportMode mode,
    String lineId, {
    NetworkStation? existing,
  }) => showDialog<NetworkStation>(
    context: context,
    animationStyle: AnimationStyle.noAnimation,
    builder: (context) =>
        _NetworkStationDialog(mode: mode, lineId: lineId, existing: existing),
  );

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }
}

class _NetworkStationDialog extends StatefulWidget {
  const _NetworkStationDialog({
    required this.mode,
    required this.lineId,
    this.existing,
  });

  final UrbanTransportMode mode;
  final String lineId;
  final NetworkStation? existing;

  @override
  State<_NetworkStationDialog> createState() => _NetworkStationDialogState();
}

class _NetworkStationDialogState extends State<_NetworkStationDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _lat;
  late final TextEditingController _lng;
  static const _fallbackLatitude = 30.0444;
  static const _fallbackLongitude = 31.2357;

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: widget.existing?.name ?? '');
    _lat = TextEditingController(text: widget.existing?.lat?.toString() ?? '');
    _lng = TextEditingController(text: widget.existing?.lng?.toString() ?? '');
  }

  @override
  void dispose() {
    _name.dispose();
    _lat.dispose();
    _lng.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(
      widget.existing == null
          ? context.l10n.adminAddStationTitle
          : context.l10n.adminEditStation,
    ),
    content: SizedBox(
      width: MediaQuery.sizeOf(context).width < 700 ? null : 560,
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _name,
                decoration: InputDecoration(
                  labelText: context.l10n.adminRealStationName,
                ),
                validator: (value) => value == null || value.trim().isEmpty
                    ? context.l10n.adminEnterStationName
                    : value.trim().length > 120
                    ? context.l10n.adminUrbanStationNameTooLong
                    : null,
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _lat,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                        signed: true,
                      ),
                      decoration: InputDecoration(
                        labelText: context.l10n.adminUrbanLatitudeOptional,
                      ),
                      validator: (value) =>
                          _coordinateError(value, minimum: 22, maximum: 31.7),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _lng,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                        signed: true,
                      ),
                      decoration: InputDecoration(
                        labelText: context.l10n.adminUrbanLongitudeOptional,
                      ),
                      validator: (value) =>
                          _coordinateError(value, minimum: 24.5, maximum: 35),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: SizedBox(
                  height: 190,
                  child: AppMap(
                    initialLatitude:
                        double.tryParse(_lat.text) ?? _fallbackLatitude,
                    initialLongitude:
                        double.tryParse(_lng.text) ?? _fallbackLongitude,
                    initialZoom: widget.existing?.lat == null ? 5 : 14,
                    clusterStations: false,
                    onTap: (latitude, longitude) {
                      setState(() {
                        _lat.text = latitude.toStringAsFixed(6);
                        _lng.text = longitude.toStringAsFixed(6);
                      });
                    },
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Text(context.l10n.adminUrbanMapHelp, textAlign: TextAlign.center),
            ],
          ),
        ),
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: Text(context.l10n.cancel),
      ),
      FilledButton(
        onPressed: _save,
        child: Text(context.l10n.trustedContactsSave),
      ),
    ],
  );

  String? _coordinateError(
    String? value, {
    required double minimum,
    required double maximum,
  }) {
    final latText = _lat.text.trim();
    final lngText = _lng.text.trim();
    if ((latText.isEmpty) != (lngText.isEmpty)) {
      return context.l10n.adminCoordinatesBothRequired;
    }
    final text = value?.trim() ?? '';
    if (text.isEmpty) return null;
    final number = double.tryParse(text);
    return number != null &&
            number.isFinite &&
            number >= minimum &&
            number <= maximum
        ? null
        : minimum == 22
        ? context.l10n.adminLatitudeInvalid
        : context.l10n.adminLongitudeInvalid;
  }

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final name = _name.text.trim();
    final lat = _lat.text.trim().isEmpty
        ? null
        : double.parse(_lat.text.trim());
    final lng = _lng.text.trim().isEmpty
        ? null
        : double.parse(_lng.text.trim());
    Navigator.pop(
      context,
      NetworkStation(
        id:
            widget.existing != null &&
                normalizeNetworkStationName(widget.existing!.name) ==
                    normalizeNetworkStationName(name)
            ? widget.existing!.id
            : urbanStationIdForName(name),
        lineId: widget.lineId,
        name: name,
        order: widget.existing?.order ?? 0,
        mode: widget.mode,
        lat: lat,
        lng: lng,
      ),
    );
  }
}

class _ServiceEditResult {
  const _ServiceEditResult(this.settings, this.fareBands);

  final NetworkOperatingSettings settings;
  final List<NetworkFareBand> fareBands;
}

class _ServiceEditDialog extends StatefulWidget {
  const _ServiceEditDialog({
    required this.mode,
    required this.settings,
    required this.fareBands,
  });

  final UrbanTransportMode mode;
  final NetworkOperatingSettings settings;
  final List<NetworkFareBand> fareBands;

  @override
  State<_ServiceEditDialog> createState() => _ServiceEditDialogState();
}

class _ServiceEditDialogState extends State<_ServiceEditDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _first;
  late final TextEditingController _last;
  late final TextEditingController _peak;
  late final TextEditingController _offPeak;
  late final List<TextEditingController> _prices;

  @override
  void initState() {
    super.initState();
    _first = TextEditingController(text: widget.settings.firstTrip ?? '');
    _last = TextEditingController(text: widget.settings.lastTrip ?? '');
    _peak = TextEditingController(
      text: widget.settings.peakFrequency?.toString() ?? '',
    );
    _offPeak = TextEditingController(
      text: widget.settings.offPeakFrequency?.toString() ?? '',
    );
    _prices = widget.fareBands
        .map(
          (band) => TextEditingController(
            text: band.priceEgp == band.priceEgp.roundToDouble()
                ? band.priceEgp.toStringAsFixed(0)
                : band.priceEgp.toString(),
          ),
        )
        .toList(growable: false);
  }

  @override
  void dispose() {
    _first.dispose();
    _last.dispose();
    _peak.dispose();
    _offPeak.dispose();
    for (final price in _prices) {
      price.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(
      '${_urbanModeLabel(context, widget.mode)}: '
      '${context.l10n.adminUrbanSchedulesAndFares}',
    ),
    content: SizedBox(
      width: 600,
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _first,
                      decoration: InputDecoration(
                        labelText: context.l10n.adminUrbanFirstTrip,
                        hintText: context.l10n.adminUrbanTimeFormat,
                      ),
                      validator: _validateTime,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _last,
                      decoration: InputDecoration(
                        labelText: context.l10n.adminUrbanLastTrip,
                        hintText: context.l10n.adminUrbanTimeFormat,
                      ),
                      validator: _validateTime,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _peak,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: context.l10n.adminUrbanPeakFrequency,
                      ),
                      validator: _validateFrequency,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _offPeak,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: context.l10n.adminUrbanOffPeakFrequency,
                      ),
                      validator: _validateFrequency,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              for (var index = 0; index < widget.fareBands.length; index++)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: TextFormField(
                    controller: _prices[index],
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: InputDecoration(
                      labelText:
                          '${_bandLabel(context, widget.fareBands[index])} - '
                          '${context.l10n.currencyEgpShort}',
                    ),
                    validator: _validatePrice,
                  ),
                ),
            ],
          ),
        ),
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: Text(context.l10n.cancel),
      ),
      FilledButton(
        onPressed: _save,
        child: Text(context.l10n.trustedContactsSave),
      ),
    ],
  );

  String? _validateTime(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return null;
    return RegExp(r'^(?:[01]\d|2[0-3]):[0-5]\d$').hasMatch(text)
        ? null
        : context.l10n.adminTrainTimeValidation;
  }

  String? _validateFrequency(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return null;
    final frequency = int.tryParse(text);
    return frequency != null && frequency > 0 && frequency <= 180
        ? null
        : context.l10n.adminUrbanFrequencyValidation;
  }

  String? _validatePrice(String? value) {
    final price = double.tryParse(value?.trim() ?? '');
    return price != null && price.isFinite && price >= 0 && price <= 10000
        ? null
        : context.l10n.adminSchedulePriceValidation;
  }

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final bands = [
      for (var index = 0; index < widget.fareBands.length; index++)
        NetworkFareBand(
          minStations: widget.fareBands[index].minStations,
          maxStations: widget.fareBands[index].maxStations,
          priceEgp: double.parse(_prices[index].text.trim()),
        ),
    ];
    Navigator.pop(
      context,
      _ServiceEditResult(
        NetworkOperatingSettings(
          firstTrip: _optional(_first.text),
          lastTrip: _optional(_last.text),
          peakFrequency: int.tryParse(_peak.text.trim()),
          offPeakFrequency: int.tryParse(_offPeak.text.trim()),
        ),
        bands,
      ),
    );
  }

  String? _optional(String value) {
    final text = value.trim();
    return text.isEmpty ? null : text;
  }

  String _bandLabel(BuildContext context, NetworkFareBand band) {
    final max = band.maxStations;
    if (max == null) {
      return context.l10n.adminUrbanStationBandOneOrMore(
        context.localizeDigits('${band.minStations}'),
      );
    }
    if (band.minStations == max) {
      return context.l10n.adminStationCount(max);
    }
    return context.l10n.adminUrbanStationBandRange(
      context.localizeDigits('${band.minStations}'),
      context.localizeDigits('$max'),
    );
  }
}

String _urbanModeLabel(BuildContext context, UrbanTransportMode mode) =>
    switch (mode) {
      UrbanTransportMode.metro => context.l10n.modeMetro,
      UrbanTransportMode.lrt => context.l10n.modeElectricTrain,
      UrbanTransportMode.monorail => context.l10n.modeMonorail,
      UrbanTransportMode.brt => context.l10n.modeBrt,
    };
