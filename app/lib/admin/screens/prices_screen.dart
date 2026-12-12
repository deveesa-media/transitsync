import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/data/egypt_governorates.dart';
import '../../core/data/firestore_transit_service.dart';
import '../../core/models/governorate.dart';
import '../../core/providers/firestore_fares_provider.dart';
import '../../core/providers/transit_data_provider.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/utils/context_extensions.dart';
import '../../core/widgets/bordered_card.dart';
import '../../core/widgets/mode_ui.dart';
import '../auth_provider.dart';
import '../widgets/admin_page.dart';

class PricesScreen extends ConsumerWidget {
  const PricesScreen({super.key});

  Future<void> _saveInlineFarePrice(
    BuildContext context,
    WidgetRef ref,
    TransitFare fare,
    double price,
  ) async {
    try {
      await ref
          .read(firestoreTransitServiceProvider)
          .saveFare(
            id: fare.id,
            fromGovernorateId: fare.fromGovernorateId,
            toGovernorateId: fare.toGovernorateId,
            fromNameAr: fare.fromNameAr,
            toNameAr: fare.toNameAr,
            mode: fare.mode,
            grade: fare.grade,
            price: price,
            fareDate: fare.fareDate ?? DateTime.now(),
            sourceUrl: fare.sourceUrl,
            changedBy: ref.read(adminAuthProvider.notifier).currentAdminLabel,
          );
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.adminPriceUpdatedLive)),
        );
      }
    } on FirebaseException catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.adminCouldNotLoadStationData)),
        );
      }
    } on FormatException catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(context.l10n.adminFareInvalid)));
      }
    }
  }

  Future<void> _editFare(
    BuildContext context,
    WidgetRef ref, [
    TransitFare? fare,
  ]) async {
    final saved = await showDialog<bool>(
      context: context,
      animationStyle: AnimationStyle.noAnimation,
      builder: (dialogContext) => _FareEditorDialog(
        fare: fare,
        onSave: (values) async {
          await ref
              .read(firestoreTransitServiceProvider)
              .saveFare(
                id: fare?.id,
                fromGovernorateId: values.from.id,
                toGovernorateId: values.to.id,
                fromNameAr: values.from.name.of('ar'),
                toNameAr: values.to.name.of('ar'),
                mode: values.mode,
                grade: values.grade,
                price: values.price,
                fareDate: values.fareDate,
                sourceUrl: values.sourceUrl,
                changedBy: ref
                    .read(adminAuthProvider.notifier)
                    .currentAdminLabel,
              );
        },
      ),
    );
    if (saved == true && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.adminPriceUpdatedLive)),
      );
    }
  }

  Future<void> _deleteFare(
    BuildContext context,
    WidgetRef ref,
    TransitFare fare,
  ) async {
    final l10n = context.l10n;
    final confirmed = await showDialog<bool>(
      context: context,
      animationStyle: AnimationStyle.noAnimation,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.adminDeletePrice),
        content: Text(l10n.adminDeletePriceConfirm),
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
    try {
      await ref
          .read(firestoreTransitServiceProvider)
          .deleteFare(
            id: fare.id,
            changedBy: ref.read(adminAuthProvider.notifier).currentAdminLabel,
          );
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.adminPriceUpdatedLive)),
        );
      }
    } on FirebaseException catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.adminCouldNotLoadStationData)),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final fares = ref.watch(adminFaresProvider);
    final isDemoMode = ref.watch(adminDemoModeProvider);
    final l10n = context.l10n;
    return AdminPage(
      title: l10n.adminPricesTitle,
      children: [
        if (!isDemoMode)
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              FilledButton.icon(
                key: const ValueKey<String>('admin_add_price'),
                onPressed: () => _editFare(context, ref),
                icon: const Icon(Icons.add),
                label: Text(l10n.adminAddPrice),
              ),
              FilledButton.tonalIcon(
                key: const ValueKey<String>('admin_add_station_fare'),
                onPressed: () => context.push('/fares/add'),
                icon: const Icon(Icons.train_outlined),
                label: Text(context.l10n.adminAddPrice),
              ),
            ],
          ),
        fares.when(
          data: (items) => items.isEmpty
              ? Text(l10n.adminNoPrices)
              : BorderedCard(
                  margin: EdgeInsets.zero,
                  padding: EdgeInsets.zero,
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: DataTable(
                      columns: [
                        DataColumn(label: Text(l10n.adminFrom)),
                        DataColumn(label: Text(l10n.adminTo)),
                        DataColumn(label: Text(l10n.adminTransportMode)),
                        DataColumn(label: Text(l10n.adminGrade)),
                        DataColumn(label: Text(l10n.adminPrice)),
                        DataColumn(label: Text(l10n.adminFareDate)),
                        if (!isDemoMode) ...[
                          DataColumn(label: Text(l10n.adminEditStation)),
                          DataColumn(label: Text(l10n.adminDeletePrice)),
                        ],
                      ],
                      rows: [
                        for (final fare in items.where(
                          (fare) =>
                              transportModeLabel(fare.mode, l10n).isNotEmpty,
                        ))
                          DataRow(
                            key: ValueKey<String>('admin_price_${fare.id}'),
                            cells: [
                              DataCell(
                                Text(
                                  _fareGovernorateName(
                                    context,
                                    fare.fromGovernorateId,
                                  ),
                                ),
                              ),
                              DataCell(
                                Text(
                                  _fareGovernorateName(
                                    context,
                                    fare.toGovernorateId,
                                  ),
                                ),
                              ),
                              DataCell(
                                Text(transportModeLabel(fare.mode, l10n)),
                              ),
                              DataCell(Text(fare.grade)),
                              DataCell(
                                isDemoMode
                                    ? Text(fare.price.toStringAsFixed(2))
                                    : _InlineFarePriceCell(
                                        key: ValueKey<String>(
                                          'admin_price_inline_${fare.id}',
                                        ),
                                        fare: fare,
                                        onSave: (price) => _saveInlineFarePrice(
                                          context,
                                          ref,
                                          fare,
                                          price,
                                        ),
                                      ),
                              ),
                              DataCell(
                                Text(
                                  fare.fareDate == null
                                      ? '-'
                                      : MaterialLocalizations.of(context)
                                            .formatMediumDate(
                                              fare.fareDate!.toLocal(),
                                            ),
                                ),
                              ),
                              if (!isDemoMode) ...[
                                DataCell(
                                  IconButton(
                                    key: ValueKey<String>(
                                      'admin_price_edit_${fare.id}',
                                    ),
                                    tooltip: l10n.adminEditPrice,
                                    onPressed: () =>
                                        _editFare(context, ref, fare),
                                    icon: const Icon(Icons.edit_outlined),
                                  ),
                                ),
                                DataCell(
                                  IconButton(
                                    key: ValueKey<String>(
                                      'admin_price_delete_${fare.id}',
                                    ),
                                    tooltip: l10n.adminDeletePrice,
                                    onPressed: () =>
                                        _deleteFare(context, ref, fare),
                                    icon: const Icon(Icons.delete_outline),
                                  ),
                                ),
                              ],
                            ],
                          ),
                      ],
                    ),
                  ),
                ),
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, stackTrace) {
            return Text(l10n.adminCouldNotLoadStationData);
          },
        ),
      ],
    );
  }
}

class _InlineFarePriceCell extends StatefulWidget {
  const _InlineFarePriceCell({
    super.key,
    required this.fare,
    required this.onSave,
  });

  final TransitFare fare;
  final Future<void> Function(double price) onSave;

  @override
  State<_InlineFarePriceCell> createState() => _InlineFarePriceCellState();
}

class _InlineFarePriceCellState extends State<_InlineFarePriceCell> {
  late final TextEditingController _controller;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(
      text: widget.fare.price.toStringAsFixed(2),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final price = double.tryParse(_controller.text.trim());
    if (_saving) return;
    if (price == null || !price.isFinite || price <= 0) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(context.l10n.adminFareInvalid)));
      return;
    }
    setState(() => _saving = true);
    try {
      await widget.onSave(price);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 140,
    child: Row(
      children: [
        Expanded(
          child: TextField(
            key: ValueKey<String>('admin_price_amount_${widget.fare.id}'),
            controller: _controller,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
            ],
            decoration: const InputDecoration(
              isDense: true,
              contentPadding: EdgeInsets.symmetric(
                horizontal: 10,
                vertical: 10,
              ),
            ),
          ),
        ),
        IconButton(
          key: ValueKey<String>('admin_price_save_${widget.fare.id}'),
          tooltip: context.l10n.trustedContactsSave,
          onPressed: _saving ? null : _save,
          icon: _saving
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.check_circle_outline),
        ),
      ],
    ),
  );
}

class _FareValues {
  const _FareValues({
    required this.from,
    required this.to,
    required this.mode,
    required this.grade,
    required this.price,
    required this.fareDate,
    required this.sourceUrl,
  });

  final Governorate from;
  final Governorate to;
  final String mode;
  final String grade;
  final double price;
  final DateTime fareDate;
  final String sourceUrl;
}

class _FareEditorDialog extends StatefulWidget {
  const _FareEditorDialog({required this.fare, required this.onSave});

  final TransitFare? fare;
  final Future<void> Function(_FareValues values) onSave;

  @override
  State<_FareEditorDialog> createState() => _FareEditorDialogState();
}

class _FareEditorDialogState extends State<_FareEditorDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _gradeController;
  late final TextEditingController _priceController;
  late final TextEditingController _sourceController;
  String? _fromId;
  String? _toId;
  String? _mode;
  DateTime? _fareDate;
  bool _confirmCurrentOfficialPrice = false;
  bool _saving = false;
  String? _saveError;

  @override
  void initState() {
    super.initState();
    final fare = widget.fare;
    _gradeController = TextEditingController(text: fare?.grade ?? '');
    _priceController = TextEditingController(
      text: fare?.price.toString() ?? '',
    );
    _sourceController = TextEditingController(text: fare?.sourceUrl ?? '');
    _fromId = fare?.fromGovernorateId;
    _toId = fare?.toGovernorateId;
    _mode = fare?.mode;
    _fareDate = fare?.fareDate ?? DateTime.now();
    _confirmCurrentOfficialPrice = fare != null;
  }

  @override
  void dispose() {
    _gradeController.dispose();
    _priceController.dispose();
    _sourceController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving || !(_formKey.currentState?.validate() ?? false)) return;
    final from = egyptGovernorates
        .where((governorate) => governorate.id == _fromId)
        .firstOrNull;
    final to = egyptGovernorates
        .where((governorate) => governorate.id == _toId)
        .firstOrNull;
    final mode = _mode;
    final fareDate = _fareDate;
    final price = double.tryParse(_priceController.text.trim());
    final sourceUrl = _sourceController.text.trim();
    final sourceUri = Uri.tryParse(sourceUrl);
    if (from == null ||
        to == null ||
        from.id == to.id ||
        mode == null ||
        fareDate == null ||
        price == null ||
        !price.isFinite ||
        price <= 0 ||
        !_confirmCurrentOfficialPrice ||
        sourceUri == null ||
        sourceUri.scheme != 'https' ||
        sourceUri.host.isEmpty) {
      setState(() => _saveError = context.l10n.adminFareInvalid);
      return;
    }
    setState(() {
      _saving = true;
      _saveError = null;
    });
    try {
      await widget.onSave(
        _FareValues(
          from: from,
          to: to,
          mode: mode,
          grade: _gradeController.text.trim(),
          price: price,
          fareDate: fareDate,
          sourceUrl: sourceUrl,
        ),
      );
      if (mounted) Navigator.pop(context, true);
    } on FirebaseException catch (_) {
      if (mounted) {
        setState(() {
          _saving = false;
          _saveError = context.l10n.adminCouldNotLoadStationData;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final fromValue =
        _fromId != null && egyptGovernorates.any((item) => item.id == _fromId)
        ? _fromId
        : null;
    final toValue =
        _toId != null && egyptGovernorates.any((item) => item.id == _toId)
        ? _toId
        : null;
    final modeValues = _fareModes(l10n);
    final modeValue = modeValues.any((item) => item.$1 == _mode) ? _mode : null;
    return AlertDialog(
      title: Text(
        widget.fare == null ? l10n.adminAddPrice : l10n.adminEditPrice,
      ),
      content: SizedBox(
        width: MediaQuery.sizeOf(context).width < 700 ? null : 600,
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpacing.sm,
              children: [
                DropdownButtonFormField<String>(
                  key: const ValueKey<String>('admin_price_from'),
                  initialValue: fromValue,
                  isExpanded: true,
                  decoration: InputDecoration(labelText: l10n.adminFrom),
                  items: [
                    for (final governorate in egyptGovernorates)
                      DropdownMenuItem(
                        value: governorate.id,
                        child: Text(
                          governorate.name.of(context.langCode),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                  ],
                  validator: (value) => value == null
                      ? l10n.adminSelectGovernorate
                      : value == _toId
                      ? l10n.adminFareSameGovernorate
                      : null,
                  onChanged: (value) => setState(() => _fromId = value),
                ),
                DropdownButtonFormField<String>(
                  key: const ValueKey<String>('admin_price_to'),
                  initialValue: toValue,
                  isExpanded: true,
                  decoration: InputDecoration(labelText: l10n.adminTo),
                  items: [
                    for (final governorate in egyptGovernorates)
                      DropdownMenuItem(
                        value: governorate.id,
                        child: Text(
                          governorate.name.of(context.langCode),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                  ],
                  validator: (value) => value == null
                      ? l10n.adminSelectGovernorate
                      : value == _fromId
                      ? l10n.adminFareSameGovernorate
                      : null,
                  onChanged: (value) => setState(() => _toId = value),
                ),
                DropdownButtonFormField<String>(
                  key: const ValueKey<String>('admin_price_mode'),
                  initialValue: modeValue,
                  isExpanded: true,
                  decoration: InputDecoration(
                    labelText: l10n.adminTransportMode,
                  ),
                  items: [
                    for (final item in modeValues)
                      DropdownMenuItem(value: item.$1, child: Text(item.$2)),
                  ],
                  validator: (value) =>
                      value == null ? l10n.adminRequiredField : null,
                  onChanged: (value) => setState(() => _mode = value),
                ),
                TextFormField(
                  key: const ValueKey<String>('admin_price_grade'),
                  controller: _gradeController,
                  decoration: InputDecoration(labelText: l10n.adminGrade),
                  validator: _required,
                ),
                TextFormField(
                  key: const ValueKey<String>('admin_price_amount'),
                  controller: _priceController,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                  ],
                  decoration: InputDecoration(labelText: l10n.adminPrice),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return l10n.adminRequiredField;
                    }
                    final amount = double.tryParse(value);
                    return amount == null || !amount.isFinite || amount <= 0
                        ? l10n.adminFareInvalid
                        : null;
                  },
                ),
                OutlinedButton.icon(
                  key: const ValueKey<String>('admin_price_date'),
                  onPressed: _saving ? null : _selectDate,
                  icon: const Icon(Icons.calendar_today_outlined),
                  label: Text(
                    _fareDate == null
                        ? l10n.adminFareDate
                        : '${l10n.adminFareDate}: '
                              '${MaterialLocalizations.of(context).formatMediumDate(_fareDate!.toLocal())}',
                  ),
                ),
                TextFormField(
                  key: const ValueKey<String>('admin_price_source'),
                  controller: _sourceController,
                  keyboardType: TextInputType.url,
                  decoration: InputDecoration(labelText: l10n.adminPriceSource),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return l10n.adminRequiredField;
                    }
                    final uri = Uri.tryParse(value.trim());
                    return uri == null ||
                            uri.scheme != 'https' ||
                            uri.host.isEmpty
                        ? l10n.adminFareInvalid
                        : null;
                  },
                ),
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  value: _confirmCurrentOfficialPrice,
                  controlAffinity: ListTileControlAffinity.leading,
                  title: Text(l10n.adminConfirmCurrentOfficialPrice),
                  onChanged: _saving
                      ? null
                      : (value) => setState(
                          () => _confirmCurrentOfficialPrice = value ?? false,
                        ),
                ),
                if (_fareDate == null)
                  Text(
                    l10n.adminRequiredField,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                if (_saveError != null)
                  Text(
                    _saveError!,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.pop(context, false),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          key: const ValueKey<String>('admin_price_save'),
          onPressed: _saving ? null : _save,
          child: _saving
              ? const CircularProgressIndicator()
              : Text(l10n.trustedContactsSave),
        ),
      ],
    );
  }

  String? _required(String? value) => value == null || value.trim().isEmpty
      ? context.l10n.adminRequiredField
      : null;

  Future<void> _selectDate() async {
    final now = DateTime.now();
    final selected = await showDialog<DateTime>(
      context: context,
      animationStyle: AnimationStyle.noAnimation,
      builder: (context) => DatePickerDialog(
        initialDate: _fareDate ?? now,
        firstDate: DateTime(2000),
        lastDate: DateTime(now.year + 1),
      ),
    );
    if (selected != null && mounted) setState(() => _fareDate = selected);
  }
}

List<(String, String)> _fareModes(AppLocalizations l10n) => [
  ('metro', l10n.modeMetro),
  ('train', l10n.modeTrain),
  ('monorail', l10n.modeMonorail),
  ('electric_train', l10n.modeElectricTrain),
  ('brt', l10n.modeBrt),
];

String _fareGovernorateName(BuildContext context, String governorateId) =>
    egyptGovernorates
        .where((governorate) => governorate.id == governorateId)
        .firstOrNull
        ?.name
        .of(context.langCode) ??
    '';
