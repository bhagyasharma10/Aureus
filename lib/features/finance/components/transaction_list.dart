import 'package:flutter/material.dart';

import '../../../core/database/app_database.dart';
import 'transaction_card.dart';

class TransactionList extends StatelessWidget {
  const TransactionList({
    super.key,
    required this.transactions,
    required this.accountNameFor,
    required this.onEdit,
    required this.onDelete,
  });

  final List<Transaction> transactions;
  final String Function(String accountId) accountNameFor;
  final ValueChanged<Transaction> onEdit;
  final ValueChanged<Transaction> onDelete;

  @override
  Widget build(BuildContext context) {
    if (transactions.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.receipt_long_outlined, size: 72),
            SizedBox(height: 16),
            Text(
              'No transactions found',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
            SizedBox(height: 8),
            Text('Add a transaction using the button above.'),
          ],
        ),
      );
    }

    return ListView.builder(
      itemCount: transactions.length,
      itemBuilder: (context, index) {
        final transaction = transactions[index];

        return TransactionCard(
          transaction: transaction,
          accountName: accountNameFor(transaction.accountId),
          onEdit: () => onEdit(transaction),
          onDelete: () => onDelete(transaction),
        );
      },
    );
  }
}