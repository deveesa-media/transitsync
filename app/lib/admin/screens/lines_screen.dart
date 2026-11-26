import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/models/network.dart';
import '../../core/motion/appear_builder.dart';
import '../../core/motion/motion_tokens.dart';
import '../../core/providers/transit_providers.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/utils/context_extensions.dart';
import '../../core/widgets/async_view.dart';
import '../widgets/admin_page.dart';
import '../widgets/line_load_card.dart';

class LinesScreen extends ConsumerWidget {
  const LinesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AdminPage(
      title: context.l10n.navLines,
      children: [
        AsyncView<List<LineStatus>>(
          value: ref.watch(lineStatusProvider),
          onRetry: () => ref.invalidate(lineStatusProvider),
          builder: (lines) => LayoutBuilder(
            builder: (context, constraints) {
              final twoColumns = constraints.maxWidth >= 760;
              final cardWidth = twoColumns
                  ? (constraints.maxWidth - AppSpacing.lg) / 2
                  : constraints.maxWidth;
              return Wrap(
                spacing: AppSpacing.lg,
                runSpacing: AppSpacing.lg,
                children: [
                  for (var i = 0; i < lines.length; i++)
                    SizedBox(
                      width: cardWidth,
                      child: Reveal(
                        delay: MotionTokens.staggerDelay(i),
                        child: LineLoadCard(line: lines[i]),
                      ),
                    ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }
}
