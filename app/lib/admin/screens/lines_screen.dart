import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_spacing.dart';
import '../../core/utils/context_extensions.dart';
import '../../core/widgets/bordered_card.dart';
import '../firestore_admin_provider.dart';
import '../firestore_admin_service.dart';
import '../widgets/admin_page.dart';

class LinesScreen extends ConsumerWidget {
  const LinesScreen({super.key});

  Future<void> _editLine(
    BuildContext context,
    WidgetRef ref, [
    AdminLineRecord? line,
  ]) async {
    final values = await showDialog<_LineFormValue>(
      context: context,
      animationStyle: AnimationStyle.noAnimation,
      builder: (_) => _LineEditorDialog(line: line),
    );
    if (values == null || !context.mounted) return;
    try {
      await ref
          .read(firestoreAdminServiceProvider)
          .saveLine(values.toRecord(line?.id), existingId: line?.id);
    } catch (error) {
      if (context.mounted) _showError(context, error);
    }
  }

  Future<void> _deleteLine(
    BuildContext context,
    WidgetRef ref,
    AdminLineRecord line,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      animationStyle: AnimationStyle.noAnimation,
      builder: (dialogContext) => AlertDialog(
        title: Text(context.l10n.adminLinesDelete),
        content: Text(line.name),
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
      await ref.read(firestoreAdminServiceProvider).deleteLine(line.id);
    } catch (error) {
      if (context.mounted) _showError(context, error);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lines = ref.watch(firestoreAdminLinesProvider);
    final l10n = context.l10n;
    return AdminPage(
      title: l10n.navLines,
      children: [
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: FilledButton.icon(
            key: const ValueKey<String>('admin_add_line'),
            onPressed: () => _editLine(context, ref),
            icon: const Icon(Icons.add),
            label: Text(l10n.adminLinesAdd),
          ),
        ),
        lines.when(
          data: (items) => items.isEmpty
              ? Text(l10n.adminLinesEmpty)
              : Column(
                  children: [
                    for (final line in items)
                      BorderedCard(
                        key: ValueKey<String>('admin_line_${line.id}'),
                        margin: const EdgeInsets.only(bottom: AppSpacing.sm),
                        padding: EdgeInsets.zero,
                        child: ListTile(
                          title: Text(line.name),
                          subtitle: Text(
                            '${_lineModeLabel(context, line.mode)} · ${line.color}',
                          ),
                          trailing: Wrap(
                            spacing: 0,
                            children: [
                              IconButton(
                                key: ValueKey<String>(
                                  'admin_line_edit_${line.id}',
                                ),
                                tooltip: l10n.adminLinesEdit,
                                onPressed: () => _editLine(context, ref, line),
                                icon: const Icon(Icons.edit_outlined),
                              ),
                              IconButton(
                                key: ValueKey<String>(
                                  'admin_line_delete_${line.id}',
                                ),
                                tooltip: l10n.adminLinesDelete,
                                onPressed: () =>
                                    _deleteLine(context, ref, line),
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
            l10n.adminOperationFailed,
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
        ),
      ],
    );
  }
}

class _LineFormValue {
  const _LineFormValue({
    required this.name,
    required this.mode,
    required this.color,
    required this.isActive,
  });

  final String name;
  final String mode;
  final String color;
  final bool isActive;

  AdminLineRecord toRecord(String? id) => AdminLineRecord(
    id: id ?? '',
    name: name,
    mode: mode,
    color: color,
    isActive: isActive,
  );
}

class _LineEditorDialog extends StatefulWidget {
  const _LineEditorDialog({required this.line});

  final AdminLineRecord? line;

  @override
  State<_LineEditorDialog> createState() => _LineEditorDialogState();
}

class _LineEditorDialogState extends State<_LineEditorDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _modeController;
  late final TextEditingController _colorController;
  late bool _isActive;

  @override
  void initState() {
    super.initState();
    final line = widget.line;
    _nameController = TextEditingController(text: line?.name ?? '');
    _modeController = TextEditingController(text: line?.mode ?? '');
    _colorController = TextEditingController(text: line?.color ?? '#000000');
    _isActive = line?.isActive ?? true;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _modeController.dispose();
    _colorController.dispose();
    super.dispose();
  }

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    Navigator.pop(
      context,
      _LineFormValue(
        name: _nameController.text.trim(),
        mode: _modeController.text.trim(),
        color: _colorController.text.trim(),
        isActive: _isActive,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isEditing = widget.line != null;
    return AlertDialog(
      title: Text(isEditing ? l10n.adminLinesEdit : l10n.adminLinesAdd),
      content: SizedBox(
        width: 440,
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: AppSpacing.sm,
            children: [
              TextFormField(
                controller: _nameController,
                decoration: InputDecoration(labelText: l10n.adminLineName),
                validator: _required,
              ),
              TextFormField(
                controller: _modeController,
                decoration: InputDecoration(labelText: l10n.adminTransportMode),
                validator: _required,
              ),
              TextFormField(
                controller: _colorController,
                decoration: InputDecoration(labelText: l10n.adminLineColor),
                validator: _required,
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(l10n.adminLineActive),
                value: _isActive,
                onChanged: (value) => setState(() => _isActive = value),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          key: const ValueKey<String>('admin_line_save'),
          onPressed: _save,
          child: Text(l10n.trustedContactsSave),
        ),
      ],
    );
  }

  String? _required(String? value) => value == null || value.trim().isEmpty
      ? context.l10n.adminRequiredField
      : null;
}

void _showError(BuildContext context, Object error) {
  debugPrint('Firestore line operation failed: $error');
  ScaffoldMessenger.of(context)
      .showSnackBar(SnackBar(content: Text(context.l10n.adminOperationFailed)));
}

String _lineModeLabel(BuildContext context, String mode) => switch (mode) {
  'train' => context.l10n.modeTrain,
  'metro' => context.l10n.modeMetro,
  'monorail' => context.l10n.modeMonorail,
  'lrt' => context.l10n.modeElectricTrain,
  'brt' => context.l10n.modeBrt,
  'tram' => context.l10n.modeTram,
  _ => mode,
};
