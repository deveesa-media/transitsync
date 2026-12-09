import 'package:flutter/material.dart';

import '../../core/utils/context_extensions.dart';

class AdminLiveDisabledNotice extends StatelessWidget {
  const AdminLiveDisabledNotice({super.key});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Text(
      context.l10n.adminLiveUpdatesDisabled,
      style: Theme.of(context).textTheme.bodySmall
          ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
    ),
  );
}
