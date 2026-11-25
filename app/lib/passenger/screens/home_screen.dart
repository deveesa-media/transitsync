import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/motion/appear_builder.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/utils/context_extensions.dart';
import '../../core/widgets/app_buttons.dart';
import '../../core/widgets/bordered_card.dart';
import '../../core/widgets/content_width.dart';
import '../../core/widgets/logo_mark.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    return Scaffold(
      body: SafeArea(
        child: ContentWidth(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpacing.lg,
              children: [
                const Reveal(
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: LogoMark(),
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Reveal(
                  delay: const Duration(milliseconds: 120),
                  child: BorderedCard(
                    color: colors.primary,
                    hardShadow: true,
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: AppSpacing.md,
                      children: [
                        Icon(Icons.route, size: 48, color: colors.onPrimary),
                        Text(
                          l10n.homeGreeting,
                          style: context.text.headlineMedium?.copyWith(
                            color: colors.onPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Reveal(
                  delay: const Duration(milliseconds: 260),
                  child: BigButton(
                    label: l10n.whereTo,
                    icon: Icons.near_me,
                    onPressed: () => context.push('/search'),
                  ),
                ),
                Reveal(
                  delay: const Duration(milliseconds: 320),
                  child: BigButton(
                    label: l10n.exploreMap,
                    icon: Icons.map_outlined,
                    filled: false,
                    onPressed: () => context.push('/map'),
                  ),
                ),
                Reveal(
                  delay: const Duration(milliseconds: 360),
                  child: BigButton(
                    label: l10n.nearestStationButton,
                    icon: Icons.near_me_outlined,
                    filled: false,
                    onPressed: () => context.push('/nearby'),
                  ),
                ),
                Reveal(
                  delay: const Duration(milliseconds: 370),
                  child: BigButton(
                    label: l10n.savedItemsTitle,
                    icon: Icons.bookmarks_outlined,
                    filled: false,
                    onPressed: () => context.push('/saved'),
                  ),
                ),
                Reveal(
                  delay: const Duration(milliseconds: 420),
                  child: BigButton(
                    label: l10n.settings,
                    icon: Icons.settings,
                    filled: false,
                    onPressed: () => context.push('/settings'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
