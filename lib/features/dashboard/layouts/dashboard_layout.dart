import 'package:flutter/material.dart';

import '../../../core/theme/design_tokens/app_spacing.dart';
import '../components/dashboard_grid.dart';
import '../components/dashboard_header.dart';

class DashboardLayout extends StatelessWidget {
  const DashboardLayout({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(
        AppSpacing.lg,
      ),
      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: const [
          DashboardHeader(
            title: 'Dashboard',
            subtitle:
                'Welcome back to Aureus.',
          ),

          SizedBox(
            height: AppSpacing.xl,
          ),

          DashboardGrid(),
        ],
      ),
    );
  }
}