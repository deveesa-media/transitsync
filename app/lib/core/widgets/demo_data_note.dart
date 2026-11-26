import 'package:flutter/material.dart';

import '../config/app_config.dart';
import '../utils/context_extensions.dart';

/// Availability note for journey details without a verified live feed.
class DemoDataNote extends StatelessWidget {
  const DemoDataNote({super.key});

  @override
  Widget build(BuildContext context) {
    if (!AppConfig.useMock) return const SizedBox.shrink();
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 8,
      children: [
        Icon(Icons.info_outline, color: context.colors.onSurfaceVariant),
        Expanded(
          child: Text(
            context.l10n.demoDataNote,
            style: context.text.bodyMedium
                ?.copyWith(color: context.colors.onSurfaceVariant),
          ),
        ),
      ],
    );
  }
}
