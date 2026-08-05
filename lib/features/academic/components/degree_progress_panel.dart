import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/design_tokens/app_colors.dart';
import '../../../core/theme/design_tokens/app_radius.dart';
import '../../../core/theme/design_tokens/app_spacing.dart';
import '../../../shared/providers/academic_provider.dart';

/// Simplified degree-progress view. See the doc-comment on
/// [degreeProgressProvider] for why this shows ECTS totals and
/// assignment/exam completion rather than a true requirement-group
/// breakdown -- that model doesn't exist in this project yet.
class DegreeProgressPanel extends ConsumerWidget {
  const DegreeProgressPanel({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stats = ref.watch(degreeProgressProvider);
    final theme = Theme.of(context);

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Card(
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: AppRadius.card,
              side: BorderSide(color: theme.dividerColor),
            ),
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Credits', style: theme.textTheme.titleMedium),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    '${stats.totalCredits.toStringAsFixed(1)} ECTS',
                    style: theme.textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xxs),
                  Text('across ${stats.totalCourses} course(s)'),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Card(
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: AppRadius.card,
              side: BorderSide(color: theme.dividerColor),
            ),
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Assignments & Exams',
                    style: theme.textTheme.titleMedium,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  if (stats.totalAssignmentsAndExams == 0)
                    const Text('No assignments or exams scheduled yet.')
                  else ...[
                    LinearProgressIndicator(
                      value: stats.completionRatio,
                      minHeight: 8,
                      backgroundColor:
                          AppColors.primary.withValues(alpha: 0.12),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      '${stats.completedAssignmentsAndExams} of '
                      '${stats.totalAssignmentsAndExams} completed '
                      '(${(stats.completionRatio * 100).toStringAsFixed(0)}%)',
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}