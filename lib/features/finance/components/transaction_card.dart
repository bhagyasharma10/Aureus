import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../core/database/app_database.dart';
import '../../../core/theme/design_tokens/app_colors.dart';

class TransactionCard extends StatelessWidget {
  const TransactionCard({
    super.key,
    required this.transaction,
    required this.accountName,
    required this.onEdit,
    required this.onDelete,
  });

  final Transaction transaction;
  final String accountName;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  bool get _isIncome => transaction.amount >= 0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final amountColor = _isIncome ? AppColors.success : AppColors.error;
    final formattedDate = DateFormat('d MMM yyyy').format(transaction.date);

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: amountColor.withValues(alpha: 0.12),
          child: Icon(
            _isIncome ? Icons.arrow_downward : Icons.arrow_upward,
            color: amountColor,
          ),
        ),
        title: Text(transaction.category),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('$accountName - $formattedDate'),
            if (transaction.note != null &&
                transaction.note!.trim().isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  transaction.note!,
                  style: theme.textTheme.bodySmall,
                ),
              ),
          ],
        ),
        // Chat 11 fix: the amount used to sit in a plain Row next to
        // the overflow menu with no way to shrink -- on a narrow phone
        // a long amount could push past the trailing slot's width and
        // trigger the classic RenderFlex overflow warning. Wrapping it
        // in Flexible lets it ellipsize instead of overflowing.
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 90),
              child: Text(
                '${_isIncome ? '+' : ''}${transaction.amount.toStringAsFixed(2)}',
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.right,
                style: theme.textTheme.titleMedium?.copyWith(
                  color: amountColor,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            PopupMenuButton<String>(
              onSelected: (value) {
                switch (value) {
                  case 'edit':
                    onEdit();
                    break;
                  case 'delete':
                    onDelete();
                    break;
                }
              },
              itemBuilder: (context) => const [
                PopupMenuItem(
                  value: 'edit',
                  child: Row(
                    children: [
                      Icon(Icons.edit_outlined),
                      SizedBox(width: 12),
                      Text('Edit'),
                    ],
                  ),
                ),
                PopupMenuItem(
                  value: 'delete',
                  child: Row(
                    children: [
                      Icon(Icons.delete_outline),
                      SizedBox(width: 12),
                      Text('Delete'),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}