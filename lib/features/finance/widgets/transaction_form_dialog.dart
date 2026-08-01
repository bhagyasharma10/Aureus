import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../../shared/providers/finance_provider.dart';
import '../controllers/finance_controller.dart';

enum _TxnDirection { income, expense }

class TransactionFormDialog extends ConsumerStatefulWidget {
  const TransactionFormDialog({super.key, this.transaction});

  final Transaction? transaction;

  static Future<void> show(
    BuildContext context, {
    Transaction? transaction,
  }) {
    return showDialog(
      context: context,
      builder: (_) => TransactionFormDialog(transaction: transaction),
    );
  }

  @override
  ConsumerState<TransactionFormDialog> createState() =>
      _TransactionFormDialogState();
}

class _TransactionFormDialogState
    extends ConsumerState<TransactionFormDialog> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _amountController;
  late final TextEditingController _categoryController;
  late final TextEditingController _noteController;

  String? _accountId;
  DateTime _date = DateTime.now();
  _TxnDirection _direction = _TxnDirection.expense;

  bool _saving = false;

  bool get _isEditing => widget.transaction != null;

  @override
  void initState() {
    super.initState();

    final transaction = widget.transaction;

    _amountController = TextEditingController(
      text: transaction != null ? transaction.amount.abs().toString() : '',
    );
    _categoryController = TextEditingController(
      text: transaction?.category ?? '',
    );
    _noteController = TextEditingController(text: transaction?.note ?? '');

    if (transaction != null) {
      _accountId = transaction.accountId;
      _date = transaction.date;
      _direction = transaction.amount >= 0
          ? _TxnDirection.income
          : _TxnDirection.expense;
    }
  }

  @override
  void dispose() {
    _amountController.dispose();
    _categoryController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final selected = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );

    if (selected == null) return;

    setState(() => _date = selected);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    if (_accountId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Select an account')),
      );
      return;
    }

    setState(() => _saving = true);

    final rawAmount = double.tryParse(_amountController.text.trim()) ?? 0;
    final signedAmount = _direction == _TxnDirection.expense
        ? -rawAmount.abs()
        : rawAmount.abs();

    final controller = ref.read(financeControllerProvider);
    final note = _noteController.text.trim().isEmpty
        ? null
        : _noteController.text.trim();

    if (_isEditing) {
      await controller.updateTransaction(
        transaction: widget.transaction!,
        accountId: _accountId!,
        amount: signedAmount,
        category: _categoryController.text,
        note: note,
        date: _date,
      );
    } else {
      await controller.createTransaction(
        accountId: _accountId!,
        amount: signedAmount,
        category: _categoryController.text,
        note: note,
        date: _date,
      );
    }

    if (!mounted) return;

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final accountsAsync = ref.watch(accountsProvider);

    return AlertDialog(
      title: Text(_isEditing ? 'Edit Transaction' : 'Add Transaction'),
      content: SizedBox(
        width: 450,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SegmentedButton<_TxnDirection>(
                  segments: const [
                    ButtonSegment(
                      value: _TxnDirection.expense,
                      label: Text('Expense'),
                      icon: Icon(Icons.arrow_upward),
                    ),
                    ButtonSegment(
                      value: _TxnDirection.income,
                      label: Text('Income'),
                      icon: Icon(Icons.arrow_downward),
                    ),
                  ],
                  selected: {_direction},
                  onSelectionChanged: (selection) {
                    setState(() => _direction = selection.first);
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _amountController,
                  decoration: const InputDecoration(labelText: 'Amount'),
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  validator: (value) {
                    final parsed = double.tryParse((value ?? '').trim());
                    if (parsed == null || parsed <= 0) {
                      return 'Enter a valid amount';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                accountsAsync.when(
                  data: (accounts) {
                    if (accounts.isEmpty) {
                      return const Text(
                        'Create an account first before adding transactions.',
                      );
                    }

                    _accountId ??= accounts.first.id;

                    return DropdownButtonFormField<String>(
                      initialValue: _accountId,
                      decoration:
                          const InputDecoration(labelText: 'Account'),
                      items: accounts
                          .map(
                            (account) => DropdownMenuItem(
                              value: account.id,
                              child: Text(account.name),
                            ),
                          )
                          .toList(),
                      onChanged: (value) =>
                          setState(() => _accountId = value),
                    );
                  },
                  loading: () =>
                      const LinearProgressIndicator(minHeight: 2),
                  error: (_, _) => const Text('Unable to load accounts.'),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _categoryController,
                  decoration: const InputDecoration(labelText: 'Category'),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Enter a category';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _noteController,
                  decoration: const InputDecoration(labelText: 'Note'),
                  maxLines: 2,
                ),
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: _saving ? null : _pickDate,
                  icon: const Icon(Icons.calendar_today),
                  label: Text('${_date.day}/${_date.month}/${_date.year}'),
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _saving ? null : _save,
          child: Text(_isEditing ? 'Update' : 'Create'),
        ),
      ],
    );
  }
}