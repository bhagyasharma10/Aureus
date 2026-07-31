import 'package:flutter/material.dart';

import '../../../dashboard/providers/dashboard_provider.dart';
import '../../../core/theme/design_tokens/app_spacing.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'widget_shell.dart';

class DashboardGrid extends ConsumerWidget {
  const DashboardGrid({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.watch(
      dashboardControllerProvider,
    );

    final widgets = controller.widgets.where(
      (widget) => widget.enabled,
    ).toList();

    return LayoutBuilder(
      builder: (context, constraints) {
        int crossAxisCount = 1;

        if (constraints.maxWidth >= 1500) {
          crossAxisCount = 4;
        } else if (constraints.maxWidth >= 1200) {
          crossAxisCount = 3;
        } else if (constraints.maxWidth >= 700) {
          crossAxisCount = 2;
        }

        if (widgets.isEmpty) {
          return const Center(
            child: Text(
              'No dashboard widgets registered.',
            ),
          );
        }

        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: widgets.length,
          gridDelegate:
              SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            crossAxisSpacing: AppSpacing.lg,
            mainAxisSpacing: AppSpacing.lg,
            childAspectRatio: 1.5,
          ),
          itemBuilder: (context, index) {
            final widgetData = widgets[index];

            return WidgetShell(
              title: widgetData.title,
              child: widgetData.builder(context),
            );
          },
        );
      },
    );
  }
}