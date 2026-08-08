import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'app_shell.dart';

/// Mobile bottom navigation (Chat 11 responsive audit).
///
/// Shows the three highest-priority destinations plus a "More"
/// destination that opens a bottom sheet listing the rest. Matches the
/// frozen Responsive Layout System spec's mobile pattern: bottom nav +
/// overflow for secondary modules, rather than cramming all six
/// top-level sections into one bar.
class AppBottomNav extends StatelessWidget {
  const AppBottomNav({
    super.key,
    required this.location,
    required this.primaryItems,
    required this.overflowItems,
  });

  final String location;
  final List<NavItem> primaryItems;
  final List<NavItem> overflowItems;

  bool get _isOverflowActive =>
      overflowItems.any((item) => item.path == location);

  void _openOverflow(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      builder: (sheetContext) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: overflowItems.map((item) {
              final selected = item.path == location;
              return ListTile(
                leading: Icon(selected ? item.selectedIcon : item.icon),
                title: Text(item.label),
                selected: selected,
                onTap: () {
                  Navigator.pop(sheetContext);
                  context.go(item.path);
                },
              );
            }).toList(),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final activeIndex =
        primaryItems.indexWhere((item) => item.path == location);

    final destinations = [
      ...primaryItems.map(
        (item) => NavigationDestination(
          icon: Icon(item.icon),
          selectedIcon: Icon(item.selectedIcon),
          label: item.label,
        ),
      ),
      const NavigationDestination(
        icon: Icon(Icons.more_horiz),
        label: 'More',
      ),
    ];

    // If the active route lives in the overflow set, land the
    // NavigationBar's selection on the "More" slot so it visibly
    // highlights, rather than defaulting to index 0.
    final selectedIndex = activeIndex >= 0
        ? activeIndex
        : (_isOverflowActive ? primaryItems.length : 0);

    return NavigationBar(
      selectedIndex: selectedIndex,
      destinations: destinations,
      onDestinationSelected: (index) {
        if (index == primaryItems.length) {
          _openOverflow(context);
          return;
        }
        context.go(primaryItems[index].path);
      },
    );
  }
}