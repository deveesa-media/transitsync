import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/trusted_contact.dart';
import '../providers/settings_provider.dart';
import '../utils/context_extensions.dart';
import '../../theme/app_theme.dart';
import 'app_field_shadow.dart';
import 'app_list_row.dart';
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
        animationStyle: AnimationStyle.noAnimation,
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
      animationStyle: AnimationStyle.noAnimation,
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
      animationStyle: AnimationStyle.noAnimation,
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
      animationStyle: AnimationStyle.noAnimation,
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
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final foreground = isDark ? AppColors.textOnCardDark : AppColors.textOnCard;
    final subtitle = isDark ? AppColors.mutedOnCardDark : AppColors.mutedOnCard;
    final preferences = ref.watch(preferencesServiceProvider);
    final contacts = preferences.trustedContacts;
    final consent = preferences.trustedContactsConsent;

    return BorderedCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          Text(
            l10n.trustedContactsTitle,
            style: context.text.titleLarge?.copyWith(color: foreground),
          ),
          Text(
            l10n.trustedContactsLocalNotice,
            style: context.text.bodyMedium?.copyWith(color: subtitle),
          ),
          if (contacts.isEmpty)
            Text(
              l10n.trustedContactsEmpty,
              style: context.text.bodyMedium?.copyWith(color: subtitle),
            )
          else
            for (final contact in contacts)
              AppListRow(
                title: contact.name,
                subtitle: contact.phone,
                icon: Icons.person_outline,
                showArrow: false,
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
          FilledButton.icon(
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
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      constraints: const BoxConstraints(minWidth: 320, maxWidth: 520),
      title: Text(
        widget.existing == null
            ? l10n.trustedContactsAdd
            : l10n.trustedContactsEdit,
      ),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.trustedContactsName,
                style: context.text.bodyMedium?.copyWith(
                  color: context.colors.onSurface,
                ),
              ),
              const SizedBox(height: 8),
              AppFieldShadow(
                child: TextFormField(
                  key: const ValueKey('trusted-contact-name'),
                  controller: _nameController,
                  style: appTextFieldStyle(context),
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                    contentPadding: EdgeInsets.all(16),
                  ),
                  validator: (value) => value == null || value.trim().isEmpty
                      ? l10n.trustedContactsNameRequired
                      : null,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                l10n.trustedContactsPhone,
                style: context.text.bodyMedium?.copyWith(
                  color: context.colors.onSurface,
                ),
              ),
              const SizedBox(height: 8),
              AppFieldShadow(
                child: TextFormField(
                  key: const ValueKey('trusted-contact-phone'),
                  controller: _phoneController,
                  style: appTextFieldStyle(context),
                  keyboardType: TextInputType.phone,
                  textInputAction: TextInputAction.done,
                  decoration: const InputDecoration(
                    contentPadding: EdgeInsets.all(16),
                  ),
                  validator: (value) => TrustedContact.isValidPhone(value ?? '')
                      ? null
                      : l10n.trustedContactsPhoneInvalid,
                ),
              ),
              const SizedBox(height: 16),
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
