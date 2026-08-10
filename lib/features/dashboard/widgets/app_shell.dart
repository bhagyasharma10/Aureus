import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/design_tokens/app_breakpoints.dart';
import '../../../core/theme/design_tokens/app_colors.dart';
import 'app_bottom_nav.dart';
import 'app_nav_drawer.dart';
import 'app_sidebar.dart';

class NavItem {
  const NavItem({
    required this.path,
    required this.icon,
    required this.selectedIcon,
    required this.label,
  });

  final String path;
  final IconData icon;
  final IconData selectedIcon;
  final String label;
}

const List<NavItem> aureusNavItems = [
  NavItem(
    path: '/',
    icon: Icons.dashboard_outlined,
    selectedIcon: Icons.dashboard,
    label: 'Dashboard',
  ),
  NavItem(
    path: '/tasks',
    icon: Icons.task_outlined,
    selectedIcon: Icons.task,
    label: 'Tasks',
  ),
  NavItem(
    path: '/finance',
    icon: Icons.account_balance_wallet_outlined,
    selectedIcon: Icons.account_balance_wallet,
    label: 'Finance',
  ),
  NavItem(
    path: '/academic',
    icon: Icons.school_outlined,
    selectedIcon: Icons.school,
    label: 'Academic',
  ),
  NavItem(
    path: '/documents',
    icon: Icons.folder_outlined,
    selectedIcon: Icons.folder,
    label: 'Documents',
  ),
  NavItem(
    path: '/settings',
    icon: Icons.settings_outlined,
    selectedIcon: Icons.settings,
    label: 'Settings',
  ),
];

/// Mobile bottom nav shows these paths; everything else lives behind
/// "More".
const List<String> _mobilePrimaryPaths = ['/', '/tasks', '/finance'];

/// Exposes the tablet breakpoint's outer Scaffold key to AureusHeader
/// so it can open the nav drawer despite living inside a *different*,
/// inner Scaffold (each feature page still owns its own Scaffold for
/// its AppBar/body -- see AureusHeader's doc comment). Desktop and
/// mobile always pass null here, since neither breakpoint has a
/// drawer to open.
class AppShellScaffoldScope extends InheritedWidget {
  const AppShellScaffoldScope({
    super.key,
    required this.scaffoldKey,
    required super.child,
  });

  final GlobalKey<ScaffoldState>? scaffoldKey;

  static GlobalKey<ScaffoldState>? maybeOf(BuildContext context) {
    final scope =
        context.dependOnInheritedWidgetOfExactType<AppShellScaffoldScope>();
    return scope?.scaffoldKey;
  }

  @override
  bool updateShouldNotify(AppShellScaffoldScope oldWidget) =>
      oldWidget.scaffoldKey != scaffoldKey;
}

/// Responsive app shell (Chat 11 audit, header revisited Chat 12).
///
/// Three breakpoint-driven layouts, matching the frozen Responsive
/// Layout System spec. As of Chat 12, every feature page uses
/// AureusHeader as its own Scaffold's `appBar` instead of a plain
/// AppBar (the "Option B" decision) -- AppShell itself still adds no
/// shell-level AppBar, it only supplies the drawer key on tablet so
/// AureusHeader can render a working hamburger icon despite the
/// nested-Scaffold structure.
class AppShell extends StatefulWidget {
  const AppShell({super.key, required this.location, required this.child});

  final String location;
  final Widget child;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  // Lives on State (not rebuilt fresh every build like a local
  // GlobalKey would be) so the drawer's open/close identity stays
  // stable across route changes.
  final _tabletScaffoldKey = GlobalKey<ScaffoldState>();

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final pageColor = isDark ? AppColors.pageDark : AppColors.pageLight;

    if (AureusBreakpoints.isDesktop(context)) {
      final selectedIndex =
          aureusNavItems.indexWhere((item) => item.path == widget.location);

      return Scaffold(
        body: Row(
          children: [
            AppSidebar(
              selectedIndex: selectedIndex < 0 ? 0 : selectedIndex,
              items: aureusNavItems,
              onSelected: (index) => context.go(aureusNavItems[index].path),
            ),
            const VerticalDivider(width: 1),
            Expanded(
              child: AppShellScaffoldScope(
                scaffoldKey: null,
                child: Container(color: pageColor, child: widget.child),
              ),
            ),
          ],
        ),
      );
    }

    if (AureusBreakpoints.isTablet(context)) {
      return Scaffold(
        key: _tabletScaffoldKey,
        drawer:
            AppNavDrawer(location: widget.location, items: aureusNavItems),
        body: AppShellScaffoldScope(
          scaffoldKey: _tabletScaffoldKey,
          child: Container(color: pageColor, child: widget.child),
        ),
      );
    }

    final primaryItems = aureusNavItems
        .where((item) => _mobilePrimaryPaths.contains(item.path))
        .toList();
    final overflowItems = aureusNavItems
        .where((item) => !_mobilePrimaryPaths.contains(item.path))
        .toList();

    return Scaffold(
      body: AppShellScaffoldScope(
        scaffoldKey: null,
        child: Container(color: pageColor, child: widget.child),
      ),
      bottomNavigationBar: AppBottomNav(
        location: widget.location,
        primaryItems: primaryItems,
        overflowItems: overflowItems,
      ),
    );
  }
}