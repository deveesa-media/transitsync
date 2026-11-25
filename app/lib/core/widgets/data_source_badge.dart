import 'package:flutter/material.dart';

import '../utils/context_extensions.dart';

class DataSourceBadge extends StatelessWidget {
  const DataSourceBadge({super.key, required this.source});

  final String source;

  @override
  Widget build(BuildContext context) {
    final label = switch (source) {
      'official' => context.l10n.mapSourceOfficial,
      'open_data' => context.l10n.mapSourceOpenData,
      'osm' => context.l10n.mapSourceOsm,
      'simulation' => context.l10n.simulationBadge,
      'synthetic' => context.l10n.simulationBadge,
      'unknown' => context.l10n.sourceUnknown,
      _ => source,
    };
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      label: label,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: scheme.tertiaryContainer,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          child: Text(
            label,
            style: context.text.labelSmall?.copyWith(
              color: scheme.onTertiaryContainer,
            ),
          ),
        ),
      ),
    );
  }
}
