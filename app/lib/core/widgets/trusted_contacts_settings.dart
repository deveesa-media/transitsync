import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/trusted_contact.dart';
import '../providers/settings_provider.dart';
import '../theme/app_spacing.dart';
import '../utils/context_extensions.dart';
import 'bordered_card.dart';

class TrustedContactsSettings extends ConsumerStatefulWidget {
  const TrustedContactsSettings({super.key});

  @override
  ConsumerState<TrustedContactsSettings> createState() =>
      _TrustedContactsSettingsState();
}

class _TrustedContactsSettingsState
    extends ConsumerState<TrustedContactsSettings> {
  Future<void> _addOrEdit({TrustedContact? existing}) async {
    final l10n = context.l10n;
    final preferences = ref.read(preferencesServiceProvider);
    if (!preferences.trustedContactsConsent) {
      final consent = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: Text(l10n.trustedContactsConsentTitle),
          content: Text(l10n.trustedContactsConsentDescription),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: Text(l10n.cancel),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: Text(l10n.trustedContactsConsentAgree),
            ),
          ],
        ),
      );
      if (consent != true || !mounted) return;
      try {
        await preferences.setTrustedContactsConsent();
      } on StateError {
        if (mounted) _showMessage(l10n.trustedContactsSaveError);
        return;
      }
    }

    if (!mounted) return;
    final contact = await showDialog<TrustedContact>(
      context: context,
      builder: (_) => _TrustedContactDialog(existing: existing),
    );
    if (contact == null || !mounted) return;
    try {
      await preferences.saveTrustedContact(
        contact,
        previousPhone: existing?.phone,
      );
      setState(() {});
    } on ArgumentError {
      if (mounted) _showMessage(l10n.trustedContactsDuplicate);
    } on StateError {
      if (mounted) _showMessage(l10n.trustedContactsSaveError);
    }
  }

  Future<void> _remove(TrustedContact contact) async {
    final l10n = context.l10n;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.trustedContactsDeleteTitle),
        content: Text(l10n.trustedContactsDeleteConfirmation),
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
    if (confirmed != true || !mounted) return;
    try {
      await ref
          .read(preferencesServiceProvider)
          .removeTrustedContact(contact.phone);
      setState(() {});
    } on StateError {
      if (mounted) _showMessage(l10n.trustedContactsSaveError);
    }
  }

  Future<void> _revokeConsent() async {
    final l10n = context.l10n;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.trustedContactsRevokeTitle),
        content: Text(l10n.trustedContactsRevokeConfirmation),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(l10n.trustedContactsRevoke),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    try {
      await ref.read(preferencesServiceProvider).revokeTrustedContactsConsent();
      setState(() {});
    } on StateError {
      if (mounted) _showMessage(l10n.trustedContactsSaveError);
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final preferences = ref.watch(preferencesServiceProvider);
    final contacts = preferences.trustedContacts;
    final consent = preferences.trustedContactsConsent;

    return BorderedCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.sm,
        children: [
          Text(l10n.trustedContactsTitle, style: context.text.titleLarge),
          Text(l10n.trustedContactsLocalNotice, style: context.text.bodyMedium),
          Text(
            consent
                ? l10n.trustedContactsConsentGranted
                : l10n.trustedContactsConsentNeeded,
            style: context.text.bodySmall,
          ),
          if (contacts.isEmpty)
            Text(l10n.trustedContactsEmpty, style: context.text.bodyMedium)
          else
            for (final contact in contacts)
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(contact.name),
                subtitle: Text(contact.phone),
                leading: const Icon(Icons.person_outline),
                trailing: Wrap(
                  children: [
                    IconButton(
                      tooltip: l10n.trustedContactsEdit,
                      onPressed: () => _addOrEdit(existing: contact),
                      icon: const Icon(Icons.edit_outlined),
                    ),
                    IconButton(
                      tooltip: l10n.trustedContactsDelete,
                      onPressed: () => _remove(contact),
                      icon: const Icon(Icons.delete_outline),
                    ),
                  ],
                ),
              ),
          FilledButton.tonalIcon(
            onPressed: () => _addOrEdit(),
            icon: const Icon(Icons.person_add_alt_1),
            label: Text(l10n.trustedContactsAdd),
          ),
          if (consent)
            TextButton.icon(
              onPressed: _revokeConsent,
              icon: const Icon(Icons.delete_sweep_outlined),
              label: Text(l10n.trustedContactsRevoke),
            ),
        ],
      ),
    );
  }
}

class _TrustedContactDialog extends StatefulWidget {
  const _TrustedContactDialog({this.existing});

  final TrustedContact? existing;

  @override
  State<_TrustedContactDialog> createState() => _TrustedContactDialogState();
}

class _TrustedContactDialogState extends State<_TrustedContactDialog> {
  late final TextEditingController _nameController;
  late final TextEditingController _phoneController;
  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.existing?.name);
    _phoneController = TextEditingController(text: widget.existing?.phone);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AlertDialog(
      title: Text(
        widget.existing == null
            ? l10n.trustedContactsAdd
            : l10n.trustedContactsEdit,
      ),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              key: const ValueKey('trusted-contact-name'),
              controller: _nameController,
              textCapitalization: TextCapitalization.words,
              decoration: InputDecoration(labelText: l10n.trustedContactsName),
              validator: (value) => value == null || value.trim().isEmpty
                  ? l10n.trustedContactsNameRequired
                  : null,
            ),
            TextFormField(
              key: const ValueKey('trusted-contact-phone'),
              controller: _phoneController,
              keyboardType: TextInputType.phone,
              decoration: InputDecoration(
                labelText: l10n.trustedContactsPhone,
                helperText: l10n.trustedContactsPhoneHint,
              ),
              validator: (value) => TrustedContact.isValidPhone(value ?? '')
                  ? null
                  : l10n.trustedContactsPhoneInvalid,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: () {
            if (!_formKey.currentState!.validate()) return;
            Navigator.pop(
              context,
              TrustedContact(
                name: _nameController.text.trim(),
                phone: TrustedContact.normalizePhone(_phoneController.text),
              ),
            );
          },
          child: Text(l10n.trustedContactsSave),
        ),
      ],
    );
  }
}
