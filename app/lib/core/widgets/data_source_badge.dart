import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../utils/context_extensions.dart';

class DataSourceBadge extends StatelessWidget {
  const DataSourceBadge({super.key, required this.source, this.textColor});

  final String source;
  final Color? textColor;

  @override
  Widget build(BuildContext context) {
    if (source == 'simulation' || source == 'synthetic') {
      return const SizedBox.shrink();
    }

    final foreground = textColor ?? context.colors.onPrimary;
    final label = switch (source) {
      'official' => context.l10n.mapSourceOfficial,
      'google_maps' => context.l10n.mapSourceGoogleMaps,
      'open_data' => context.l10n.mapSourceOpenData,
      'osm' => context.l10n.mapSourceOsm,
      'fastest' => context.l10n.fastestTag,
      'unknown' => context.l10n.sourceUnknown,
      _ => source,
    };
    return Semantics(
      label: label,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: context.colors.primary,
          borderRadius: BorderRadius.circular(16),
          border: Border.fromBorderSide(
            BorderSide(color: context.colors.outline),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          child: Text(label, style: AppTextStyles.caption(color: foreground)),
        ),
      ),
    );
  }
}
