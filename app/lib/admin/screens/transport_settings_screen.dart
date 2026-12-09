import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/models/transport_mode_settings.dart';
import '../../core/models/transit_data.dart';
import '../../core/providers/transport_mode_settings_provider.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/utils/context_extensions.dart';
import '../../core/widgets/bordered_card.dart';
import '../auth_provider.dart';
import '../widgets/admin_page.dart';

const _editableTransportModes = [
  TransportType.train,
  TransportType.metro,
  TransportType.brt,
  TransportType.monorail,
  TransportType.lrt,
  TransportType.cta,
];

class TransportSettingsScreen extends ConsumerWidget {
  const TransportSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(transportModeSettingsProvider);
    final l10n = context.l10n;
    return AdminPage(
      title: l10n.adminTransportSettingsTitle,
      children: [
        Text(l10n.adminTransportSettingsDescription),
        settings.when(
          data: (items) {
            final byMode = {for (final item in items) item.transportType: item};
            return Column(
              spacing: AppSpacing.md,
              children: [
                for (final mode in _editableTransportModes)
                  _TransportSettingsEditor(
                    key: ValueKey<String>('transport-settings-${mode.json}'),
                    settings:
                        byMode[mode] ??
                        TransportModeSettings(transportType: mode),
                  ),
              ],
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, stackTrace) {
            debugPrint(
              'Loading transport settings failed: $error\n$stackTrace',
            );
            return Text(l10n.adminCouldNotLoadStationData);
          },
        ),
      ],
    );
  }
}

class _TransportSettingsEditor extends ConsumerStatefulWidget {
  const _TransportSettingsEditor({super.key, required this.settings});

  final TransportModeSettings settings;

  @override
  ConsumerState<_TransportSettingsEditor> createState() =>
      _TransportSettingsEditorState();
}

class _TransportSettingsEditorState
    extends ConsumerState<_TransportSettingsEditor> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _priceController;
  late final TextEditingController _firstTripController;
  late final TextEditingController _lastTripController;
  late final TextEditingController _peakFrequencyController;
  late final TextEditingController _offpeakFrequencyController;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _priceController = TextEditingController();
    _firstTripController = TextEditingController();
    _lastTripController = TextEditingController();
    _peakFrequencyController = TextEditingController();
    _offpeakFrequencyController = TextEditingController();
    _loadSettings(widget.settings);
  }

  @override
  void didUpdateWidget(covariant _TransportSettingsEditor oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.settings.lastUpdated != widget.settings.lastUpdated) {
      _loadSettings(widget.settings);
    }
  }

  @override
  void dispose() {
    _priceController.dispose();
    _firstTripController.dispose();
    _lastTripController.dispose();
    _peakFrequencyController.dispose();
    _offpeakFrequencyController.dispose();
    super.dispose();
  }

  void _loadSettings(TransportModeSettings settings) {
    _priceController.text = _priceText(settings.priceEgp);
    _firstTripController.text = settings.firstTrip ?? '';
    _lastTripController.text = settings.lastTrip ?? '';
    _peakFrequencyController.text = settings.frequencyPeakMin?.toString() ?? '';
    _offpeakFrequencyController.text =
        settings.frequencyOffpeakMin?.toString() ?? '';
  }

  Future<void> _save() async {
    if (_saving || !(_formKey.currentState?.validate() ?? false)) return;
    final priceText = _priceController.text.trim();
    final price = priceText.isEmpty ? null : double.tryParse(priceText);
    if (priceText.isNotEmpty &&
        (price == null || !price.isFinite || price < 0)) {
      return;
    }
    setState(() => _saving = true);
    try {
      final updatedCount = await ref
          .read(transportModeSettingsSourceProvider)
          .saveSettings(
            TransportModeSettings(
              transportType: widget.settings.transportType,
              priceEgp: price,
              firstTrip: _optionalText(_firstTripController),
              lastTrip: _optionalText(_lastTripController),
              frequencyPeakMin: _optionalInt(_peakFrequencyController),
              frequencyOffpeakMin: _optionalInt(_offpeakFrequencyController),
              fareBands: widget.settings.fareBands,
              lastUpdated: DateTime.now(),
            ),
            changedBy: ref.read(adminAuthProvider.notifier).currentAdminLabel,
          );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              context.l10n.adminTransportSettingsSaved(
                context.localizeDigits('$updatedCount'),
              ),
            ),
          ),
        );
      }
    } on FirebaseException catch (error, stackTrace) {
      debugPrint('Saving transport settings failed: $error\n$stackTrace');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.adminCouldNotLoadStationData)),
        );
      }
    } on FormatException catch (error, stackTrace) {
      debugPrint('Invalid transport settings: $error\n$stackTrace');
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(context.l10n.adminFareInvalid)));
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final mode = widget.settings.transportType;
    final modeLabel = _modeLabel(context, mode);
    return BorderedCard(
      key: ValueKey<String>('transport-settings-card-${mode.json}'),
      margin: EdgeInsets.zero,
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.sm,
          children: [
            Text(modeLabel, style: Theme.of(context).textTheme.titleMedium),
            TextFormField(
              key: ValueKey<String>('transport-settings-price-${mode.json}'),
              controller: _priceController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
              ],
              decoration: InputDecoration(
                labelText: l10n.adminPrice,
                suffixText: 'EGP',
              ),
              validator: _optionalPrice,
            ),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    key: ValueKey<String>(
                      'transport-settings-first-${mode.json}',
                    ),
                    controller: _firstTripController,
                    keyboardType: TextInputType.datetime,
                    decoration: InputDecoration(
                      labelText: l10n.adminFirstTrip,
                      hintText: 'HH:MM',
                    ),
                    validator: _optionalTime,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: TextFormField(
                    key: ValueKey<String>(
                      'transport-settings-last-${mode.json}',
                    ),
                    controller: _lastTripController,
                    keyboardType: TextInputType.datetime,
                    decoration: InputDecoration(
                      labelText: l10n.adminLastTrip,
                      hintText: 'HH:MM',
                    ),
                    validator: _optionalTime,
                  ),
                ),
              ],
            ),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    key: ValueKey<String>(
                      'transport-settings-peak-${mode.json}',
                    ),
                    controller: _peakFrequencyController,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    decoration: InputDecoration(
                      labelText: l10n.adminPeakFrequency,
                    ),
                    validator: _optionalPositiveInteger,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: TextFormField(
                    key: ValueKey<String>(
                      'transport-settings-offpeak-${mode.json}',
                    ),
                    controller: _offpeakFrequencyController,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    decoration: InputDecoration(
                      labelText: l10n.adminOffpeakFrequency,
                    ),
                    validator: _optionalPositiveInteger,
                  ),
                ),
              ],
            ),
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: FilledButton.icon(
                key: ValueKey<String>('transport-settings-save-${mode.json}'),
                onPressed: _saving ? null : _save,
                icon: _saving
                    ? const SizedBox.square(
                        dimension: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.save_outlined),
                label: Text(l10n.trustedContactsSave),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String? _optionalPrice(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    final price = double.tryParse(value.trim());
    return price != null && price.isFinite && price >= 0
        ? null
        : context.l10n.adminFareInvalid;
  }

  String? _optionalTime(String? value) {
    final time = value?.trim() ?? '';
    if (time.isEmpty) return null;
    return RegExp(r'^(?:[01]\d|2[0-3]):[0-5]\d$').hasMatch(time)
        ? null
        : context.l10n.adminFareInvalid;
  }

  String? _optionalPositiveInteger(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return null;
    final number = int.tryParse(text);
    return number != null && number > 0 ? null : context.l10n.adminFareInvalid;
  }

  String? _optionalText(TextEditingController controller) {
    final text = controller.text.trim();
    return text.isEmpty ? null : text;
  }

  int? _optionalInt(TextEditingController controller) {
    final text = controller.text.trim();
    return text.isEmpty ? null : int.tryParse(text);
  }
}

String _priceText(double? price) {
  if (price == null) return '';
  return price == price.roundToDouble()
      ? price.toStringAsFixed(0)
      : price.toString();
}

String _modeLabel(BuildContext context, TransportType mode) {
  final l10n = context.l10n;
  return switch (mode) {
    TransportType.train => l10n.modeTrain,
    TransportType.metro => l10n.modeMetro,
    TransportType.brt => l10n.mapFilterBrt,
    TransportType.monorail => l10n.mapFilterMonorail,
    TransportType.lrt => 'LRT',
    TransportType.cta => 'CTA',
    _ => mode.json,
  };
}
