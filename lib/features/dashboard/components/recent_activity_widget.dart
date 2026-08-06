import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../../core/theme/design_tokens/app_colors.dart';
import '../../../core/theme/design_tokens/app_spacing.dart';
import '../../../shared/constants/activity_constants.dart';
import '../../../shared/providers/activity_provider.dart';

class RecentActivityWidget extends ConsumerWidget {
  const RecentActivityWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final activityAsync = ref.watch(recentActivityProvider);

    return activityAsync.when(
      data: (items) {
        if (items.isEmpty) {
          return const _EmptyState();
        }

        // Chat 10 fix: this widget lives inside an Expanded cell in
        // WidgetShell, which gives it a real bounded height. The old
        // shrinkWrap:true + NeverScrollableScrollPhysics combination
        // made that bounded space non-scrollable, so anything past the
        // visible cut-off was simply unreachable. A normal ListView
        // inside that bounded box scrolls correctly.
        return ListView.separated(
          itemCount: items.length,
          separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.xs),
          itemBuilder: (context, index) => _ActivityRow(entry: items[index]),
        );
      },
      loading: () => const Center(
        child: Padding(
          padding: EdgeInsets.all(AppSpacing.md),
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
      ),
      error: (error, _) => Center(
        child: Text(
          'Unable to load recent activity.',
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: AppSpacing.md),
      child: Text('Nothing has happened yet. Start by creating a task.'),
    );
  }
}

class _ActivityRow extends StatelessWidget {
  const _ActivityRow({required this.entry});

  final ActivityLog entry;

  IconData get _icon {
    switch (entry.entityType) {
      case EntityTypes.task:
        return Icons.task_alt;
      case EntityTypes.account:
        return Icons.account_balance_wallet_outlined;
      case EntityTypes.transaction:
        return Icons.receipt_long_outlined;
      default:
        return Icons.circle_outlined;
    }
  }

  Color get _color {
    if (entry.action.endsWith('DELETED')) return AppColors.error;
    if (entry.action.endsWith('CREATED') ||
        entry.action.endsWith('ADDED') ||
        entry.action.endsWith('COMPLETED')) {
      return AppColors.success;
    }
    return AppColors.info;
  }

  String get _relativeTime {
    final diff = DateTime.now().difference(entry.createdAt);
    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    if (diff.inDays < 7) return '${diff.inDays}d ago';
    final date = entry.createdAt;
    return '${date.day}/${date.month}/${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CircleAvatar(
          radius: 14,
          backgroundColor: _color.withValues(alpha: 0.12),
          child: Icon(_icon, size: 14, color: _color),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Text(
            entry.message,
            style: theme.textTheme.bodyMedium,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        const SizedBox(width: AppSpacing.xs),
        Text(
          _relativeTime,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.outline,
          ),
        ),
      ],
    );
  }
}