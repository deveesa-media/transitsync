import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers/connectivity_provider.dart';
import '../utils/context_extensions.dart';

class OfflineBanner extends ConsumerStatefulWidget {
  const OfflineBanner({super.key});

  @override
  ConsumerState<OfflineBanner> createState() => _OfflineBannerState();
}

class _OfflineBannerState extends ConsumerState<OfflineBanner> {
  bool _dismissed = false;

  @override
  Widget build(BuildContext context) {
    final connection = ref.watch(connectivityProvider);
    final message = switch (connection) {
      AsyncData(:final value) when value => null,
      AsyncData() => context.l10n.offlineBannerText,
      AsyncError() => context.l10n.connectionStatusUnavailable,
      _ => null,
    };
    if (message == null || _dismissed) return const SizedBox.shrink();

    return Positioned(
      top: MediaQuery.paddingOf(context).top + kToolbarHeight,
      left: 0,
      right: 0,
      child: Semantics(
        liveRegion: true,
        child: SizedBox(
          height: 36,
          child: Material(
            color: const Color(0xFFE85D04),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              child: Row(
                children: [
                  const Icon(Icons.wifi_off, color: Colors.white, size: 14),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      message,
                      maxLines: 1,
                      softWrap: false,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        height: 1,
                      ),
                    ),
                  ),
                  SizedBox(
                    width: 24,
                    height: 24,
                    child: IconButton(
                      tooltip: 'Dismiss',
                      onPressed: () => setState(() => _dismissed = true),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints.tightFor(
                        width: 24,
                        height: 24,
                      ),
                      style: IconButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        foregroundColor: Colors.white,
                        overlayColor: Colors.transparent,
                        padding: EdgeInsets.zero,
                        shape: const CircleBorder(),
                        side: BorderSide.none,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      icon: const Icon(
                        Icons.close,
                        color: Colors.white,
                        size: 14,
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
