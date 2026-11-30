import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../theme/app_spacing.dart';
import '../utils/context_extensions.dart';
import 'skeleton_loader.dart';

/// One place that decides how loading and errors look, so every screen
/// explains the problem and what to do, instead of showing a raw error.
class AsyncView<T> extends StatelessWidget {
  const AsyncView({
    super.key,
    required this.value,
    required this.builder,
    this.onRetry,
    this.errorBuilder,
  });

  final AsyncValue<T> value;
  final Widget Function(T data) builder;
  final VoidCallback? onRetry;
  final Widget Function(
    BuildContext context,
    Object error,
    StackTrace stackTrace,
  )?
  errorBuilder;

  @override
  Widget build(BuildContext context) {
    return value.when(
      data: builder,
      loading: () => const _LoadingView(),
      error: (error, stackTrace) =>
          errorBuilder?.call(context, error, stackTrace) ??
          _ErrorView(onRetry: onRetry),
    );
  }
}

class _LoadingView extends StatelessWidget {
  const _LoadingView();

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.hasBoundedHeight && constraints.maxHeight < 360) {
          return Center(
            child: Semantics(
              label: context.l10n.loading,
              child: const CircularProgressIndicator(),
            ),
          );
        }
        return Padding(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              spacing: AppSpacing.md,
              children: [
                const SkeletonLoader(),
                Text(context.l10n.loading, style: context.text.bodyLarge),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({this.onRetry});

  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: AppSpacing.md,
          children: [
            Icon(Icons.wifi_off_rounded, size: 48, color: context.colors.error),
            Text(
              l10n.errorTitle,
              style: context.text.titleLarge,
              textAlign: TextAlign.center,
            ),
            Text(
              l10n.errorBody,
              style: context.text.bodyLarge,
              textAlign: TextAlign.center,
            ),
            if (onRetry != null)
              FilledButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh),
                label: Text(l10n.retry),
              ),
          ],
        ),
      ),
    );
  }
}
