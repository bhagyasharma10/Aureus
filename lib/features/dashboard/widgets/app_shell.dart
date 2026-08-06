import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/design_tokens/app_colors.dart';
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

class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.location, required this.child});

  final String location;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final selectedIndex = aureusNavItems.indexWhere(
      (item) => item.path == location,
    );

    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: Row(
        children: [
          AppSidebar(
            selectedIndex: selectedIndex < 0 ? 0 : selectedIndex,
            items: aureusNavItems,
            onSelected: (index) => context.go(aureusNavItems[index].path),
          ),
          const VerticalDivider(width: 1),
          // Chat 10: page content now sits at Level 1 (pageDark/pageLight),
          // visually distinct from the Level 0 shell background behind the
          // sidebar and the Level 2 cards inside it.
          Expanded(
            child: Container(
              color: isDark ? AppColors.pageDark : AppColors.pageLight,
              child: child,
            ),
          ),
        ],
      ),
    );
  }
}