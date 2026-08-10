import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../shared/providers/preference_provider.dart';
import '../../../shared/utils/compact_layout.dart';
import '../components/dashboard_grid.dart';

/// Chat 12: no longer renders its own DashboardHeader -- the greeting
/// now lives in AureusHeader, shared with every other page.
class DashboardLayout extends ConsumerWidget {
  const DashboardLayout({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final compact = ref.watch(compactModeProvider);

    return SingleChildScrollView(
      padding: pagePadding(compact: compact),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [DashboardGrid()],
      ),
    );
  }
}