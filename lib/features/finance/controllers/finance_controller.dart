import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../core/database/app_database.dart';
import '../../../shared/providers/finance_provider.dart';
import '../../../shared/repositories/finance_repository.dart';

final financeControllerProvider = Provider<FinanceController>((ref) {
  return FinanceController(ref);
});

/// Coordinates Finance repository writes.
///
/// The Account/Transaction schema keeps a running `balance` on Account
/// itself rather than computing it on read, so every write here that
/// touches a transaction amount must also apply the matching delta to
/// the owning account. This class is the single place that does that,
/// so no UI code ever needs to reason about balance math directly.
class FinanceController {
  FinanceController(this.ref);

  final Ref ref;

  final Uuid _uuid = const Uuid();

  FinanceRepository get _repository =>
      ref.read(financeRepositoryProvider);

  // ---------------- Accounts ----------------

  Future<void> createAccount({
    required String name,
    double openingBalance = 0,
    String currency = 'INR',
  }) async {
    final companion = AccountsCompanion.insert(
      id: _uuid.v4(),
      name: name.trim(),
      balance: Value(openingBalance),
      currency: Value(currency),
      createdAt: DateTime.now(),
    );

    await _repository.insertAccount(companion);

    _refreshAll();
  }

  Future<void> updateAccount({
    required Account account,
    required String name,
    required String currency,
  }) async {
    final updated = account.copyWith(
      name: name.trim(),
      currency: currency.trim(),
    );

    await _repository.updateAccount(updated);

    _refreshAll();
  }

  Future<void> deleteAccount(String id) async {
    await _repository.deleteAccount(id);

    _refreshAll();
  }

  // ---------------- Transactions ----------------

  /// Creates a transaction. [amount] should already carry the correct
  /// sign (positive = income, negative = expense).
  Future<void> createTransaction({
    required String accountId,
    required double amount,
    required String category,
    String? note,
    required DateTime date,
  }) async {
    final companion = TransactionsCompanion.insert(
      id: _uuid.v4(),
      accountId: accountId,
      amount: amount,
      category: category.trim(),
      note: Value(note),
      date: date,
    );

    await _repository.insertTransaction(companion);

    await _applyBalanceDelta(accountId: accountId, delta: amount);

    _refreshAll();
  }

  /// Updates a transaction, correctly moving the balance effect off the
  /// original account (if it changed) and onto the new one.
  Future<void> updateTransaction({
    required Transaction transaction,
    required String accountId,
    required double amount,
    required String category,
    String? note,
    required DateTime date,
  }) async {
    // Revert the old transaction's effect on its original account.
    await _applyBalanceDelta(
      accountId: transaction.accountId,
      delta: -transaction.amount,
    );

    final updated = transaction.copyWith(
      accountId: accountId,
      amount: amount,
      category: category.trim(),
      note: Value(note),
      date: date,
    );

    await _repository.updateTransaction(updated);

    // Apply the new transaction's effect on its (possibly new) account.
    await _applyBalanceDelta(accountId: accountId, delta: amount);

    _refreshAll();
  }

  Future<void> deleteTransaction(Transaction transaction) async {
    await _repository.deleteTransaction(transaction.id);

    await _applyBalanceDelta(
      accountId: transaction.accountId,
      delta: -transaction.amount,
    );

    _refreshAll();
  }

  Future<void> _applyBalanceDelta({
    required String accountId,
    required double delta,
  }) async {
    final account = await _repository.getAccount(accountId);

    if (account == null) return;

    final updated = account.copyWith(
      balance: account.balance + delta,
    );

    await _repository.updateAccount(updated);
  }

  void _refreshAll() {
    ref.invalidate(accountsProvider);
    ref.invalidate(transactionsProvider);
  }
}