import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'app_shell.dart';

/// Tablet navigation drawer (Chat 11 responsive audit).
///
/// Implements the frozen Responsive Layout System's tablet pattern:
/// sidebar hidden by default, opened via the standard Material
/// left-edge swipe gesture (no outer AppBar exists at this breakpoint
/// to host a visible menu icon -- see AppShell's doc comment), and
/// closes automatically once a selection is made.
class AppNavDrawer extends StatelessWidget {
  const AppNavDrawer({
    super.key,
    required this.location,
    required this.items,
  });

  final String location;
  final List<NavItem> items;

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: SafeArea(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(16, 20, 16, 12),
              child: Text(
                'Aureus',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
              ),
            ),
            const Divider(height: 1),
            ...items.map((item) {
              final selected = item.path == location;
              return ListTile(
                leading: Icon(selected ? item.selectedIcon : item.icon),
                title: Text(item.label),
                selected: selected,
                onTap: () {
                  Navigator.pop(context);
                  context.go(item.path);
                },
              );
            }),
          ],
        ),
      ),
    );
  }
}