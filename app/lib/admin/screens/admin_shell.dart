import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_spacing.dart';
import '../../core/utils/context_extensions.dart';
import '../../core/widgets/logo_mark.dart';
import '../../core/widgets/settings_panel.dart';
import '../auth_provider.dart';

/// Frame around every admin page: top bar + side rail (wide) or bottom bar.
class AdminShell extends ConsumerWidget {
  const AdminShell({super.key, required this.location, required this.child});

  final String location;
  final Widget child;

  static const _paths = [
    '/overview',
    '/demand',
    '/lines',
    '/fleet',
    '/performance',
    '/ai',
    '/pitch',
  ];
  static const _icons = [
    Icons.dashboard_outlined,
    Icons.show_chart,
    Icons.alt_route,
    Icons.directions_bus_outlined,
    Icons.compare_arrows,
    Icons.auto_awesome_outlined,
    Icons.slideshow_outlined,
  ];

  void _openSettings(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (context) => Dialog(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: const SingleChildScrollView(
            padding: EdgeInsets.all(AppSpacing.lg),
            child: SettingsPanel(),
          ),
        ),
      ),
    );
  }

  void _openMore(BuildContext context, List<String> labels) {
    showModalBottomSheet<void>(
      context: context,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var index = 4; index < _paths.length; index++)
              ListTile(
                leading: Icon(_icons[index]),
                title: Text(labels[index]),
                onTap: () {
                  Navigator.pop(sheetContext);
                  context.go(_paths[index]);
                },
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final labels = [
      l10n.navOverview,
      l10n.navDemand,
      l10n.navLines,
      l10n.navFleet,
      l10n.navPerformance,
      l10n.aiDashboardTitle,
      l10n.navPitch,
    ];
    var index = _paths.indexWhere((path) => location.startsWith(path));
    if (index < 0 &&
        const [
          '/transparency',
          '/comparison',
          '/nearby',
          '/map',
        ].any(location.startsWith)) {
      index = _paths.indexOf('/ai');
    }
    if (index < 0) index = 0;
    final bottomIndex = index < 4 ? index : 4;

    final width = MediaQuery.sizeOf(context).width;
    final wide = width >= 800;
    final extended = width >= 1150;
    void goTo(int i) => context.go(_paths[i]);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: context.colors.surface,
        surfaceTintColor: Colors.transparent,
        shape: Border(
          bottom: BorderSide(color: context.transit.outline, width: 2),
        ),
        title: Row(
          spacing: AppSpacing.md,
          children: [
            const LogoMark(showName: false),
            Flexible(
              child: Text(
                l10n.adminTitle,
                overflow: TextOverflow.ellipsis,
                style: context.text.titleLarge,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: l10n.settings,
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => _openSettings(context),
          ),
          IconButton(
            tooltip: l10n.signOut,
            icon: const Icon(Icons.logout),
            onPressed: () => ref.read(adminAuthProvider.notifier).signOut(),
          ),
        ],
      ),
      body: wide
          ? Row(
              children: [
                NavigationRail(
                  extended: extended,
                  labelType: extended ? null : NavigationRailLabelType.all,
                  selectedIndex: index,
                  onDestinationSelected: goTo,
                  destinations: [
                    for (var i = 0; i < _paths.length; i++)
                      NavigationRailDestination(
                        icon: Icon(_icons[i]),
                        label: Text(labels[i]),
                      ),
                  ],
                ),
                const VerticalDivider(width: 2),
                Expanded(child: child),
              ],
            )
          : child,
      bottomNavigationBar: wide
          ? null
          : NavigationBar(
              selectedIndex: bottomIndex,
              onDestinationSelected: (selected) {
                if (selected == 4) {
                  _openMore(context, labels);
                } else {
                  goTo(selected);
                }
              },
              destinations: [
                for (var i = 0; i < 4; i++)
                  NavigationDestination(
                    icon: Icon(_icons[i]),
                    label: labels[i],
                  ),
                NavigationDestination(
                  icon: const Icon(Icons.more_horiz),
                  label: l10n.navMore,
                ),
              ],
            ),
    );
  }
}
