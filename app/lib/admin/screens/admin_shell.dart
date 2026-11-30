import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/providers/admin_live_provider.dart';
import '../../core/providers/admin_ratings_provider.dart';
import '../../core/motion/motion_tokens.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/utils/context_extensions.dart';
import '../../core/widgets/content_width.dart';
import '../../core/widgets/logo_mark.dart';
import '../../theme/app_theme.dart';
import '../admin_live_service.dart';
import '../admin_strings.dart';
import '../auth_provider.dart';
import 'admin_settings_screen.dart';

/// Passenger-style header and bottom navigation around each admin page.
class AdminShell extends ConsumerWidget {
  const AdminShell({super.key, required this.location, required this.child});

  final String location;
  final Widget child;

  static const _paths = ['/overview', '/stations', '/users'];
  void _openSettings(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (context) => Dialog(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: const SingleChildScrollView(
            padding: EdgeInsets.all(AppSpacing.lg),
            child: AdminSettingsScreen(),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen<AsyncValue<List<AdminLiveEvent>>>(adminLiveEventsProvider, (
      previous,
      next,
    ) {
      final events = next.asData?.value;
      if (events == null || events.isEmpty) return;
      final previousEvents =
          previous?.asData?.value ?? const <AdminLiveEvent>[];
      final previousLatestId = previousEvents.isEmpty
          ? 0
          : previousEvents.first.id;
      for (final event in events.where(
        (event) => event.id > previousLatestId,
      )) {
        if (event.resource == 'rating') {
          ref.invalidate(adminRatingsProvider);
        }
        if (event.resource == 'ai_report') {
          ref.invalidate(adminAiReportsProvider);
        }
      }
    });
    ref.watch(adminLiveEventsProvider);
    final strings = AdminStrings.of(context);
    final theme = Theme.of(context);
    final labels = [strings.overview, strings.stations, strings.users];
    var index = _paths.indexWhere((path) => location.startsWith(path));
    if (index < 0) index = 0;

    void goTo(int i) => context.go(_paths[i]);

    return Directionality(
      textDirection: strings.isArabic ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        backgroundColor: theme.scaffoldBackgroundColor,
        extendBody: true,
        body: SafeArea(
          bottom: false,
          child: ContentWidth(
            maxWidth: 640,
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(16, 12, 8, 0),
                  child: Row(
                    children: [
                      const LogoMark(showName: false, size: 40),
                      const SizedBox(width: 12),
                      Flexible(
                        child: Padding(
                          padding: const EdgeInsetsDirectional.only(end: 8),
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: AlignmentDirectional.centerStart,
                            child: Text(
                              strings.title,
                              style: TextStyle(
                                color: theme.colorScheme.onSurface,
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ),
                      IconButton(
                        tooltip: context.l10n.settings,
                        onPressed: () => _openSettings(context),
                        icon: const Icon(Icons.settings_outlined),
                      ),
                      IconButton(
                        tooltip: context.l10n.signOut,
                        onPressed: () =>
                            ref.read(adminAuthProvider.notifier).signOut(),
                        icon: const Icon(Icons.logout),
                      ),
                    ],
                  ),
                ),
                Expanded(child: child),
              ],
            ),
          ),
        ),
        bottomNavigationBar: ColoredBox(
          color: AppColors.navBar,
          child: SafeArea(
            top: false,
            child: SizedBox(
              key: const ValueKey('admin-navigation-bar'),
              height: 72,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                child: Row(
                  children: [
                    for (var i = 0; i < _paths.length; i++)
                      _AdminNavigationItem(
                        label: labels[i],
                        icon: [
                          Icons.dashboard_outlined,
                          Icons.alt_route,
                          Icons.people_outline,
                        ][i],
                        selected: index == i,
                        onTap: () => goTo(i),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _AdminNavigationItem extends StatelessWidget {
  const _AdminNavigationItem({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Expanded(
    flex: selected ? 3 : 2,
    child: Semantics(
      button: true,
      selected: selected,
      label: label,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 2),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(20),
            child: AnimatedContainer(
              duration: MotionTokens.fast,
              curve: MotionTokens.standardCurve,
              padding: selected
                  ? const EdgeInsets.symmetric(horizontal: 16, vertical: 8)
                  : const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
              decoration: selected
                  ? BoxDecoration(
                      color: AppColors.navSelected,
                      borderRadius: BorderRadius.circular(20),
                    )
                  : null,
              child: selected
                  ? Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          icon,
                          color: Theme.of(context).colorScheme.onPrimary,
                          size: 22,
                        ),
                        const SizedBox(width: 8),
                        Flexible(
                          child: Text(
                            label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.navLabel(
                              color: Theme.of(context).colorScheme.onPrimary,
                            ),
                          ),
                        ),
                      ],
                    )
                  : Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(icon, color: AppColors.navUnselected, size: 22),
                        const SizedBox(height: 2),
                        Text(
                          label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.navLabel(
                            color: AppColors.navUnselected,
                          ),
                        ),
                      ],
                    ),
            ),
          ),
        ),
      ),
    ),
  );
}
