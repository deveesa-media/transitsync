import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../admin_strings.dart';
import '../auth_provider.dart';

class AdminLayout extends ConsumerStatefulWidget {
  const AdminLayout({super.key, required this.location, required this.child});

  final String location;
  final Widget child;

  @override
  ConsumerState<AdminLayout> createState() => _AdminLayoutState();
}

class _AdminLayoutState extends ConsumerState<AdminLayout> {
  static const _navItems = [
    _AdminNavItem('/overview', Icons.dashboard_outlined),
    _AdminNavItem('/stations', Icons.train_outlined),
    _AdminNavItem('/prices', Icons.payments_outlined),
    _AdminNavItem('/missing-coordinates', Icons.location_searching_outlined),
    _AdminNavItem('/train-routes', Icons.schedule_outlined),
    _AdminNavItem('/settings', Icons.settings_outlined),
  ];

  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final strings = AdminStrings.of(context);
    final theme = Theme.of(context);
    final signedIn = ref.watch(adminAuthProvider);
    final isDemoMode = ref.watch(adminDemoModeProvider);
    final adminName = signedIn
        ? ref.read(adminAuthProvider.notifier).currentAdminLabel
        : strings.title;
    return Directionality(
      textDirection: strings.isArabic ? TextDirection.rtl : TextDirection.ltr,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isCompact = constraints.maxWidth < 1024;
          return Theme(
            data: _webTheme(theme),
            child: Scaffold(
              backgroundColor: theme.colorScheme.surfaceContainerLowest,
              body: Column(
                children: [
                  _buildHeader(
                    context,
                    strings,
                    adminName,
                    isCompact: isCompact,
                    signedIn: signedIn,
                    isDemoMode: isDemoMode,
                  ),
                  Expanded(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _buildSidebar(context, strings, collapsed: isCompact),
                        Expanded(child: SizedBox.expand(child: widget.child)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildHeader(
    BuildContext context,
    AdminStrings strings,
    String adminName, {
    required bool isCompact,
    required bool signedIn,
    required bool isDemoMode,
  }) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Container(
      key: const ValueKey<String>('admin_web_header'),
      height: 76,
      padding: EdgeInsets.symmetric(horizontal: isCompact ? 12 : 24),
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border(bottom: BorderSide(color: colors.outlineVariant)),
      ),
      child: Row(
        children: [
          ConstrainedBox(
            constraints: BoxConstraints(maxWidth: isCompact ? 96 : 240),
            child: Text(
              AdminStrings.of(context).title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.titleLarge?.copyWith(
                color: isDemoMode ? const Color(0xFF16803C) : colors.onSurface,
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          SizedBox(width: isCompact ? 8 : 28),
          Expanded(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: TextField(
                controller: _searchController,
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  hintText: strings.l10n.adminDashboardSearchHint,
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: _searchController.text.isEmpty
                      ? null
                      : IconButton(
                          tooltip: strings.l10n.cancel,
                          onPressed: () {
                            _searchController.clear();
                            setState(() {});
                          },
                          icon: const Icon(Icons.close),
                        ),
                ),
                onChanged: (_) => setState(() {}),
                onSubmitted: (value) {
                  final query = value.trim();
                  context.go(
                    Uri(
                      path: '/stations',
                      queryParameters: query.isEmpty ? null : {'search': query},
                    ).toString(),
                  );
                },
              ),
            ),
          ),
          SizedBox(width: isCompact ? 4 : 12),
          IconButton(
            tooltip: strings.l10n.adminNavReports,
            onPressed: () => context.go('/reports'),
            icon: const Badge(
              smallSize: 8,
              child: Icon(Icons.notifications_none_outlined),
            ),
          ),
          if (signedIn) ...[
            SizedBox(width: isCompact ? 4 : 8),
            PopupMenuButton<String>(
              popUpAnimationStyle: AnimationStyle.noAnimation,
              tooltip: strings.signOut,
              padding: EdgeInsets.zero,
              onSelected: (value) {
                if (value == 'signOut') {
                  ref.read(adminAuthProvider.notifier).signOut();
                }
              },
              itemBuilder: (context) => [
                PopupMenuItem<String>(
                  value: 'signOut',
                  child: Text(strings.signOut),
                ),
              ],
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: isCompact ? 84 : 180),
                child: Text(
                  adminName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colors.onSurface,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildSidebar(
    BuildContext context,
    AdminStrings strings, {
    required bool collapsed,
  }) {
    final colors = Theme.of(context).colorScheme;
    final width = collapsed ? 76.0 : 260.0;
    return Container(
      key: const ValueKey<String>('admin_sidebar'),
      width: width,
      decoration: BoxDecoration(
        color: colors.surface,
        border: BorderDirectional(
          end: BorderSide(color: colors.outlineVariant),
        ),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final labelsVisible = !collapsed && constraints.maxWidth >= 200;
          return ListView(
            padding: const EdgeInsets.fromLTRB(12, 20, 12, 20),
            children: [
              if (labelsVisible)
                Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(12, 0, 12, 16),
                  child: Text(
                    strings.l10n.adminWorkspaceLabel,
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: colors.onSurfaceVariant,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.8,
                    ),
                  ),
                ),
              for (var index = 0; index < _navItems.length; index++)
                _SidebarItem(
                  label: _sidebarLabel(strings, index),
                  icon: _navItems[index].icon,
                  collapsed: !labelsVisible,
                  selected: widget.location.startsWith(_navItems[index].path),
                  onTap: () => context.go(_navItems[index].path),
                ),
            ],
          );
        },
      ),
    );
  }

  ThemeData _webTheme(ThemeData parent) {
    final scheme = parent.colorScheme;
    final border = scheme.outlineVariant;
    final textTheme = parent.textTheme;
    OutlineInputBorder inputBorder(Color color, {double width = 1}) =>
        OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: color, width: width),
        );
    return parent.copyWith(
      colorScheme: scheme,
      scaffoldBackgroundColor: scheme.surfaceContainerLowest,
      canvasColor: scheme.surfaceContainerLowest,
      cardColor: scheme.surface,
      cardTheme: parent.cardTheme.copyWith(
        color: scheme.surface,
        elevation: 1,
        shadowColor: scheme.shadow.withValues(alpha: 0.08),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(44, 44),
          padding: const EdgeInsets.symmetric(horizontal: 16),
          textStyle: textTheme.labelLarge?.copyWith(
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(44, 44),
          padding: const EdgeInsets.symmetric(horizontal: 16),
          textStyle: textTheme.labelLarge?.copyWith(
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: const Size(44, 44),
          padding: const EdgeInsets.symmetric(horizontal: 16),
          textStyle: textTheme.labelLarge?.copyWith(
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        isDense: true,
        filled: true,
        floatingLabelBehavior: FloatingLabelBehavior.auto,
        fillColor: scheme.surface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 10,
        ),
        constraints: const BoxConstraints(minHeight: 44),
        border: inputBorder(border),
        enabledBorder: inputBorder(border),
        focusedBorder: inputBorder(scheme.primary, width: 1.5),
        hintStyle: textTheme.bodyMedium?.copyWith(
          color: scheme.onSurfaceVariant,
          fontSize: 14,
        ),
        labelStyle: textTheme.bodyMedium?.copyWith(
          color: scheme.onSurfaceVariant,
          fontSize: 14,
        ),
      ),
      dataTableTheme: DataTableThemeData(
        headingRowColor: WidgetStatePropertyAll(scheme.surfaceContainerHigh),
        headingTextStyle: textTheme.bodySmall?.copyWith(
          color: scheme.onSurfaceVariant,
          fontSize: 13,
          fontWeight: FontWeight.w700,
        ),
        dataTextStyle: textTheme.bodyMedium?.copyWith(
          color: scheme.onSurface,
          fontSize: 14,
        ),
        dividerThickness: 1,
        horizontalMargin: 20,
        columnSpacing: 24,
        headingRowHeight: 52,
        dataRowMinHeight: 52,
        dataRowMaxHeight: 64,
      ),
      scrollbarTheme: ScrollbarThemeData(
        thumbVisibility: const WidgetStatePropertyAll(true),
        thickness: const WidgetStatePropertyAll(4),
        thumbColor: WidgetStatePropertyAll(
          scheme.onSurfaceVariant.withValues(alpha: 0.7),
        ),
        trackVisibility: const WidgetStatePropertyAll(false),
      ),
    );
  }
}

String _sidebarLabel(AdminStrings strings, int index) => switch (index) {
  0 => strings.overview,
  1 => strings.stations,
  2 => strings.l10n.adminFaresLabel,
  3 => strings.l10n.adminSidebarMissingCoordinates,
  4 => strings.l10n.adminSidebarTrains,
  5 => strings.settings,
  _ => throw RangeError.value(index, 'index', 'No sidebar label at this index'),
};

class _AdminNavItem {
  const _AdminNavItem(this.path, this.icon);

  final String path;
  final IconData icon;
}

class _SidebarItem extends StatelessWidget {
  const _SidebarItem({
    required this.label,
    required this.icon,
    required this.collapsed,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool collapsed;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final content = Container(
      height: 46,
      margin: const EdgeInsets.only(bottom: 6),
      padding: EdgeInsets.symmetric(horizontal: collapsed ? 0 : 14),
      decoration: BoxDecoration(
        color: selected ? colors.secondaryContainer : Colors.transparent,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisAlignment: collapsed
            ? MainAxisAlignment.center
            : MainAxisAlignment.start,
        children: [
          Icon(
            icon,
            size: 20,
            color: selected
                ? colors.onSecondaryContainer
                : colors.onSurfaceVariant,
          ),
          if (!collapsed) ...[
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: selected
                      ? colors.onSecondaryContainer
                      : colors.onSurface,
                  fontSize: 14,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ),
          ],
        ],
      ),
    );
    return Tooltip(
      message: collapsed ? label : '',
      child: Semantics(
        button: true,
        selected: selected,
        label: label,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(10),
          child: content,
        ),
      ),
    );
  }
}
