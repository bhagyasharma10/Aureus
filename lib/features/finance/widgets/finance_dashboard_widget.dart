import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/design_tokens/app_colors.dart';
import '../../../core/theme/design_tokens/app_spacing.dart';
import '../../../shared/providers/finance_provider.dart';

/// Dashboard OS never owns Finance data (One Source of Truth) - this
/// widget only reads the same providers the Finance page uses and
/// renders a summary. It is registered with the Dashboard widget
/// registry rather than hardcoded into the Dashboard layout.
class FinanceDashboardWidget extends ConsumerWidget {
  const FinanceDashboardWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final totalBalance = ref.watch(totalBalanceProvider);
    final monthlySummary = ref.watch(monthlySummaryProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        totalBalance.when(
          data: (value) => Text(
            value.toStringAsFixed(2),
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          loading: () => const SizedBox(
            height: 24,
            width: 24,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
          error: (_, __) => const Text('--'),
        ),
        const SizedBox(height: AppSpacing.xxs),
        const Text('Current Balance'),
        const SizedBox(height: AppSpacing.md),
        monthlySummary.when(
          data: (value) => Row(
            children: [
              const Icon(
                Icons.trending_down,
                size: 16,
                color: AppColors.error,
              ),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  'Spent ${value.expense.abs().toStringAsFixed(2)} this month',
                  style: Theme.of(context).textTheme.bodySmall,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          loading: () => const SizedBox.shrink(),
          error: (_, __) => const SizedBox.shrink(),
        ),
        const Spacer(),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton(
            onPressed: () => context.go('/finance'),
            child: const Text('Open Finance'),
          ),
        ),
      ],
    );
  }
}