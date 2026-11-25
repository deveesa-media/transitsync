import 'package:flutter/material.dart';

import '../../core/theme/app_spacing.dart';
import '../../core/utils/context_extensions.dart';
import '../../core/widgets/bordered_card.dart';
import '../widgets/admin_page.dart';

class ComparisonScreen extends StatelessWidget {
  const ComparisonScreen({super.key});

  @override
  Widget build(BuildContext context) => AdminPage(
    title: context.l10n.comparisonTitle,
    children: [
      BorderedCard(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Text(
            context.l10n.comparisonUnavailable,
            style: context.text.bodyLarge,
          ),
        ),
      ),
    ],
  );
}
