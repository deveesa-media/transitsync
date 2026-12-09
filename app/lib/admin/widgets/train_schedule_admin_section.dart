import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/motion/motion_tokens.dart';
import '../../data/train_schedule.dart';
import '../../core/providers/all_transit_data_provider.dart';
import '../../core/utils/context_extensions.dart';
import '../auth_provider.dart';
import '../firestore_admin_provider.dart';
import '../firestore_admin_service.dart';

class TrainScheduleAdminSection extends ConsumerWidget {
  const TrainScheduleAdminSection({super.key});

  Future<void> _edit(
    BuildContext context,
    WidgetRef ref, [
    TrainSchedule? schedule,
  ]) async {
    final stations = ref.read(firestoreAdminStationsProvider).asData?.value;
    if (stations == null) {
      _showMessage(context, context.l10n.adminScheduleWaitForStations);
      return;
    }
    final value = await showDialog<TrainSchedule>(
      context: context,
      animationStyle: AnimationStyle.noAnimation,
      builder: (_) =>
          _TrainScheduleDialog(schedule: schedule, stations: stations),
    );
    if (value == null || !context.mounted) return;
    try {
      final service = ref.read(trainScheduleServiceProvider);
      final changedBy = ref.read(adminAuthProvider.notifier).currentAdminLabel;
      if (schedule == null) {
        await service.create(value, changedBy: changedBy);
      } else {
        await service.update(value, changedBy: changedBy);
      }
      ref.invalidate(trainSchedulesProvider);
    } on Object catch (error, stackTrace) {
      debugPrint('Saving train schedule failed: $error\n$stackTrace');
      if (context.mounted) {
        _showMessage(context, context.l10n.adminScheduleSaveError);
      }
    }
  }

  Future<void> _delete(
    BuildContext context,
    WidgetRef ref,
    TrainSchedule schedule,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      animationStyle: AnimationStyle.noAnimation,
      builder: (dialogContext) => AlertDialog(
        title: Text(context.l10n.adminDeleteSchedule),
        content: Text(
          context.l10n.adminTrainDeleteRouteConfirm(schedule.trainNumber),
        ),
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
      await ref.read(trainScheduleServiceProvider).delete(schedule.id);
      ref.invalidate(trainSchedulesProvider);
    } on Object catch (error, stackTrace) {
      debugPrint('Deleting train schedule failed: $error\n$stackTrace');
      if (context.mounted) {
        _showMessage(context, context.l10n.adminScheduleDeleteError);
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final schedules = ref.watch(trainSchedulesProvider);
    final l10n = context.l10n;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 16,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.adminScheduleSectionTitle,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
                FilledButton.icon(
                  onPressed: () => _edit(context, ref),
                  icon: const Icon(Icons.add),
                  label: Text(l10n.adminScheduleAdd),
                ),
              ],
            ),
            Text(
              l10n.adminScheduleVerificationNotice,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            schedules.when(
              data: (items) => items.isEmpty
                  ? Text(l10n.adminScheduleEmpty)
                  : SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: DataTable(
                        columns: [
                          DataColumn(label: Text(l10n.adminTrainNumberColumn)),
                          DataColumn(label: Text(l10n.adminTrainRouteColumn)),
                          DataColumn(
                            label: Text(l10n.adminTrainDepartureColumn),
                          ),
                          DataColumn(label: Text(l10n.adminTrainArrivalColumn)),
                          DataColumn(label: Text(l10n.adminTrainClassColumn)),
                          DataColumn(label: Text(l10n.adminTrainFareColumn)),
                          DataColumn(label: Text(l10n.adminScheduleDays)),
                          DataColumn(label: Text(l10n.adminSource)),
                          DataColumn(label: Text(l10n.adminTrainActionsColumn)),
                        ],
                        rows: [
                          for (final schedule in items)
                            DataRow(
                              key: ValueKey('train-schedule-${schedule.id}'),
                              cells: [
                                DataCell(Text(schedule.trainNumber)),
                                DataCell(
                                  Text(
                                    '${schedule.originNameAr} → '
                                    '${schedule.destinationNameAr}',
                                  ),
                                ),
                                DataCell(Text(schedule.departureTime)),
                                DataCell(Text(schedule.arrivalTime)),
                                DataCell(Text(schedule.grade)),
                                DataCell(
                                  Text(
                                    '${schedule.priceEgp.toStringAsFixed(2)} ${l10n.currencyEgpShort}',
                                  ),
                                ),
                                DataCell(
                                  Text(
                                    schedule.serviceDays
                                        .map(
                                          (day) =>
                                              _localizedWeekday(context, day),
                                        )
                                        .join(l10n.listSeparator),
                                  ),
                                ),
                                DataCell(
                                  Text(
                                    schedule.sourceVerified
                                        ? l10n.stationOfficialSchedules
                                        : l10n.adminScheduleNotVerified,
                                  ),
                                ),
                                DataCell(
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      IconButton(
                                        tooltip: l10n.adminTrainEdit,
                                        onPressed: () =>
                                            _edit(context, ref, schedule),
                                        icon: const Icon(Icons.edit_outlined),
                                      ),
                                      IconButton(
                                        tooltip: l10n.deleteItem,
                                        onPressed: () =>
                                            _delete(context, ref, schedule),
                                        icon: const Icon(Icons.delete_outline),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                        ],
                      ),
                    ),
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, stackTrace) {
                debugPrint(
                  'Loading train schedules failed: $error\n$stackTrace',
                );
                return Text(l10n.adminScheduleLoadError);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showMessage(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }
}

class _TrainScheduleDialog extends StatefulWidget {
  const _TrainScheduleDialog({required this.schedule, required this.stations});

  final TrainSchedule? schedule;
  final List<AdminStationRecord> stations;

  @override
  State<_TrainScheduleDialog> createState() => _TrainScheduleDialogState();
}

class _TrainScheduleDialogState extends State<_TrainScheduleDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _number;
  late final TextEditingController _departure;
  late final TextEditingController _arrival;
  late final TextEditingController _grade;
  late final TextEditingController _price;
  late final TextEditingController _sourceUrl;
  late String? _originId;
  late String? _destinationId;
  late bool _verified;
  final Set<String> _days = {};
  static const _daysByCode = <String, String>{
    'sat': 'السبت',
    'sun': 'الأحد',
    'mon': 'الاثنين',
    'tue': 'الثلاثاء',
    'wed': 'الأربعاء',
    'thu': 'الخميس',
    'fri': 'الجمعة',
  };

  @override
  void initState() {
    super.initState();
    final schedule = widget.schedule;
    _number = TextEditingController(text: schedule?.trainNumber ?? '');
    _departure = TextEditingController(text: schedule?.departureTime ?? '');
    _arrival = TextEditingController(text: schedule?.arrivalTime ?? '');
    _grade = TextEditingController(text: schedule?.grade ?? '');
    _price = TextEditingController(text: schedule?.priceEgp.toString() ?? '');
    _sourceUrl = TextEditingController(text: schedule?.sourceUrl ?? '');
    _originId = schedule?.originStationId;
    _destinationId = schedule?.destinationStationId;
    _verified = schedule?.sourceVerified ?? false;
    _days.addAll(schedule?.serviceDays ?? const []);
  }

  @override
  void dispose() {
    _number.dispose();
    _departure.dispose();
    _arrival.dispose();
    _grade.dispose();
    _price.dispose();
    _sourceUrl.dispose();
    super.dispose();
  }

  List<AdminStationRecord> get _trainStations => widget.stations
      .where(
        (station) =>
            station.transportType == 'train' ||
            station.transportTypes?.contains('train') == true,
      )
      .toList(growable: false);

  String? _validateTime(String? value) =>
      RegExp(r'^(?:[01]\d|2[0-3]):[0-5]\d$').hasMatch(value?.trim() ?? '')
      ? null
      : context.l10n.adminTrainTimeValidation;

  String? _validateSource(String? value) {
    final uri = Uri.tryParse(value?.trim() ?? '');
    if (uri == null ||
        !uri.hasScheme ||
        !const {'http', 'https'}.contains(uri.scheme) ||
        uri.host.isEmpty) {
      return context.l10n.adminTrainSourceValidation;
    }
    if (_verified &&
        uri.host.toLowerCase() != 'enr.gov.eg' &&
        uri.host.toLowerCase() != 'www.enr.gov.eg') {
      return context.l10n.adminTrainSourceValidation;
    }
    return null;
  }

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (_days.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.adminScheduleDayRequired)),
      );
      return;
    }
    final origin = _trainStations
        .where((station) => station.id == _originId)
        .firstOrNull;
    final destination = _trainStations
        .where((station) => station.id == _destinationId)
        .firstOrNull;
    if (origin == null || destination == null || _days.isEmpty) return;
    Navigator.pop(
      context,
      TrainSchedule(
        id: widget.schedule?.id ?? '',
        trainNumber: _number.text.trim(),
        originStationId: origin.id,
        destinationStationId: destination.id,
        originNameAr: origin.name,
        destinationNameAr: destination.name,
        departureTime: _departure.text.trim(),
        arrivalTime: _arrival.text.trim(),
        grade: _grade.text.trim(),
        priceEgp: double.parse(_price.text.trim()),
        serviceDays: _days.toList(growable: false)..sort(),
        sourceUrl: _sourceUrl.text.trim(),
        sourceVerified: _verified,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final stations = _trainStations;
    return AlertDialog(
      title: Text(
        widget.schedule == null
            ? context.l10n.adminScheduleAdd
            : context.l10n.adminScheduleEdit,
      ),
      content: SizedBox(
        width: MediaQuery.sizeOf(context).width < 700 ? null : 600,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 12,
              children: [
                TextFormField(
                  controller: _number,
                  decoration: InputDecoration(
                    labelText: context.l10n.adminTrainNumberColumn,
                  ),
                  validator: (value) => value == null || value.trim().isEmpty
                      ? context.l10n.adminRequiredField
                      : null,
                ),
                DropdownButtonFormField<String>(
                  initialValue:
                      stations.any((station) => station.id == _originId)
                      ? _originId
                      : null,
                  isExpanded: true,
                  decoration: InputDecoration(
                    labelText: context.l10n.fromStation,
                  ),
                  items: [
                    for (final station in stations)
                      DropdownMenuItem(
                        value: station.id,
                        child: Text(
                          station.name,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                  ],
                  onChanged: (value) => setState(() => _originId = value),
                  validator: (value) => value == null
                      ? context.l10n.adminFareSelectStations
                      : null,
                ),
                DropdownButtonFormField<String>(
                  initialValue:
                      stations.any((station) => station.id == _destinationId)
                      ? _destinationId
                      : null,
                  isExpanded: true,
                  decoration: InputDecoration(
                    labelText: context.l10n.toStation,
                  ),
                  items: [
                    for (final station in stations)
                      DropdownMenuItem(
                        value: station.id,
                        child: Text(
                          station.name,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                  ],
                  onChanged: (value) => setState(() => _destinationId = value),
                  validator: (value) => value == null
                      ? context.l10n.adminFareSelectStations
                      : value == _originId
                      ? context.l10n.adminFareDifferentStations
                      : null,
                ),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _departure,
                        decoration: InputDecoration(
                          labelText: context.l10n.adminTrainDepartureTime,
                          hintText: 'HH:MM',
                        ),
                        validator: _validateTime,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: _arrival,
                        decoration: InputDecoration(
                          labelText: context.l10n.adminTrainArrivalTime,
                          hintText: 'HH:MM',
                        ),
                        validator: _validateTime,
                      ),
                    ),
                  ],
                ),
                TextFormField(
                  controller: _grade,
                  decoration: InputDecoration(
                    labelText: context.l10n.adminTrainClassLabel,
                  ),
                  validator: (value) => value == null || value.trim().isEmpty
                      ? context.l10n.adminRequiredField
                      : null,
                ),
                TextFormField(
                  controller: _price,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(
                      RegExp(r'^\d*\.?\d{0,2}'),
                    ),
                  ],
                  decoration: InputDecoration(
                    labelText: context.l10n.adminFarePriceLabel,
                  ),
                  validator: (value) {
                    final price = double.tryParse(value ?? '');
                    return price != null &&
                            price.isFinite &&
                            price >= 0 &&
                            price <= 10000
                        ? null
                        : context.l10n.adminSchedulePriceValidation;
                  },
                ),
                Text(context.l10n.adminScheduleDays),
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    for (final entry in _daysByCode.entries)
                      FilterChip(
                        chipAnimationStyle: MotionTokens.noAnimationChipStyle,
                        label: Text(_localizedWeekday(context, entry.key)),
                        selected: _days.contains(entry.key),
                        onSelected: (selected) => setState(() {
                          if (selected) {
                            _days.add(entry.key);
                          } else {
                            _days.remove(entry.key);
                          }
                        }),
                      ),
                  ],
                ),
                if (_days.isEmpty)
                  Text(
                    context.l10n.adminScheduleDayRequired,
                    style: const TextStyle(color: Colors.red),
                  ),
                TextFormField(
                  controller: _sourceUrl,
                  keyboardType: TextInputType.url,
                  decoration: InputDecoration(
                    labelText: context.l10n.adminTrainSourceUrl,
                  ),
                  validator: _validateSource,
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(context.l10n.adminTrainVerifiedViaEnr),
                  value: _verified,
                  onChanged: (value) => setState(() => _verified = value),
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
  }
}

String _localizedWeekday(BuildContext context, String dayCode) {
  final l10n = context.l10n;
  return switch (dayCode.toLowerCase()) {
    'sat' || 'السبت' => l10n.weekdaySaturday,
    'sun' || 'الأحد' => l10n.weekdaySunday,
    'mon' || 'الاثنين' => l10n.weekdayMonday,
    'tue' || 'الثلاثاء' => l10n.weekdayTuesday,
    'wed' || 'الأربعاء' => l10n.weekdayWednesday,
    'thu' || 'الخميس' => l10n.weekdayThursday,
    'fri' || 'الجمعة' => l10n.weekdayFriday,
    _ => dayCode,
  };
}
