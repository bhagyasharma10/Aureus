import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/design_tokens/app_colors.dart';
import '../../../core/theme/design_tokens/app_spacing.dart';
import '../../../shared/providers/greeting_provider.dart';
import '../../../shared/providers/preference_provider.dart';
import 'app_shell.dart';

/// Shared top bar used by every feature page instead of a page-owned
/// plain AppBar (Chat 12 "Option B" decision -- see AppShell's doc
/// comment for why AppShell itself still adds no shell-level AppBar).
///
/// Carries: an optional tablet hamburger icon (via
/// AppShellScaffoldScope -- the drawer lives on a *different* Scaffold
/// than the one this AppBar sits in, since each page still owns its
/// own Scaffold), the page title (or a rotating greeting, Dashboard
/// only), any page-specific actions, and a persistent avatar that
/// navigates to Settings.
class AureusHeader extends StatelessWidget implements PreferredSizeWidget {
  const AureusHeader({
    super.key,
    required this.title,
    this.actions,
    this.bottom,
    this.showGreeting = false,
  });

  final String title;
  final List<Widget>? actions;
  final PreferredSizeWidget? bottom;

  /// Only Dashboard sets this. Every other page keeps its module name
  /// as the title -- the greeting is a "home" moment, not repeated
  /// everywhere.
  final bool showGreeting;

  @override
  Size get preferredSize =>
      Size.fromHeight(kToolbarHeight + (bottom?.preferredSize.height ?? 0));

  @override
  Widget build(BuildContext context) {
    final scaffoldKey = AppShellScaffoldScope.maybeOf(context);

    return Consumer(
      builder: (context, ref, _) {
        final greeting = ref.watch(greetingProvider);
        final photoPath = ref.watch(profilePhotoPathProvider);
        final hasPhoto = photoPath != null && File(photoPath).existsSync();

        return AppBar(
          automaticallyImplyLeading: false,
          leading: scaffoldKey != null
              ? IconButton(
                  icon: const Icon(Icons.menu),
                  tooltip: 'Open navigation',
                  onPressed: () => scaffoldKey.currentState?.openDrawer(),
                )
              : null,
          title: Text(showGreeting ? greeting : title),
          actions: [
            ...?actions,
            Padding(
              padding: const EdgeInsets.only(
                left: AppSpacing.xs,
                right: AppSpacing.sm,
              ),
              child: Tooltip(
                message: 'Settings',
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: () => context.go('/settings'),
                  child: CircleAvatar(
                    radius: 16,
                    backgroundColor:
                        AppColors.primary.withValues(alpha: 0.12),
                    backgroundImage:
                        hasPhoto ? FileImage(File(photoPath)) : null,
                    child: hasPhoto
                        ? null
                        : const Icon(
                            Icons.person_outline,
                            size: 18,
                            color: AppColors.primary,
                          ),
                  ),
                ),
              ),
            ),
          ],
          bottom: bottom,
        );
      },
    );
  }
}