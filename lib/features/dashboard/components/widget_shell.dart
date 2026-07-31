import 'package:flutter/material.dart';

import '../../../core/theme/design_tokens/app_elevation.dart';
import '../../../core/theme/design_tokens/app_radius.dart';
import '../../../core/theme/design_tokens/app_spacing.dart';

class WidgetShell extends StatelessWidget {
  const WidgetShell({
    super.key,
    required this.title,
    required this.child,
    this.actions,
  });

  final String title;
  final Widget child;
  final List<Widget>? actions;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      elevation: AureusElevation.sm,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadius.card,
      ),
      child: Padding(
        padding: const EdgeInsets.all(
          AppSpacing.lg,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: theme.textTheme.titleLarge,
                  ),
                ),
                if (actions != null)
                  ...actions!,
              ],
            ),

            const SizedBox(
              height: AppSpacing.md,
            ),

            Expanded(
              child: child,
            ),
          ],
        ),
      ),
    );
  }
}