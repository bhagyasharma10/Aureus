import 'package:flutter/material.dart';

import '../../../core/database/app_database.dart';
import '../../../core/theme/design_tokens/app_spacing.dart';
import 'account_card.dart';

class AccountList extends StatelessWidget {
  const AccountList({
    super.key,
    required this.accounts,
    required this.selectedAccountId,
    required this.onSelect,
    required this.onEdit,
    required this.onDelete,
  });

  final List<Account> accounts;
  final String? selectedAccountId;
  final ValueChanged<String?> onSelect;
  final ValueChanged<Account> onEdit;
  final ValueChanged<Account> onDelete;

  @override
  Widget build(BuildContext context) {
    if (accounts.isEmpty) {
      return const Card(
        child: Padding(
          padding: EdgeInsets.all(AppSpacing.xl),
          child: Column(
            children: [
              Icon(Icons.account_balance_wallet_outlined, size: 48),
              SizedBox(height: AppSpacing.sm),
              Text(
                'No accounts yet.',
                style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
              ),
              SizedBox(height: AppSpacing.xxs),
              Text('Create your first account to start tracking money.'),
            ],
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _AllAccountsTile(
          selected: selectedAccountId == null,
          onTap: () => onSelect(null),
        ),
        const SizedBox(height: AppSpacing.sm),
        ...accounts.map(
          (account) => Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: AccountCard(
              account: account,
              selected: selectedAccountId == account.id,
              onTap: () => onSelect(account.id),
              onEdit: () => onEdit(account),
              onDelete: () => onDelete(account),
            ),
          ),
        ),
      ],
    );
  }
}

class _AllAccountsTile extends StatelessWidget {
  const _AllAccountsTile({required this.selected, required this.onTap});

  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      child: ListTile(
        selected: selected,
        onTap: onTap,
        leading: const Icon(Icons.dashboard_outlined),
        title: const Text('All Accounts'),
      ),
    );
  }
}