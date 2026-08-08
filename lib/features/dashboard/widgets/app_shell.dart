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
/// "More". Kept here, next to the master nav list it's derived from,
/// rather than inside AppBottomNav.
const List<String> _mobilePrimaryPaths = ['/', '/tasks', '/finance'];

/// Responsive app shell (Chat 11 audit).
///
/// Three breakpoint-driven layouts, matching the frozen Responsive
/// Layout System spec (Document 04):
/// - Desktop (>=1200px): persistent NavigationRail sidebar, unchanged
///   from Chat 1.
/// - Tablet (900-1199px): hidden-by-default Drawer, opened via the
///   standard Material left-edge swipe gesture.
/// - Mobile (<900px): bottom navigation bar with the three
///   highest-priority destinations plus a "More" sheet for the rest.
///
/// No breakpoint adds its own outer AppBar. Every feature page already
/// renders its own full AppBar with page-specific actions (e.g. "Add
/// Task"); a second shell-level AppBar would duplicate titles. This
/// matches pre-existing desktop behaviour, where AppShell has never
/// rendered an AppBar -- Dashboard (which has no AppBar of its own)
/// stays title-less on every breakpoint, not just desktop. That gap is
/// pre-existing and not addressed by this pass.
///
/// Known follow-up, not done here: the tablet Drawer currently has no
/// visible menu icon, only the edge-swipe gesture opens it.
class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.location, required this.child});

  final String location;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final pageColor = isDark ? AppColors.pageDark : AppColors.pageLight;

    if (AureusBreakpoints.isDesktop(context)) {
      final selectedIndex =
          aureusNavItems.indexWhere((item) => item.path == location);

      return Scaffold(
        body: Row(
          children: [
            AppSidebar(
              selectedIndex: selectedIndex < 0 ? 0 : selectedIndex,
              items: aureusNavItems,
              onSelected: (index) => context.go(aureusNavItems[index].path),
            ),
            const VerticalDivider(width: 1),
            Expanded(child: Container(color: pageColor, child: child)),
          ],
        ),
      );
    }

    if (AureusBreakpoints.isTablet(context)) {
      return Scaffold(
        drawer: AppNavDrawer(location: location, items: aureusNavItems),
        body: Container(color: pageColor, child: child),
      );
    }

    final primaryItems = aureusNavItems
        .where((item) => _mobilePrimaryPaths.contains(item.path))
        .toList();
    final overflowItems = aureusNavItems
        .where((item) => !_mobilePrimaryPaths.contains(item.path))
        .toList();

    return Scaffold(
      body: Container(color: pageColor, child: child),
      bottomNavigationBar: AppBottomNav(
        location: location,
        primaryItems: primaryItems,
        overflowItems: overflowItems,
      ),
    );
  }
}