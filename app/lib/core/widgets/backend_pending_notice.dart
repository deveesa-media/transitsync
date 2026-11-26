import 'package:flutter/material.dart';

import '../theme/app_spacing.dart';
import '../utils/context_extensions.dart';
import 'bordered_card.dart';

class BackendPendingNotice extends StatelessWidget {
  const BackendPendingNotice({super.key});

  @override
  Widget build(BuildContext context) => BorderedCard(
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.sm,
      children: [
        Icon(Icons.info_outline, color: context.colors.secondary),
        Expanded(
          child: Text(
            context.l10n.backendPendingNotice,
            style: context.text.bodyMedium,
          ),
        ),
      ],
    ),
  );
}
