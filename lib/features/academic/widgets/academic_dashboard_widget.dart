import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/design_tokens/app_colors.dart';
import '../../../core/theme/design_tokens/app_spacing.dart';
import '../../../shared/providers/academic_provider.dart';

/// Dashboard OS never owns academic data (One Source of Truth) -- this
/// widget only reads the same providers the Academic page uses.
class AcademicDashboardWidget extends ConsumerWidget {
  const AcademicDashboardWidget({super.key});

  String _formatDateTime(DateTime dt) {
    return '${dt.day}/${dt.month} ${dt.hour.toString().padLeft(2, '0')}:'
        '${dt.minute.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final upcoming = ref.watch(upcomingAcademicEventsProvider);
    final assignmentsAndExams = ref.watch(assignmentsAndExamsProvider);

    final outstandingDeadlines =
        assignmentsAndExams.where((e) => !e.completed).length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '$outstandingDeadlines',
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        const SizedBox(height: AppSpacing.xxs),
        const Text('Assignments & exams outstanding'),
        const SizedBox(height: AppSpacing.md),
        if (upcoming.isEmpty)
          const Text('No upcoming academic events.')
        else ...[
          Row(
            children: [
              const Icon(
                Icons.event_outlined,
                size: 16,
                color: AppColors.primary,
              ),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  upcoming.first.title,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xxs),
          Text(
            _formatDateTime(upcoming.first.startTime),
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
        const Spacer(),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton(
            onPressed: () => context.go('/academic'),
            child: const Text('Open Academic'),
          ),
        ),
      ],
    );
  }
}