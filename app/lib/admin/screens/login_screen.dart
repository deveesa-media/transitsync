import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_spacing.dart';
import '../../core/utils/context_extensions.dart';
import '../../core/widgets/bordered_card.dart';
import '../../core/widgets/content_width.dart';
import '../admin_strings.dart';
import '../auth_provider.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _signIn() {
    final success = ref
        .read(adminAuthProvider.notifier)
        .signIn(_emailController.text, _passwordController.text);
    if (!success) {
      setState(() => _error = AdminStrings.of(context).invalidCredentials);
      return;
    }
    context.go('/overview');
  }

  @override
  Widget build(BuildContext context) {
    final strings = AdminStrings.of(context);
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: ContentWidth(
              maxWidth: 420,
              child: BorderedCard(
                hardShadow: true,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.min,
                  spacing: AppSpacing.md,
                  children: [
                    Text(
                      strings.title,
                      textAlign: TextAlign.center,
                      style: context.text.titleLarge?.copyWith(
                        color: context.colors.onSurface,
                      ),
                    ),
                    TextField(
                      key: const Key('admin_login_email'),
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      decoration: InputDecoration(labelText: strings.email),
                    ),
                    TextField(
                      key: const Key('admin_login_password'),
                      controller: _passwordController,
                      obscureText: true,
                      onSubmitted: (_) => _signIn(),
                      decoration: InputDecoration(labelText: strings.password),
                    ),
                    if (_error case final error?)
                      Text(
                        error,
                        style: TextStyle(color: context.colors.error),
                      ),
                    FilledButton(
                      key: const Key('admin_login_submit'),
                      onPressed: _signIn,
                      child: Text(strings.signIn),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
