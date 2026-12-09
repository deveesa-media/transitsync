import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/providers/connectivity_provider.dart';
import '../../core/providers/transit_data_provider.dart';
import '../theme/app_colors.dart';
import '../utils/context_extensions.dart';

class OfflineBanner extends ConsumerStatefulWidget {
  const OfflineBanner({super.key});

  @override
  ConsumerState<OfflineBanner> createState() => _OfflineBannerState();
}

class _OfflineBannerState extends ConsumerState<OfflineBanner> {
  @override
  Widget build(BuildContext context) {
    final connection = ref.watch(connectivityProvider);
    final lastUpdatedAt = ref.watch(offlineCacheUpdatedAtProvider);
    final message = switch (connection) {
      AsyncData(:final value) when value => null,
      AsyncData() when lastUpdatedAt != null =>
        context.l10n.offlineBannerUpdated(
          DateFormat.Hm(context.langCode).format(lastUpdatedAt.toLocal()),
        ),
      AsyncData() => context.l10n.offlineBannerNoUpdate,
      AsyncError() => context.l10n.connectionStatusUnavailable,
      _ => null,
    };
    if (message == null) return const SizedBox.shrink();

    return Positioned(
      top: MediaQuery.paddingOf(context).top + kToolbarHeight + 8,
      left: 0,
      right: 0,
      child: Semantics(
        liveRegion: true,
        child: SizedBox(
          height: 36,
          child: Material(
            color: AppColors.primary,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              child: Row(
                children: [
                  const Icon(
                    Icons.wifi_off,
                    color: AppColors.onPrimary,
                    size: 14,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      message,
                      maxLines: 1,
                      softWrap: false,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.onPrimary,
                        fontSize: 12,
                        height: 1,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
