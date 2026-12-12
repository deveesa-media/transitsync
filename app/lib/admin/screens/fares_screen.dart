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
import '../widgets/admin_page.dart';

class FaresScreen extends ConsumerWidget {
  const FaresScreen({super.key});

  Future<void> _editFare(
    BuildContext context,
    WidgetRef ref, [
    AdminFare? fare,
  ]) async {
    final values = await showDialog<_FareFormValue>(
      context: context,
      animationStyle: AnimationStyle.noAnimation,
      builder: (_) => _FareEditorDialog(fare: fare),
    );
    if (values == null || !context.mounted) return;
    final token = ref.read(adminAuthProvider.notifier).apiToken;
    if (token == null || token.isEmpty) return;
    try {
      final service = ref.read(adminDataServiceProvider);
      if (fare == null) {
        await service.createFare(token, values.toJson());
      } else {
        await service.updateFare(token, fare.id, values.toJson());
      }
      ref.invalidate(adminBackendFaresProvider);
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

  Future<void> _deleteFare(
    BuildContext context,
    WidgetRef ref,
    AdminFare fare,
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
    final token = ref.read(adminAuthProvider.notifier).apiToken;
    if (token == null || token.isEmpty) return;
    try {
      await ref.read(adminDataServiceProvider).deleteFare(token, fare.id);
      ref.invalidate(adminBackendFaresProvider);
    } on AdminDataException catch (error) {
      if (context.mounted) _showError(context, error);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final fares = ref.watch(adminBackendFaresProvider);
    final l10n = context.l10n;
    return AdminPage(
      title: l10n.adminFaresLabel,
      children: [
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: FilledButton.icon(
            key: const ValueKey<String>('admin_add_fare_band'),
            onPressed: () => _editFare(context, ref),
            icon: const Icon(Icons.add),
            label: Text(l10n.adminAddPrice),
          ),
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
                        DataColumn(label: Text(l10n.adminTransportMode)),
                        DataColumn(label: Text(l10n.adminMinStations)),
                        DataColumn(label: Text(l10n.adminMaxStations)),
                        DataColumn(label: Text(l10n.adminPrice)),
                        DataColumn(label: Text(l10n.adminSource)),
                        DataColumn(label: Text(l10n.adminEditPrice)),
                        DataColumn(label: Text(l10n.adminDeletePrice)),
                      ],
                      rows: [
                        for (final fare in items.where(
                          (fare) =>
                              transportModeLabel(fare.mode, l10n).isNotEmpty,
                        ))
                          DataRow(
                            key: ValueKey<String>('admin_fare_${fare.id}'),
                            cells: [
                              DataCell(
                                Text(transportModeLabel(fare.mode, l10n)),
                              ),
                              DataCell(Text('${fare.minStations}')),
                              DataCell(Text('${fare.maxStations}')),
                              DataCell(Text(fare.priceEgp.toStringAsFixed(0))),
                              DataCell(
                                ConstrainedBox(
                                  constraints: const BoxConstraints(
                                    maxWidth: 200,
                                  ),
                                  child: Text(
                                    fare.source,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ),
                              DataCell(
                                IconButton(
                                  key: ValueKey<String>(
                                    'admin_fare_edit_${fare.id}',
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
                                    'admin_fare_delete_${fare.id}',
                                  ),
                                  tooltip: l10n.adminDeletePrice,
                                  onPressed: () =>
                                      _deleteFare(context, ref, fare),
                                  icon: const Icon(Icons.delete_outline),
                                ),
                              ),
                            ],
                          ),
                      ],
                    ),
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

class _FareFormValue {
  const _FareFormValue({
    required this.mode,
    required this.minStations,
    required this.maxStations,
    required this.priceEgp,
    required this.source,
  });

  final String mode;
  final int minStations;
  final int maxStations;
  final double priceEgp;
  final String source;

  Map<String, Object> toJson() => {
    'mode': mode,
    'min_stations': minStations,
    'max_stations': maxStations,
    'price_egp': priceEgp,
    'source': source,
  };
}

class _FareEditorDialog extends StatefulWidget {
  const _FareEditorDialog({required this.fare});

  final AdminFare? fare;

  @override
  State<_FareEditorDialog> createState() => _FareEditorDialogState();
}

class _FareEditorDialogState extends State<_FareEditorDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _modeController;
  late final TextEditingController _minController;
  late final TextEditingController _maxController;
  late final TextEditingController _priceController;
  late final TextEditingController _sourceController;

  @override
  void initState() {
    super.initState();
    final fare = widget.fare;
    _modeController = TextEditingController(text: fare?.mode ?? '');
    _minController = TextEditingController(
      text: fare?.minStations.toString() ?? '',
    );
    _maxController = TextEditingController(
      text: fare?.maxStations.toString() ?? '',
    );
    _priceController = TextEditingController(
      text: fare?.priceEgp.toStringAsFixed(0) ?? '',
    );
    _sourceController = TextEditingController(text: fare?.source ?? '');
  }

  @override
  void dispose() {
    _modeController.dispose();
    _minController.dispose();
    _maxController.dispose();
    _priceController.dispose();
    _sourceController.dispose();
    super.dispose();
  }

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final min = int.parse(_minController.text.trim());
    final max = int.parse(_maxController.text.trim());
    final price = double.parse(_priceController.text.trim());
    Navigator.pop(
      context,
      _FareFormValue(
        mode: _modeController.text.trim(),
        minStations: min,
        maxStations: max,
        priceEgp: price,
        source: _sourceController.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AlertDialog(
      title: Text(
        widget.fare == null ? l10n.adminAddPrice : l10n.adminEditPrice,
      ),
      content: SizedBox(
        width: 440,
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              spacing: AppSpacing.sm,
              children: [
                TextFormField(
                  key: const ValueKey<String>('admin_fare_mode'),
                  controller: _modeController,
                  decoration: InputDecoration(
                    labelText: l10n.adminTransportMode,
                  ),
                  validator: _required,
                ),
                TextFormField(
                  key: const ValueKey<String>('admin_fare_min_stations'),
                  controller: _minController,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: InputDecoration(labelText: l10n.adminMinStations),
                  validator: _positiveInteger,
                ),
                TextFormField(
                  key: const ValueKey<String>('admin_fare_max_stations'),
                  controller: _maxController,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: InputDecoration(labelText: l10n.adminMaxStations),
                  validator: (value) {
                    final error = _positiveInteger(value);
                    if (error != null) return error;
                    final min = int.tryParse(_minController.text);
                    final max = int.tryParse(value!);
                    return min != null && max! >= min
                        ? null
                        : l10n.adminFareInvalid;
                  },
                ),
                TextFormField(
                  key: const ValueKey<String>('admin_fare_price'),
                  controller: _priceController,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                  ],
                  decoration: InputDecoration(labelText: l10n.adminPrice),
                  validator: (value) {
                    final price = double.tryParse(value ?? '');
                    return price != null && price.isFinite && price >= 0
                        ? null
                        : l10n.adminFareInvalid;
                  },
                ),
                TextFormField(
                  key: const ValueKey<String>('admin_fare_source'),
                  controller: _sourceController,
                  decoration: InputDecoration(labelText: l10n.adminSource),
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
          key: const ValueKey<String>('admin_fare_save'),
          onPressed: _save,
          child: Text(l10n.trustedContactsSave),
        ),
      ],
    );
  }

  String? _required(String? value) => value == null || value.trim().isEmpty
      ? context.l10n.adminRequiredField
      : null;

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
