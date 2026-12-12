import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_spacing.dart';
import '../../core/utils/context_extensions.dart';
import '../../core/widgets/bordered_card.dart';
import '../../core/widgets/mode_ui.dart';
import '../admin_data_error.dart';
import '../admin_data_provider.dart';
import '../admin_data_service.dart';
import '../auth_provider.dart';
import '../widgets/admin_data_table.dart';
import '../widgets/admin_page.dart';
import '../widgets/train_schedule_admin_section.dart';

class SchedulesScreen extends ConsumerWidget {
  const SchedulesScreen({super.key});

  Future<void> _editSchedule(
    BuildContext context,
    WidgetRef ref, [
    AdminSchedule? schedule,
  ]) async {
    final values = await showDialog<_ScheduleFormValue>(
      context: context,
      animationStyle: AnimationStyle.noAnimation,
      builder: (_) => _ScheduleEditorDialog(schedule: schedule),
    );
    if (values == null || !context.mounted) return;
    final token = ref.read(adminAuthProvider.notifier).apiToken;
    if (token == null || token.isEmpty) return;
    try {
      final service = ref.read(adminDataServiceProvider);
      if (schedule == null) {
        await service.createSchedule(token, values.toJson());
      } else {
        await service.updateSchedule(token, schedule.id, values.toJson());
      }
      ref.invalidate(adminBackendSchedulesProvider);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.adminPriceUpdatedLive)),
        );
      }
    } on AdminDataException catch (error) {
      if (context.mounted) _showError(context, error);
    } on FormatException catch (error) {
      if (context.mounted) _showError(context, error);
    }
  }

  Future<void> _deleteSchedule(
    BuildContext context,
    WidgetRef ref,
    AdminSchedule schedule,
  ) async {
    final l10n = context.l10n;
    final confirmed = await showDialog<bool>(
      context: context,
      animationStyle: AnimationStyle.noAnimation,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.adminDeleteSchedule),
        content: Text(l10n.adminDeleteScheduleConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(l10n.trustedContactsDelete),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    final token = ref.read(adminAuthProvider.notifier).apiToken;
    if (token == null || token.isEmpty) return;
    try {
      await ref
          .read(adminDataServiceProvider)
          .deleteSchedule(token, schedule.id);
      ref.invalidate(adminBackendSchedulesProvider);
    } on AdminDataException catch (error) {
      if (context.mounted) _showError(context, error);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final schedules = ref.watch(adminBackendSchedulesProvider);
    final l10n = context.l10n;
    return AdminPage(
      title: '${l10n.adminNavTrips} · ${l10n.adminSchedulesLabel}',
      children: [
        const TrainScheduleAdminSection(),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: FilledButton.icon(
            key: const ValueKey<String>('admin_add_schedule'),
            onPressed: () => _editSchedule(context, ref),
            icon: const Icon(Icons.add),
            label: Text(l10n.adminAddSchedule),
          ),
        ),
        schedules.when(
          data: (items) => items.isEmpty
              ? Text(l10n.adminNoSchedules)
              : BorderedCard(
                  margin: EdgeInsets.zero,
                  padding: EdgeInsets.zero,
                  child: AdminDataTable(
                    height: 520,
                    minWidth: 1200,
                    columns: [
                      DataColumn(label: Text(l10n.adminTransportMode)),
                      DataColumn(label: Text(l10n.adminLineLabel)),
                      DataColumn(label: Text(l10n.adminFirstTrip)),
                      DataColumn(label: Text(l10n.adminLastTrip)),
                      DataColumn(label: Text(l10n.adminPeakFrequency)),
                      DataColumn(label: Text(l10n.adminOffpeakFrequency)),
                      DataColumn(label: Text(l10n.adminNotes)),
                      DataColumn(label: Text(l10n.adminEditSchedule)),
                      DataColumn(label: Text(l10n.adminDeleteSchedule)),
                    ],
                    rows: [
                      for (final schedule in items.where(
                        (schedule) =>
                            transportModeLabel(schedule.mode, l10n).isNotEmpty,
                      ))
                        DataRow(
                          key: ValueKey<String>(
                            'admin_schedule_${schedule.id}',
                          ),
                          cells: [
                            DataCell(
                              Text(transportModeLabel(schedule.mode, l10n)),
                            ),
                            DataCell(Text(schedule.line)),
                            DataCell(Text(schedule.firstTrip)),
                            DataCell(Text(schedule.lastTrip)),
                            DataCell(Text('${schedule.frequencyPeakMin}')),
                            DataCell(Text('${schedule.frequencyOffpeakMin}')),
                            DataCell(
                              ConstrainedBox(
                                constraints: const BoxConstraints(
                                  maxWidth: 240,
                                ),
                                child: Text(
                                  schedule.notes,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ),
                            DataCell(
                              IconButton(
                                key: ValueKey<String>(
                                  'admin_schedule_edit_${schedule.id}',
                                ),
                                tooltip: l10n.adminEditSchedule,
                                onPressed: () =>
                                    _editSchedule(context, ref, schedule),
                                icon: const Icon(Icons.edit_outlined),
                              ),
                            ),
                            DataCell(
                              IconButton(
                                key: ValueKey<String>(
                                  'admin_schedule_delete_${schedule.id}',
                                ),
                                tooltip: l10n.adminDeleteSchedule,
                                onPressed: () =>
                                    _deleteSchedule(context, ref, schedule),
                                icon: const Icon(Icons.delete_outline),
                              ),
                            ),
                          ],
                        ),
                    ],
                  ),
                ),
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, stackTrace) {
            return Text(adminDataErrorMessage(context, error));
          },
        ),
      ],
    );
  }
}

class _ScheduleFormValue {
  const _ScheduleFormValue({
    required this.mode,
    required this.line,
    required this.firstTrip,
    required this.lastTrip,
    required this.peakFrequency,
    required this.offpeakFrequency,
    required this.notes,
  });

  final String mode;
  final String line;
  final String firstTrip;
  final String lastTrip;
  final int peakFrequency;
  final int offpeakFrequency;
  final String notes;

  Map<String, Object> toJson() => {
    'mode': mode,
    'line': line,
    'first_trip': firstTrip,
    'last_trip': lastTrip,
    'frequency_peak_min': peakFrequency,
    'frequency_offpeak_min': offpeakFrequency,
    'notes': notes,
  };
}

class _ScheduleEditorDialog extends StatefulWidget {
  const _ScheduleEditorDialog({required this.schedule});

  final AdminSchedule? schedule;

  @override
  State<_ScheduleEditorDialog> createState() => _ScheduleEditorDialogState();
}

class _ScheduleEditorDialogState extends State<_ScheduleEditorDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _modeController;
  late final TextEditingController _lineController;
  late final TextEditingController _firstTripController;
  late final TextEditingController _lastTripController;
  late final TextEditingController _peakController;
  late final TextEditingController _offpeakController;
  late final TextEditingController _notesController;

  @override
  void initState() {
    super.initState();
    final schedule = widget.schedule;
    _modeController = TextEditingController(text: schedule?.mode ?? '');
    _lineController = TextEditingController(text: schedule?.line ?? '');
    _firstTripController = TextEditingController(
      text: schedule?.firstTrip ?? '',
    );
    _lastTripController = TextEditingController(text: schedule?.lastTrip ?? '');
    _peakController = TextEditingController(
      text: schedule?.frequencyPeakMin.toString() ?? '',
    );
    _offpeakController = TextEditingController(
      text: schedule?.frequencyOffpeakMin.toString() ?? '',
    );
    _notesController = TextEditingController(text: schedule?.notes ?? '');
  }

  @override
  void dispose() {
    _modeController.dispose();
    _lineController.dispose();
    _firstTripController.dispose();
    _lastTripController.dispose();
    _peakController.dispose();
    _offpeakController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    Navigator.pop(
      context,
      _ScheduleFormValue(
        mode: _modeController.text.trim(),
        line: _lineController.text.trim(),
        firstTrip: _firstTripController.text.trim(),
        lastTrip: _lastTripController.text.trim(),
        peakFrequency: int.parse(_peakController.text.trim()),
        offpeakFrequency: int.parse(_offpeakController.text.trim()),
        notes: _notesController.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AlertDialog(
      title: Text(
        widget.schedule == null
            ? l10n.adminAddSchedule
            : l10n.adminEditSchedule,
      ),
      content: SizedBox(
        width: MediaQuery.sizeOf(context).width < 700 ? null : 600,
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              spacing: AppSpacing.sm,
              children: [
                TextFormField(
                  key: const ValueKey<String>('admin_schedule_mode'),
                  controller: _modeController,
                  decoration: InputDecoration(
                    labelText: l10n.adminTransportMode,
                  ),
                  validator: _required,
                ),
                TextFormField(
                  key: const ValueKey<String>('admin_schedule_line'),
                  controller: _lineController,
                  decoration: InputDecoration(labelText: l10n.adminLineLabel),
                  validator: _required,
                ),
                TextFormField(
                  key: const ValueKey<String>('admin_schedule_first_trip'),
                  controller: _firstTripController,
                  decoration: InputDecoration(
                    labelText: l10n.adminFirstTrip,
                    hintText: l10n.adminUrbanTimeFormat,
                  ),
                  validator: _time,
                ),
                TextFormField(
                  key: const ValueKey<String>('admin_schedule_last_trip'),
                  controller: _lastTripController,
                  decoration: InputDecoration(
                    labelText: l10n.adminLastTrip,
                    hintText: l10n.adminUrbanTimeFormat,
                  ),
                  validator: _time,
                ),
                TextFormField(
                  key: const ValueKey<String>('admin_schedule_peak'),
                  controller: _peakController,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: InputDecoration(
                    labelText: l10n.adminPeakFrequency,
                  ),
                  validator: _positiveInteger,
                ),
                TextFormField(
                  key: const ValueKey<String>('admin_schedule_offpeak'),
                  controller: _offpeakController,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: InputDecoration(
                    labelText: l10n.adminOffpeakFrequency,
                  ),
                  validator: _positiveInteger,
                ),
                TextFormField(
                  key: const ValueKey<String>('admin_schedule_notes'),
                  controller: _notesController,
                  decoration: InputDecoration(labelText: l10n.adminNotes),
                  minLines: 2,
                  maxLines: 3,
                  validator: _required,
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
          key: const ValueKey<String>('admin_schedule_save'),
          onPressed: _save,
          child: Text(l10n.trustedContactsSave),
        ),
      ],
    );
  }

  String? _required(String? value) => value == null || value.trim().isEmpty
      ? context.l10n.adminRequiredField
      : null;

  String? _time(String? value) {
    final time = value?.trim() ?? '';
    return RegExp(r'^(?:[01]\d|2[0-3]):[0-5]\d$').hasMatch(time)
        ? null
        : context.l10n.adminFareInvalid;
  }

  String? _positiveInteger(String? value) {
    final number = int.tryParse(value ?? '');
    return number != null && number > 0 ? null : context.l10n.adminFareInvalid;
  }
}

void _showError(BuildContext context, Object error) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text(adminDataErrorMessage(context, error))),
  );
}
