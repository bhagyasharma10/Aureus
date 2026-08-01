import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/design_tokens/app_colors.dart';
import '../../../core/theme/design_tokens/app_spacing.dart';
import '../../../shared/providers/finance_provider.dart';
import '../../../shared/widgets/statistic_card.dart';

/// Version-1 summary row.
///
/// The frozen Finance spec calls for Budget Remaining and Savings Progress
/// cards, but Budgets/Savings Goals are not implemented yet (a later
/// chat). Until then this shows the figures that already exist:
/// current balance, this month's income/spending, and account count.
class FinanceSummaryCards extends ConsumerWidget {
  const FinanceSummaryCards({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final totalBalance = ref.watch(totalBalanceProvider);
    final monthlySummary = ref.watch(monthlySummaryProvider);
    final accounts = ref.watch(accountsProvider);

    return Wrap(
      spacing: AppSpacing.lg,
      runSpacing: AppSpacing.lg,
      children: [
        totalBalance.when(
          data: (value) => StatisticCard(
            title: 'Current Balance',
            value: value.toStringAsFixed(2),
            icon: Icons.account_balance_wallet_outlined,
          ),
          loading: () => const _LoadingCard(title: 'Current Balance'),
          error: (_, __) => const _ErrorCard(title: 'Current Balance'),
        ),
        monthlySummary.when(
          data: (value) => StatisticCard(
            title: 'This Month Income',
            value: value.income.toStringAsFixed(2),
            icon: Icons.trending_up,
            color: AppColors.success,
          ),
          loading: () => const _LoadingCard(title: 'This Month Income'),
          error: (_, __) => const _ErrorCard(title: 'This Month Income'),
        ),
        monthlySummary.when(
          data: (value) => StatisticCard(
            title: 'This Month Spending',
            value: value.expense.abs().toStringAsFixed(2),
            icon: Icons.trending_down,
            color: AppColors.error,
          ),
          loading: () => const _LoadingCard(title: 'This Month Spending'),
          error: (_, __) => const _ErrorCard(title: 'This Month Spending'),
        ),
        accounts.when(
          data: (value) => StatisticCard(
            title: 'Accounts',
            value: value.length.toString(),
            icon: Icons.account_balance_outlined,
          ),
          loading: () => const _LoadingCard(title: 'Accounts'),
          error: (_, __) => const _ErrorCard(title: 'Accounts'),
        ),
      ],
    );
  }
}

class _LoadingCard extends StatelessWidget {
  const _LoadingCard({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return StatisticCard(
      title: title,
      value: '...',
      icon: Icons.hourglass_empty,
    );
  }
}

class _ErrorCard extends StatelessWidget {
  const _ErrorCard({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return StatisticCard(
      title: title,
      value: '--',
      icon: Icons.error_outline,
      color: AppColors.error,
    );
  }
}