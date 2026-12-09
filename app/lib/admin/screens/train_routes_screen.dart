import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/motion/motion_tokens.dart';
import '../../core/models/train_route.dart';
import '../../core/providers/train_route_provider.dart';
import '../../core/utils/context_extensions.dart';
import '../widgets/admin_data_table.dart';
import '../widgets/admin_page.dart';

class TrainRouteAdminDisplayData {
  const TrainRouteAdminDisplayData({
    required this.trainType,
    required this.classType,
    required this.departureTime,
    required this.arrivalTime,
    required this.duration,
    required this.fareLabel,
    required this.isAC,
    required this.status,
    required this.isEstimated,
  });

  final String trainType;
  final String classType;
  final String departureTime;
  final String arrivalTime;
  final String duration;
  final String fareLabel;
  final bool? isAC;
  final String status;
  final bool isEstimated;
}

TrainRouteAdminDisplayData trainRouteAdminDisplayData({
  required TrainRoute? route,
  required String trainNumber,
  required String from,
  required String to,
  AppLocalizations? l10n,
}) {
  final fareValues = <String>[
    if (route?.price != null) _formatPrice(route!.price!),
    if (route?.firstClassPrice != null)
      '${l10n?.adminTrainFirstClassFare ?? 'أولى'} ${_formatPrice(route!.firstClassPrice!)}',
    if (route?.secondClassPrice != null)
      '${l10n?.adminTrainSecondClassFare ?? 'ثانية'} ${_formatPrice(route!.secondClassPrice!)}',
  ];
  final routeType = route?.trainType;
  final routeClass = route?.classType;
  final isVerified = route?.isVerified == true;
  String sourcedOrEstimated(String? value) {
    final estimated = l10n?.adminTrainEstimated ?? 'تقديري';
    if (value == null || value == pendingTrainRouteValue) return estimated;
    return isVerified ? value : '$value ($estimated)';
  }

  return TrainRouteAdminDisplayData(
    trainType: sourcedOrEstimated(routeType),
    classType: sourcedOrEstimated(routeClass),
    departureTime: sourcedOrEstimated(route?.departureTime),
    arrivalTime: sourcedOrEstimated(route?.arrivalTime),
    duration: sourcedOrEstimated(route?.duration),
    fareLabel: fareValues.isEmpty
        ? sourcedOrEstimated(null)
        : '${fareValues.join(' / ')} ${l10n?.adminTrainCurrency ?? 'جنيه'}'
              '${isVerified ? '' : ' (${l10n?.adminTrainEstimated ?? 'تقديري'})'}',
    isAC: route?.isAC,
    status: isVerified
        ? l10n?.adminTrainVerifiedViaEnr ?? 'موثق عبر ENR'
        : l10n?.adminTrainEstimated ?? 'تقديري',
    isEstimated: !isVerified,
  );
}

class TrainRoutesScreen extends ConsumerStatefulWidget {
  const TrainRoutesScreen({super.key});

  @override
  ConsumerState<TrainRoutesScreen> createState() => _TrainRoutesScreenState();
}

class _TrainRoutesScreenState extends ConsumerState<TrainRoutesScreen> {
  final _searchController = TextEditingController();
  String? _fromFilter;
  String? _toFilter;
  String? _typeFilter;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _edit([TrainRoute? route]) async {
    final value = await showDialog<TrainRoute>(
      context: context,
      animationStyle: AnimationStyle.noAnimation,
      builder: (_) => _TrainRouteDialog(route: route),
    );
    if (value == null || !mounted) return;
    final service = ref.read(trainRouteServiceProvider);
    if (service == null) {
      _showMessage(context.l10n.adminTrainFirebaseUnavailable);
      return;
    }
    try {
      if (route == null) {
        await service.create(value);
      } else {
        await service.update(value);
      }
      ref.invalidate(trainRoutesProvider);
      ref.invalidate(adminTrainRoutesProvider);
      if (mounted) _showMessage(context.l10n.adminTrainSaved);
    } on Object catch (error, stackTrace) {
      debugPrint('Saving train route failed: $error\n$stackTrace');
      if (mounted) _showMessage(context.l10n.adminTrainSaveError);
    }
  }

  Future<void> _delete(TrainRoute route) async {
    final confirmed = await showDialog<bool>(
      context: context,
      animationStyle: AnimationStyle.noAnimation,
      builder: (dialogContext) => AlertDialog(
        title: Text(context.l10n.adminTrainDeleteRouteTitle),
        content: Text(
          context.l10n.adminTrainDeleteRouteConfirm(route.trainNumber),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(context.l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(context.l10n.deleteItem),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    final service = ref.read(trainRouteServiceProvider);
    if (service == null) {
      _showMessage(context.l10n.adminTrainFirebaseUnavailable);
      return;
    }
    try {
      await service.delete(route.id);
      ref.invalidate(trainRoutesProvider);
      ref.invalidate(adminTrainRoutesProvider);
    } on Object catch (error, stackTrace) {
      debugPrint('Deleting train route failed: $error\n$stackTrace');
      if (mounted) _showMessage(context.l10n.adminTrainDeleteError);
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final routes = ref.watch(adminTrainRoutesProvider);
    final l10n = context.l10n;
    return AdminPage(
      title: l10n.adminTrainRoutesTitle,
      maxWidth: 1800,
      children: [
        FilledButton.icon(
          key: const ValueKey<String>('add_train_route'),
          onPressed: () => _edit(),
          icon: const Icon(Icons.add),
          label: Text(l10n.adminTrainAddRoute),
        ),
        const SizedBox(height: 20),
        routes.when(
          data: (items) {
            final filtered = _filter(items);
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    SizedBox(
                      width: 220,
                      child: TextField(
                        controller: _searchController,
                        onChanged: (_) => setState(() {}),
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          labelText: l10n.adminTrainSearchNumber,
                          prefixIcon: const Icon(Icons.search),
                        ),
                      ),
                    ),
                    _filterDropdown(
                      label: l10n.fromLabel,
                      value: _fromFilter,
                      values: items.map((route) => route.from).toSet().toList()
                        ..sort(),
                      onChanged: (value) => setState(() => _fromFilter = value),
                    ),
                    _filterDropdown(
                      label: l10n.toLabel,
                      value: _toFilter,
                      values: items.map((route) => route.to).toSet().toList()
                        ..sort(),
                      onChanged: (value) => setState(() => _toFilter = value),
                    ),
                    _filterDropdown(
                      label: l10n.adminTrainTypeColumn,
                      value: _typeFilter,
                      values: trainRouteTypes,
                      onChanged: (value) => setState(() => _typeFilter = value),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                if (filtered.isEmpty)
                  Padding(
                    padding: const EdgeInsets.all(24),
                    child: Center(child: Text(l10n.adminTrainNoMatches)),
                  )
                else
                  Card(
                    clipBehavior: Clip.antiAlias,
                    margin: EdgeInsets.zero,
                    child: AdminDataTable(
                      height: 560,
                      minWidth: 1550,
                      dataRowHeight: 128,
                      columns: [
                        DataColumn(label: Text(l10n.adminTrainRouteColumn)),
                        DataColumn(label: Text(l10n.adminTrainNumberColumn)),
                        DataColumn(label: Text(l10n.adminTrainTypeColumn)),
                        DataColumn(label: Text(l10n.adminTrainClassColumn)),
                        DataColumn(label: Text(l10n.adminTrainDepartureColumn)),
                        DataColumn(label: Text(l10n.adminTrainArrivalColumn)),
                        DataColumn(label: Text(l10n.adminTrainDurationColumn)),
                        DataColumn(label: Text(l10n.adminTrainFareColumn)),
                        DataColumn(label: Text(l10n.adminTrainStopsColumn)),
                        DataColumn(label: Text(l10n.adminTrainAcColumn)),
                        DataColumn(label: Text(l10n.adminTrainStatusColumn)),
                        DataColumn(label: Text(l10n.adminTrainActionsColumn)),
                      ],
                      rows: [
                        for (final route in filtered)
                          _routeDataRow(context, route),
                      ],
                    ),
                  ),
              ],
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, stackTrace) {
            debugPrint('Loading train routes failed: $error\n$stackTrace');
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(l10n.adminTrainDataLoadError),
                TextButton(
                  onPressed: () => ref.invalidate(trainRoutesProvider),
                  child: Text(l10n.retry),
                ),
              ],
            );
          },
        ),
      ],
    );
  }

  DataRow _routeDataRow(BuildContext context, TrainRoute route) {
    final display = trainRouteAdminDisplayData(
      route: route,
      trainNumber: route.trainNumber,
      from: route.from,
      to: route.to,
      l10n: context.l10n,
    );
    return DataRow(
      key: ValueKey<String>('train_route_${route.id}'),
      cells: [
        DataCell(Text('${route.from} ← ${route.to}')),
        DataCell(
          Text(
            route.trainNumber == pendingTrainRouteValue
                ? context.l10n.adminTrainEstimated
                : route.trainNumber,
          ),
        ),
        DataCell(_displayValue(display.trainType, display.isEstimated)),
        DataCell(_displayValue(display.classType, display.isEstimated)),
        DataCell(_displayValue(display.departureTime, display.isEstimated)),
        DataCell(_displayValue(display.arrivalTime, display.isEstimated)),
        DataCell(_displayValue(display.duration, display.isEstimated)),
        DataCell(
          _displayValue(
            display.fareLabel,
            display.isEstimated,
            style: Theme.of(context).textTheme.titleSmall
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
        ),
        DataCell(_stopChips(route.stopNames)),
        DataCell(
          _displayValue(
            display.isAC == null
                ? context.l10n.adminTrainEstimated
                : display.isAC!
                ? context.l10n.adminTrainAcYes
                : context.l10n.adminTrainAcNo,
            display.isEstimated || display.isAC == null,
          ),
        ),
        DataCell(
          _displayValue(
            route.isActive == true
                ? context.l10n.adminTrainActive
                : context.l10n.adminTrainInactive,
            display.isEstimated,
          ),
        ),
        DataCell(
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                tooltip: context.l10n.adminTrainEdit,
                onPressed: () => _edit(route),
                icon: const Icon(Icons.edit_outlined),
              ),
              IconButton(
                tooltip: context.l10n.deleteItem,
                onPressed: () => _delete(route),
                icon: const Icon(Icons.delete_outline),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _stopChips(List<String> stops) {
    if (stops.isEmpty) {
      return Text(context.l10n.adminTrainEstimated);
    }
    final visible = stops.take(3);
    final remaining = stops.length - 3;
    return SizedBox(
      width: 208,
      child: Wrap(
        spacing: 3,
        runSpacing: 2,
        children: [
          for (final stop in visible)
            Chip(
              chipAnimationStyle: MotionTokens.noAnimationChipStyle,
              label: Text(stop, style: const TextStyle(fontSize: 10)),
              visualDensity: VisualDensity.compact,
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
              padding: const EdgeInsets.symmetric(horizontal: 3),
            ),
          if (remaining > 0)
            Chip(
              chipAnimationStyle: MotionTokens.noAnimationChipStyle,
              label: Text(
                context.l10n.adminTrainExtraStops(
                  context.localizeDigits('$remaining'),
                ),
                style: const TextStyle(fontSize: 10),
              ),
              visualDensity: VisualDensity.compact,
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
              padding: const EdgeInsets.symmetric(horizontal: 3),
            ),
        ],
      ),
    );
  }

  Widget _displayValue(String value, bool isEstimated, {TextStyle? style}) =>
      Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(value, style: style),
          if (isEstimated)
            Text(
              context.l10n.adminTrainEstimatedData,
              style: const TextStyle(fontSize: 10, color: Colors.deepOrange),
            ),
        ],
      );

  List<TrainRoute> _filter(List<TrainRoute> items) {
    final preferredByNumber = <String, TrainRoute>{};
    for (final route in items) {
      final current = preferredByNumber[route.trainNumber];
      if (current == null ||
          _trainRouteCompleteness(route) > _trainRouteCompleteness(current)) {
        preferredByNumber[route.trainNumber] = route;
      }
    }
    final number = _searchController.text.trim();
    return preferredByNumber.values
        .where((route) {
          return (_fromFilter == null || route.from == _fromFilter) &&
              (_toFilter == null || route.to == _toFilter) &&
              (_typeFilter == null || route.trainType == _typeFilter) &&
              (number.isEmpty || route.trainNumber.contains(number));
        })
        .toList(growable: false);
  }

  int _trainRouteCompleteness(TrainRoute route) =>
      (route.isVerified ? 100 : 0) +
      (route.isActive == true ? 10 : 0) +
      (route.price != null ||
              route.firstClassPrice != null ||
              route.secondClassPrice != null
          ? 4
          : 0) +
      (route.departureTime != null ? 2 : 0) +
      (route.arrivalTime != null ? 2 : 0) +
      (route.duration != null ? 2 : 0) +
      (route.stopNames.isNotEmpty ? 1 : 0);

  Widget _filterDropdown({
    required String label,
    required String? value,
    required List<String> values,
    required ValueChanged<String?> onChanged,
  }) => SizedBox(
    width: 190,
    child: DropdownButtonFormField<String>(
      initialValue: values.contains(value) ? value : null,
      isExpanded: true,
      decoration: InputDecoration(labelText: label),
      items: [
        DropdownMenuItem<String>(
          value: null,
          child: Text(context.l10n.modeAll),
        ),
        for (final item in values)
          DropdownMenuItem<String>(value: item, child: Text(item)),
      ],
      onChanged: onChanged,
    ),
  );
}

class _TrainRouteDialog extends StatefulWidget {
  const _TrainRouteDialog({required this.route});

  final TrainRoute? route;

  @override
  State<_TrainRouteDialog> createState() => _TrainRouteDialogState();
}

class _TrainRouteDialogState extends State<_TrainRouteDialog> {
  final _formKey = GlobalKey<FormState>();
  late final Map<String, TextEditingController> _fields;
  late final List<TextEditingController> _stopFields;
  late String _trainType;
  late String _classType;
  late bool? _isAC;
  late bool? _isActive;
  late bool _isVerified;
  late String _stopsStatus;

  @override
  void initState() {
    super.initState();
    final route = widget.route;
    _fields = {
      'from': TextEditingController(text: route?.from ?? ''),
      'to': TextEditingController(text: route?.to ?? ''),
      'fromStationId': TextEditingController(text: route?.fromStationId ?? ''),
      'toStationId': TextEditingController(text: route?.toStationId ?? ''),
      'trainNumber': TextEditingController(text: route?.trainNumber ?? ''),
      'price': TextEditingController(
        text: route?.price == null ? '' : _formatPrice(route!.price!),
      ),
      'firstClassPrice': TextEditingController(
        text: route?.firstClassPrice == null
            ? ''
            : _formatPrice(route!.firstClassPrice!),
      ),
      'secondClassPrice': TextEditingController(
        text: route?.secondClassPrice == null
            ? ''
            : _formatPrice(route!.secondClassPrice!),
      ),
      'departureTime': TextEditingController(text: route?.departureTime ?? ''),
      'arrivalTime': TextEditingController(text: route?.arrivalTime ?? ''),
      'duration': TextEditingController(text: route?.duration ?? ''),
      'verificationSource': TextEditingController(
        text: route?.verificationSource ?? '',
      ),
    };
    _stopFields =
        route?.stopNames
            .map((stop) => TextEditingController(text: stop))
            .toList() ??
        <TextEditingController>[];
    _trainType = route?.trainType ?? trainRouteTypes.first;
    _classType = route?.classType ?? trainRouteClasses.first;
    _isAC = route?.isAC;
    _isActive = route?.isActive;
    _isVerified = route?.isVerified ?? false;
    _stopsStatus = route?.stopsStatus ?? pendingTrainStopsStatus;
  }

  @override
  void dispose() {
    for (final controller in _fields.values) {
      controller.dispose();
    }
    for (final controller in _stopFields) {
      controller.dispose();
    }
    super.dispose();
  }

  String? _validateEndpoint(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return context.l10n.adminRequiredField;
    return trimmed.length <= 100
        ? null
        : context.l10n.adminTrainLengthLimit('100');
  }

  String? _validateStationId(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return context.l10n.adminRequiredField;
    return trimmed.length <= 120
        ? null
        : context.l10n.adminTrainLengthLimit('120');
  }

  String? _validateTrainNumber(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return context.l10n.adminRequiredField;
    return text == pendingTrainRouteValue ||
            RegExp(r'^[0-9]{1,8}$').hasMatch(text)
        ? null
        : context.l10n.adminTrainNumberValidation;
  }

  String? _validateTime(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return null;
    return RegExp(r'^(?:[01]\d|2[0-3]):[0-5]\d$').hasMatch(text)
        ? null
        : context.l10n.adminTrainTimeValidation;
  }

  String? _validatePrice(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return null;
    final price = double.tryParse(text);
    return price != null && price.isFinite && price >= 0 && price <= 10000
        ? null
        : context.l10n.adminTrainPriceValidation;
  }

  String? _validateDuration(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return null;
    return RegExp(r'^\d{1,3}h [0-5]\dm$').hasMatch(text)
        ? null
        : context.l10n.adminTrainDurationValidation;
  }

  String? _validateVerificationSource(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty && !_isVerified) return null;
    final uri = Uri.tryParse(text);
    return uri != null &&
            uri.scheme == 'https' &&
            uri.hasAuthority &&
            (uri.host.toLowerCase() == 'enr.gov.eg' ||
                uri.host.toLowerCase().endsWith('.enr.gov.eg'))
        ? null
        : context.l10n.adminTrainSourceValidation;
  }

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    try {
      final stopNames = _stopFields
          .map((field) => field.text.trim())
          .where((name) => name.isNotEmpty)
          .toList(growable: false);
      final route = TrainRoute.fromFirestore(widget.route?.id ?? 'new', {
        'from': _fields['from']!.text.trim(),
        'to': _fields['to']!.text.trim(),
        'fromStationId': _fields['fromStationId']!.text.trim(),
        'toStationId': _fields['toStationId']!.text.trim(),
        'trainType': _trainType,
        'trainNumber': _fields['trainNumber']!.text.trim(),
        'classType': _classType,
        'price': double.tryParse(_fields['price']!.text.trim()),
        'firstClassPrice': double.tryParse(
          _fields['firstClassPrice']!.text.trim(),
        ),
        'secondClassPrice': double.tryParse(
          _fields['secondClassPrice']!.text.trim(),
        ),
        'departureTime': _fields['departureTime']!.text.trim().isEmpty
            ? null
            : _fields['departureTime']!.text.trim(),
        'arrivalTime': _fields['arrivalTime']!.text.trim().isEmpty
            ? null
            : _fields['arrivalTime']!.text.trim(),
        'duration': _fields['duration']!.text.trim().isEmpty
            ? null
            : _fields['duration']!.text.trim(),
        'stops': stopNames.length,
        'stopNames': stopNames,
        'isAC': _isAC,
        'isActive': _isActive,
        'isVerified': _isVerified,
        'stopsStatus': _stopsStatus,
        if (_fields['verificationSource']!.text.trim().isNotEmpty)
          'verificationSource': _fields['verificationSource']!.text.trim(),
      });
      Navigator.pop(context, route.copyWith(id: widget.route?.id ?? ''));
    } on FormatException catch (error) {
      debugPrint('Invalid train route data: ${error.message}');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.adminTrainInvalidRouteData)),
      );
    }
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(
      widget.route == null
          ? context.l10n.adminTrainFormAddTitle
          : context.l10n.adminTrainFormEditTitle,
    ),
    content: SizedBox(
      width: MediaQuery.sizeOf(context).width < 700 ? null : 680,
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 12,
            children: [
              _textField(
                'from',
                context.l10n.fromLabel,
                validator: _validateEndpoint,
              ),
              _textField(
                'to',
                context.l10n.toLabel,
                validator: _validateEndpoint,
              ),
              _textField(
                'fromStationId',
                context.l10n.adminTrainFromStationId,
                validator: _validateStationId,
              ),
              _textField(
                'toStationId',
                context.l10n.adminTrainToStationId,
                validator: _validateStationId,
              ),
              DropdownButtonFormField<String>(
                initialValue: _trainType,
                decoration: InputDecoration(
                  labelText: context.l10n.adminTrainTypeLabel,
                ),
                items: [
                  for (final type in trainRouteTypes)
                    DropdownMenuItem(
                      value: type,
                      child: Text(
                        type == pendingTrainRouteValue
                            ? context.l10n.adminTrainDraftHidden
                            : type,
                      ),
                    ),
                ],
                onChanged: (value) {
                  if (value != null) setState(() => _trainType = value);
                },
              ),
              _textField(
                'trainNumber',
                context.l10n.adminTrainNumberColumn,
                validator: _validateTrainNumber,
              ),
              DropdownButtonFormField<String>(
                initialValue: _classType,
                decoration: InputDecoration(
                  labelText: context.l10n.adminTrainClassLabel,
                ),
                items: [
                  for (final item in trainRouteClasses)
                    DropdownMenuItem(
                      value: item,
                      child: Text(
                        item == pendingTrainRouteValue
                            ? context.l10n.adminTrainDraftHidden
                            : item,
                      ),
                    ),
                ],
                onChanged: (value) {
                  if (value != null) setState(() => _classType = value);
                },
              ),
              _textField(
                'price',
                context.l10n.adminTrainPriceOptional,
                validator: _validatePrice,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
              ),
              _textField(
                'firstClassPrice',
                context.l10n.adminTrainFirstClassPrice,
                validator: _validatePrice,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
              ),
              _textField(
                'secondClassPrice',
                context.l10n.adminTrainSecondClassPrice,
                validator: _validatePrice,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
              ),
              _textField(
                'departureTime',
                context.l10n.adminTrainDepartureTime,
                validator: _validateTime,
              ),
              _textField(
                'arrivalTime',
                context.l10n.adminTrainArrivalTime,
                validator: _validateTime,
              ),
              _textField(
                'duration',
                context.l10n.adminTrainDurationLabel,
                validator: _validateDuration,
              ),
              _textField(
                'verificationSource',
                context.l10n.adminTrainSourceUrl,
                validator: _validateVerificationSource,
                keyboardType: TextInputType.url,
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(context.l10n.adminTrainVerifiedTitle),
                subtitle: Text(context.l10n.adminTrainVerifiedHelp),
                value: _isVerified,
                onChanged: (value) => setState(() => _isVerified = value),
              ),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      context.l10n.adminTrainStopsOrder,
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                  ),
                  IconButton(
                    key: const ValueKey<String>('add_train_stop'),
                    tooltip: context.l10n.adminTrainAddStop,
                    onPressed: _stopFields.length >= 30
                        ? null
                        : () => setState(
                            () => _stopFields.add(TextEditingController()),
                          ),
                    icon: const Icon(Icons.add_circle_outline),
                  ),
                ],
              ),
              if (_stopFields.isEmpty)
                Text(context.l10n.adminTrainDraftHidden)
              else
                for (var index = 0; index < _stopFields.length; index++)
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          key: ValueKey<String>('train_stop_$index'),
                          controller: _stopFields[index],
                          decoration: InputDecoration(
                            labelText: context.l10n.adminTrainStopField(
                              context.localizeDigits('${index + 1}'),
                            ),
                          ),
                          validator: (value) {
                            final text = value?.trim() ?? '';
                            if (text.isEmpty) {
                              return context.l10n.adminRequiredField;
                            }
                            return text.length <= 120
                                ? null
                                : context.l10n.adminTrainLengthLimit('120');
                          },
                        ),
                      ),
                      IconButton(
                        tooltip: context.l10n.adminTrainDeleteStop,
                        onPressed: () => setState(() {
                          _stopFields.removeAt(index).dispose();
                        }),
                        icon: const Icon(Icons.remove_circle_outline),
                      ),
                    ],
                  ),
              DropdownButtonFormField<String>(
                initialValue: _stopsStatus,
                decoration: InputDecoration(
                  labelText: context.l10n.adminTrainStopsStatus,
                ),
                items: [
                  DropdownMenuItem(
                    value: verifiedTrainStopsStatus,
                    child: Text(context.l10n.adminTrainStopsVerified),
                  ),
                  DropdownMenuItem(
                    value: pendingTrainStopsStatus,
                    child: Text(context.l10n.adminTrainStopsPending),
                  ),
                ],
                onChanged: (value) {
                  if (value != null) setState(() => _stopsStatus = value);
                },
              ),
              _pendingBooleanField(
                label: context.l10n.adminTrainAcColumn,
                value: _isAC,
                onChanged: (value) => setState(() => _isAC = value),
              ),
              _pendingBooleanField(
                label: context.l10n.adminTrainServiceStatus,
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
        child: Text(context.l10n.cancel),
      ),
      FilledButton(
        onPressed: _save,
        child: Text(context.l10n.trustedContactsSave),
      ),
    ],
  );

  Widget _textField(
    String key,
    String label, {
    String? Function(String?)? validator,
    TextInputType? keyboardType,
    List<TextInputFormatter>? inputFormatters,
  }) => TextFormField(
    controller: _fields[key],
    decoration: InputDecoration(labelText: label),
    validator: validator,
    keyboardType: keyboardType,
    inputFormatters: inputFormatters,
  );

  Widget _pendingBooleanField({
    required String label,
    required bool? value,
    required ValueChanged<bool?> onChanged,
  }) => DropdownButtonFormField<String>(
    initialValue: value == null ? '' : value.toString(),
    decoration: InputDecoration(labelText: label),
    items: [
      DropdownMenuItem(
        value: '',
        child: Text(context.l10n.adminTrainDraftHidden),
      ),
      DropdownMenuItem(
        value: 'true',
        child: Text(context.l10n.adminTrainAcYes),
      ),
      DropdownMenuItem(
        value: 'false',
        child: Text(context.l10n.adminTrainAcNo),
      ),
    ],
    onChanged: (selected) => onChanged(
      selected == '' || selected == null ? null : selected == 'true',
    ),
  );
}

String _formatPrice(double price) => price == price.roundToDouble()
    ? price.toStringAsFixed(0)
    : price.toStringAsFixed(2);
