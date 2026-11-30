import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/motion/app_motion_scope.dart';
import '../../core/motion/motion_tokens.dart';
import '../../core/utils/context_extensions.dart';
import '../../theme/app_theme.dart';

class PassengerNavigationShell extends StatelessWidget {
  const PassengerNavigationShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      body: navigationShell,
      bottomNavigationBar: AppBottomNav(navigationShell: navigationShell),
    );
  }
}

class AppBottomNav extends StatelessWidget {
  const AppBottomNav({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return ColoredBox(
      color: AppColors.navBar,
      child: SafeArea(
        top: false,
        child: SizedBox(
          key: const ValueKey('passenger-navigation-bar'),
          height: 72,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
            child: Row(
              children: [
                _NavigationItem(
                  label: l10n.navigationHome,
                  icon: Icons.home_outlined,
                  selectedIcon: Icons.home,
                  selected: navigationShell.currentIndex == 0,
                  onTap: () => _goToBranch(navigationShell, 0),
                ),
                _NavigationItem(
                  label: l10n.navigationMap,
                  icon: Icons.map_outlined,
                  selectedIcon: Icons.map,
                  selected: navigationShell.currentIndex == 1,
                  onTap: () => _goToBranch(navigationShell, 1),
                ),
                _NavigationItem(
                  label: l10n.navigationPlanTrip,
                  icon: Icons.route_outlined,
                  selectedIcon: Icons.route,
                  selected: navigationShell.currentIndex == 2,
                  onTap: () => _goToBranch(navigationShell, 2),
                ),
                _NavigationItem(
                  label: l10n.navigationProfile,
                  icon: Icons.person_outline,
                  selectedIcon: Icons.person,
                  selected: navigationShell.currentIndex == 3,
                  onTap: () => _goToBranch(navigationShell, 3),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _goToBranch(StatefulNavigationShell shell, int index) {
    shell.goBranch(index, initialLocation: index == shell.currentIndex);
  }
}

class PassengerBranchContainer extends StatefulWidget {
  const PassengerBranchContainer({
    super.key,
    required this.currentIndex,
    required this.children,
  });

  final int currentIndex;
  final List<Widget> children;

  @override
  State<PassengerBranchContainer> createState() =>
      _PassengerBranchContainerState();
}

class _PassengerBranchContainerState extends State<PassengerBranchContainer> {
  final Set<int> _visitedBranches = {0};
  int _homeVisit = 0;

  @override
  void didUpdateWidget(covariant PassengerBranchContainer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.currentIndex != 0 && widget.currentIndex == 0) {
      _homeVisit++;
    }
  }

  @override
  Widget build(BuildContext context) {
    _visitedBranches.add(widget.currentIndex);
    return Stack(
      fit: StackFit.expand,
      children: [
        for (var index = 0; index < widget.children.length; index++)
          if (_visitedBranches.contains(index))
            Positioned.fill(
              child: Offstage(
                offstage: index != widget.currentIndex,
                child: TickerMode(
                  enabled: index == widget.currentIndex,
                  child: AnimatedSlide(
                    offset: index == widget.currentIndex
                        ? Offset.zero
                        : const Offset(0.02, 0),
                    duration: MotionTokens.normal,
                    curve: MotionTokens.standardCurve,
                    child: AnimatedOpacity(
                      opacity: index == widget.currentIndex ? 1 : 0,
                      duration: MotionTokens.normal,
                      curve: MotionTokens.standardCurve,
                      child: index == 0
                          ? KeyedSubtree(
                              key: ValueKey('home-visit-$_homeVisit'),
                              child: widget.children[index],
                            )
                          : widget.children[index],
                    ),
                  ),
                ),
              ),
            ),
      ],
    );
  }
}

class _NavigationItem extends StatelessWidget {
  const _NavigationItem({
    required this.label,
    required this.icon,
    required this.selectedIcon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final IconData selectedIcon;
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
          child: TapScale(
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
                          Icon(selectedIcon, color: Colors.white, size: 22),
                          const SizedBox(width: 8),
                          Flexible(
                            child: Text(
                              label,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyles.navLabel(
                                color: Colors.white,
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
    ),
  );
}
