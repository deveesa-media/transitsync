import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/context_extensions.dart';
import '../../core/widgets/app_buttons.dart';
import '../../core/widgets/bordered_card.dart';
import '../../core/widgets/logo_mark.dart';
import '../auth_provider.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  String? _required(String? value) =>
      (value == null || value.trim().isEmpty) ? context.l10n.fieldRequired : null;

  void _submit() {
    if (_formKey.currentState?.validate() ?? false) {
      // TODO(api): call the backend login endpoint and keep the token in
      // secure storage. This demo only flips a flag.
      ref.read(adminAuthProvider.notifier).signIn();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: BorderedCard(
                hardShadow: true,
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: AppSpacing.md,
                    children: [
                      const Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: LogoMark(),
                      ),
                      Text(l10n.adminTitle, style: context.text.headlineSmall),
                      TextFormField(
                        controller: _email,
                        keyboardType: TextInputType.emailAddress,
                        autofillHints: const [AutofillHints.username],
                        decoration: appInputDecoration(context, l10n.email),
                        validator: _required,
                      ),
                      TextFormField(
                        controller: _password,
                        obscureText: true,
                        autofillHints: const [AutofillHints.password],
                        decoration: appInputDecoration(context, l10n.password),
                        validator: _required,
                        onFieldSubmitted: (_) => _submit(),
                      ),
                      BigButton(
                        label: l10n.signIn,
                        icon: Icons.login,
                        onPressed: _submit,
                      ),
                      Text(
                        l10n.demoLoginNote,
                        style: context.text.bodyMedium
                            ?.copyWith(color: context.colors.onSurfaceVariant),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
