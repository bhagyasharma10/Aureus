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
///
/// Each card is wrapped in a [SizedBox] with an explicit width before
/// being placed in the [Wrap]. `StatisticCard` contains an `Expanded`
/// internally, and a `Wrap` gives its children the *entire available
/// width* to measure against - so without a bounding SizedBox, every
/// card would claim the full row width and they'd stack one-per-line
/// instead of flowing side by side.
class FinanceSummaryCards extends ConsumerWidget {
  const FinanceSummaryCards({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final accountsAsync = ref.watch(accountsProvider);
    final totalBalance = ref.watch(totalBalanceProvider);
    final monthlySummary = ref.watch(monthlySummaryProvider);

    return LayoutBuilder(
      builder: (context, constraints) {
        final cardWidth = _cardWidth(constraints.maxWidth);

        return Wrap(
          spacing: AppSpacing.lg,
          runSpacing: AppSpacing.lg,
          children: [
            SizedBox(
              width: cardWidth,
              child: StatisticCard(
                title: 'Current Balance',
                value: totalBalance.toStringAsFixed(2),
                icon: Icons.account_balance_wallet_outlined,
              ),
            ),
            SizedBox(
              width: cardWidth,
              child: StatisticCard(
                title: 'This Month Income',
                value: monthlySummary.income.toStringAsFixed(2),
                icon: Icons.trending_up,
                color: AppColors.success,
              ),
            ),
            SizedBox(
              width: cardWidth,
              child: StatisticCard(
                title: 'This Month Spending',
                value: monthlySummary.expense.abs().toStringAsFixed(2),
                icon: Icons.trending_down,
                color: AppColors.error,
              ),
            ),
            SizedBox(
              width: cardWidth,
              child: accountsAsync.when(
                data: (accounts) => StatisticCard(
                  title: 'Accounts',
                  value: accounts.length.toString(),
                  icon: Icons.account_balance_outlined,
                ),
                loading: () => const StatisticCard(
                  title: 'Accounts',
                  value: '...',
                  icon: Icons.hourglass_empty,
                ),
                error: (_, _) => const StatisticCard(
                  title: 'Accounts',
                  value: '--',
                  icon: Icons.error_outline,
                  color: AppColors.error,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  /// Fits as many cards per row as will comfortably fit (up to 4),
  /// never going narrower than 220 logical pixels.
  double _cardWidth(double maxWidth) {
    const minCardWidth = 220.0;
    const spacing = AppSpacing.lg;

    final perRow = ((maxWidth + spacing) / (minCardWidth + spacing))
        .floor()
        .clamp(1, 4);

    final totalSpacing = spacing * (perRow - 1);
    final width = (maxWidth - totalSpacing) / perRow;

    return width < minCardWidth ? minCardWidth : width;
  }
}