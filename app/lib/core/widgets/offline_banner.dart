import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers/connectivity_provider.dart';
import '../utils/context_extensions.dart';

class OfflineBanner extends ConsumerWidget {
  const OfflineBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final connection = ref.watch(connectivityProvider);
    final message = switch (connection) {
      AsyncData(:final value) when value => null,
      AsyncData() => context.l10n.offlineBannerText,
      AsyncError() => context.l10n.connectionStatusUnavailable,
      _ => null,
    };
    if (message == null) return const SizedBox.shrink();

    return Semantics(
      liveRegion: true,
      child: Material(
        color: context.colors.secondaryContainer,
        child: SafeArea(
          bottom: false,
          child: SizedBox(
            width: double.infinity,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Text(
                message,
                textAlign: TextAlign.center,
                style: context.text.bodyMedium?.copyWith(
                  color: context.colors.onSecondaryContainer,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
