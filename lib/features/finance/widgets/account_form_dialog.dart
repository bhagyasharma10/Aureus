import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../controllers/finance_controller.dart';

class AccountFormDialog extends ConsumerStatefulWidget {
  const AccountFormDialog({super.key, this.account});

  final Account? account;

  static Future<void> show(BuildContext context, {Account? account}) {
    return showDialog(
      context: context,
      builder: (_) => AccountFormDialog(account: account),
    );
  }

  @override
  ConsumerState<AccountFormDialog> createState() =>
      _AccountFormDialogState();
}

class _AccountFormDialogState extends ConsumerState<AccountFormDialog> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameController;
  late final TextEditingController _balanceController;
  late final TextEditingController _currencyController;

  bool _saving = false;

  bool get _isEditing => widget.account != null;

  @override
  void initState() {
    super.initState();

    final account = widget.account;

    _nameController = TextEditingController(text: account?.name ?? '');
    _balanceController = TextEditingController(
      text: account != null ? account.balance.toString() : '0',
    );
    _currencyController = TextEditingController(
      text: account?.currency ?? 'INR',
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _balanceController.dispose();
    _currencyController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _saving = true);

    final controller = ref.read(financeControllerProvider);

    final currency = _currencyController.text.trim().isEmpty
        ? 'INR'
        : _currencyController.text.trim();

    if (_isEditing) {
      await controller.updateAccount(
        account: widget.account!,
        name: _nameController.text,
        currency: currency,
      );
    } else {
      await controller.createAccount(
        name: _nameController.text,
        openingBalance:
            double.tryParse(_balanceController.text.trim()) ?? 0,
        currency: currency,
      );
    }

    if (!mounted) return;

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(_isEditing ? 'Edit Account' : 'Add Account'),
      content: SizedBox(
        width: 420,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: _nameController,
                  decoration:
                      const InputDecoration(labelText: 'Account Name'),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Enter an account name';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                if (!_isEditing) ...[
                  TextFormField(
                    controller: _balanceController,
                    decoration: const InputDecoration(
                      labelText: 'Opening Balance',
                    ),
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
                TextFormField(
                  controller: _currencyController,
                  decoration: const InputDecoration(labelText: 'Currency'),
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