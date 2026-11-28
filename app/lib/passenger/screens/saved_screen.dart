import 'package:flutter/material.dart';

import '../../core/theme/app_spacing.dart';
import '../../core/utils/context_extensions.dart';
import '../../core/widgets/app_list_row.dart';
import '../../core/widgets/content_width.dart';
import '../../core/widgets/transit_app_bar.dart';
import '../../theme/app_theme.dart';

class SavedScreen extends StatelessWidget {
  const SavedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: TransitAppBar(title: Text(l10n.savedItemsTitle)),
      body: SafeArea(
        top: false,
        child: ContentWidth(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _SavedSection(
                  title: l10n.savedPlacesTitle,
                  children: const [
                    AppListRow(
                      title: 'Maghagheh Station',
                      subtitle: 'محطة مغاغة',
                      icon: Icons.place_outlined,
                      showArrow: false,
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.lg),
                _SavedSection(
                  title: context.langCode == 'ar'
                      ? 'الخطوط المفضلة'
                      : l10n.favoritesTitle,
                  children: const [
                    AppListRow(
                      title: 'Line 1',
                      subtitle: 'Dahlaou - New Market',
                      icon: Icons.route_outlined,
                      showArrow: false,
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.lg),
                _SavedSection(
                  title: l10n.savedRoutesTitle,
                  children: const [
                    AppListRow(
                      title: 'Maghagheh Station → Ishnin Halt',
                      subtitle: 'مسار محفوظ',
                      icon: Icons.bookmark_outline,
                      showArrow: false,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SavedSection extends StatelessWidget {
  const _SavedSection({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(
        title,
        style: AppTextStyles.sectionHeader(
          color: Theme.of(context).brightness == Brightness.dark
              ? Colors.white
              : AppColors.tealColor,
        ).copyWith(fontSize: 18, fontWeight: FontWeight.w700),
      ),
      const SizedBox(height: AppSpacing.sm),
      ...children,
    ],
  );
}
