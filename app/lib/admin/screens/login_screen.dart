import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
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
  bool _signingIn = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _signIn() async {
    if (_signingIn) return;
    setState(() {
      _signingIn = true;
      _error = null;
    });
    final strings = AdminStrings.of(context);
    try {
      final success = await ref
          .read(adminAuthProvider.notifier)
          .signIn(_emailController.text, _passwordController.text);
      if (!mounted) return;
      if (success) {
        context.go('/overview');
      } else {
        setState(() => _error = strings.invalidCredentials);
      }
    } on AdminNotAuthorizedException catch (error) {
      if (mounted) setState(() => _error = error.diagnostic);
    } on AdminAuthorizationLookupException catch (error) {
      if (mounted) setState(() => _error = error.diagnostic);
    } on AdminFirebaseNotInitializedException {
      if (mounted) {
        setState(
          () => _error = AdminStrings.of(context).firebaseInitializationFailed,
        );
      }
    } on FirebaseAuthException catch (error) {
      if (!mounted) return;
      final invalidCredentials = {
        'invalid-credential',
        'user-not-found',
        'wrong-password',
        'invalid-email',
      }.contains(error.code);
      setState(() {
        _error = invalidCredentials
            ? strings.invalidCredentials
            : strings.adminServerUnavailable;
      });
    } finally {
      if (mounted) setState(() => _signingIn = false);
    }
  }

  void _enterDemoMode() {
    ref.read(adminDemoModeProvider.notifier).enterDemoMode();
    context.pushReplacement('/overview');
  }

  Widget _demoButton() => FilledButton.icon(
    key: const Key('admin_demo_login'),
    onPressed: _enterDemoMode,
    style: FilledButton.styleFrom(
      backgroundColor: const Color(0xFF16803C),
      foregroundColor: Colors.white,
      minimumSize: const Size.fromHeight(56),
      textStyle: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
    ),
    icon: const Icon(Icons.visibility_outlined),
    label: Text(context.l10n.adminDemoLoginLabel),
  );

  @override
  Widget build(BuildContext context) {
    final strings = AdminStrings.of(context);
    final firebaseInitialization = ref.watch(
      adminFirebaseInitializationProvider,
    );
    if (firebaseInitialization.isLoading || firebaseInitialization.hasError) {
      final isLoading = firebaseInitialization.isLoading;
      return Scaffold(
        body: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: ContentWidth(
                maxWidth: 420,
                child: BorderedCard(
                  hardShadow: true,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: AppSpacing.md,
                    children: [
                      if (isLoading)
                        const Center(child: CircularProgressIndicator()),
                      Text(
                        isLoading
                            ? strings.firebaseInitializing
                            : strings.firebaseInitializationFailed,
                        textAlign: TextAlign.center,
                        style: context.text.bodyLarge,
                      ),
                      _demoButton(),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }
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
                      onPressed: _signingIn ? null : _signIn,
                      child: _signingIn
                          ? const CircularProgressIndicator()
                          : Text(strings.signIn),
                    ),
                    _demoButton(),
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
