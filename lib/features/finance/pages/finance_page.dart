import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../../core/theme/design_tokens/app_breakpoints.dart';
import '../../../core/theme/design_tokens/app_spacing.dart';
import '../../../shared/providers/finance_provider.dart';
import '../components/account_list.dart';
import '../components/finance_summary_cards.dart';
import '../components/finance_toolbar.dart';
import '../components/transaction_list.dart';
import '../controllers/finance_controller.dart';
import '../widgets/account_form_dialog.dart';
import '../widgets/category_manager_dialog.dart';
import '../widgets/transaction_form_dialog.dart';

class FinancePage extends ConsumerWidget {
  const FinancePage({super.key});

  Future<void> _deleteAccount(
    BuildContext context,
    WidgetRef ref,
    Account account,
  ) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Delete Account'),
          content: Text(
            'Delete "${account.name}"?\n\n'
            'Existing transactions on this account will remain but will '
            'no longer be linked to a valid account.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (confirm != true) return;

    await ref.read(financeControllerProvider).deleteAccount(account.id);

    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Account deleted')),
      );
    }
  }

  Future<void> _deleteTransaction(
    BuildContext context,
    WidgetRef ref,
    Transaction transaction,
  ) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Delete Transaction'),
          content: Text(
            'Delete this "${transaction.category}" transaction?\n\n'
            'This action cannot be undone.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (confirm != true) return;

    await ref.read(financeControllerProvider).deleteTransaction(transaction);

    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Transaction deleted')),
      );
    }
  }

  List<Widget> _actions(BuildContext context) {
    final compact = !AureusBreakpoints.isDesktop(context) &&
        !AureusBreakpoints.isTablet(context);

    if (!compact) {
      return [
        Padding(
          padding: const EdgeInsets.only(right: 8),
          child: IconButton(
            onPressed: () => CategoryManagerDialog.show(context),
            icon: const Icon(Icons.sell_outlined),
            tooltip: 'Manage Categories',
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(right: 8),
          child: OutlinedButton.icon(
            onPressed: () => AccountFormDialog.show(context),
            icon: const Icon(Icons.add),
            label: const Text('Add Account'),
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(right: 16),
          child: FilledButton.icon(
            onPressed: () => TransactionFormDialog.show(context),
            icon: const Icon(Icons.add),
            label: const Text('Add Transaction'),
          ),
        ),
      ];
    }

    return [
      IconButton(
        onPressed: () => CategoryManagerDialog.show(context),
        icon: const Icon(Icons.sell_outlined),
        tooltip: 'Manage Categories',
      ),
      IconButton(
        onPressed: () => AccountFormDialog.show(context),
        icon: const Icon(Icons.add_card_outlined),
        tooltip: 'Add Account',
      ),
      Padding(
        padding: const EdgeInsets.only(right: 4),
        child: IconButton(
          onPressed: () => TransactionFormDialog.show(context),
          icon: const Icon(Icons.add),
          tooltip: 'Add Transaction',
        ),
      ),
    ];
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final accountsAsync = ref.watch(accountsProvider);
    final transactions = ref.watch(filteredTransactionsProvider);
    final selectedAccountId = ref.watch(selectedAccountProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Finance'),
        actions: _actions(context),
      ),
      body: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth >= 900;

            final accountsPanel = accountsAsync.when(
              data: (accounts) => AccountList(
                accounts: accounts,
                selectedAccountId: selectedAccountId,
                onSelect: (id) =>
                    ref.read(selectedAccountProvider.notifier).select(id),
                onEdit: (account) =>
                    AccountFormDialog.show(context, account: account),
                onDelete: (account) => _deleteAccount(context, ref, account),
              ),
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, _) => Center(child: Text(error.toString())),
            );

            String nameFor(List<Account> accounts, String id) {
              final match = accounts.where((a) => a.id == id).toList();
              return match.isEmpty ? 'Unknown Account' : match.first.name;
            }

            if (!isWide) {
              // Chat 11 fix (2nd pass): search/filter was previously
              // last in the stack, below Accounts and 4 stacked Summary
              // Cards -- on a phone that pushed it hundreds of pixels
              // down, effectively "at the bottom" even though it wasn't
              // literally the final widget. Search now comes first,
              // directly under the AppBar, matching how search behaves
              // everywhere else in Aureus (Tasks, Documents).
              return SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const FinanceToolbar(),
                    const SizedBox(height: AppSpacing.lg),
                    const FinanceSummaryCards(),
                    const SizedBox(height: AppSpacing.lg),
                    accountsPanel,
                    const SizedBox(height: AppSpacing.md),
                    accountsAsync.when(
                      data: (accounts) => TransactionList(
                        transactions: transactions,
                        accountNameFor: (id) => nameFor(accounts, id),
                        onEdit: (t) =>
                            TransactionFormDialog.show(context, transaction: t),
                        onDelete: (t) => _deleteTransaction(context, ref, t),
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                      ),
                      loading: () =>
                          const Center(child: CircularProgressIndicator()),
                      error: (error, _) => Center(child: Text(error.toString())),
                    ),
                  ],
                ),
              );
            }

            final transactionsPanel = Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const FinanceSummaryCards(),
                const SizedBox(height: AppSpacing.lg),
                const FinanceToolbar(),
                const SizedBox(height: AppSpacing.md),
                Expanded(
                  child: accountsAsync.when(
                    data: (accounts) => TransactionList(
                      transactions: transactions,
                      accountNameFor: (id) => nameFor(accounts, id),
                      onEdit: (t) =>
                          TransactionFormDialog.show(context, transaction: t),
                      onDelete: (t) => _deleteTransaction(context, ref, t),
                    ),
                    loading: () =>
                        const Center(child: CircularProgressIndicator()),
                    error: (error, _) => Center(child: Text(error.toString())),
                  ),
                ),
              ],
            );

            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 320,
                  child: SingleChildScrollView(child: accountsPanel),
                ),
                const SizedBox(width: AppSpacing.lg),
                Expanded(child: transactionsPanel),
              ],
            );
          },
        ),
      ),
    );
  }
}