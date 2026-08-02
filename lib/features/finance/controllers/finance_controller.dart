import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../core/database/app_database.dart';
import '../../../shared/constants/activity_constants.dart';
import '../../../shared/providers/activity_provider.dart';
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
/// As of Chat 3, it's also the single place Finance writes to
/// ActivityLog — same reasoning, one owner for one kind of side effect.
class FinanceController {
  FinanceController(this.ref);

  final Ref ref;

  final Uuid _uuid = const Uuid();

  FinanceRepository get _repository => ref.read(financeRepositoryProvider);

  // ---------------- Accounts ----------------

  Future<void> createAccount({
    required String name,
    double openingBalance = 0,
    String currency = 'INR',
  }) async {
    final id = _uuid.v4();
    final trimmedName = name.trim();

    final companion = AccountsCompanion.insert(
      id: id,
      name: trimmedName,
      balance: Value(openingBalance),
      currency: Value(currency),
      createdAt: DateTime.now(),
    );

    await _repository.insertAccount(companion);

    await logActivity(
      ref,
      entityType: EntityTypes.account,
      entityId: id,
      action: ActivityActions.accountCreated,
      message: "Account '$trimmedName' created",
    );

    _refreshAll();
  }

  Future<void> updateAccount({
    required Account account,
    required String name,
    required String currency,
  }) async {
    final trimmedName = name.trim();

    final updated = account.copyWith(
      name: trimmedName,
      currency: currency.trim(),
    );

    await _repository.updateAccount(updated);

    await logActivity(
      ref,
      entityType: EntityTypes.account,
      entityId: account.id,
      action: ActivityActions.accountUpdated,
      message: "Account '$trimmedName' updated",
    );

    _refreshAll();
  }

  Future<void> deleteAccount(String id) async {
    final account = await _repository.getAccount(id);

    await _repository.deleteAccount(id);

    await logActivity(
      ref,
      entityType: EntityTypes.account,
      entityId: id,
      action: ActivityActions.accountDeleted,
      message: "Account '${account?.name ?? 'Unknown'}' deleted",
    );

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
    final id = _uuid.v4();
    final trimmedCategory = category.trim();

    final companion = TransactionsCompanion.insert(
      id: id,
      accountId: accountId,
      amount: amount,
      category: trimmedCategory,
      note: Value(note),
      date: date,
    );

    await _repository.insertTransaction(companion);

    await _applyBalanceDelta(accountId: accountId, delta: amount);

    final direction = amount >= 0 ? 'Income' : 'Expense';

    await logActivity(
      ref,
      entityType: EntityTypes.transaction,
      entityId: id,
      action: ActivityActions.transactionAdded,
      message:
          "$direction '$trimmedCategory' recorded (${amount.abs().toStringAsFixed(2)})",
    );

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

    final trimmedCategory = category.trim();

    final updated = transaction.copyWith(
      accountId: accountId,
      amount: amount,
      category: trimmedCategory,
      note: Value(note),
      date: date,
    );

    await _repository.updateTransaction(updated);

    // Apply the new transaction's effect on its (possibly new) account.
    await _applyBalanceDelta(accountId: accountId, delta: amount);

    await logActivity(
      ref,
      entityType: EntityTypes.transaction,
      entityId: transaction.id,
      action: ActivityActions.transactionUpdated,
      message: "Transaction '$trimmedCategory' updated",
    );

    _refreshAll();
  }

  Future<void> deleteTransaction(Transaction transaction) async {
    await _repository.deleteTransaction(transaction.id);

    await _applyBalanceDelta(
      accountId: transaction.accountId,
      delta: -transaction.amount,
    );

    await logActivity(
      ref,
      entityType: EntityTypes.transaction,
      entityId: transaction.id,
      action: ActivityActions.transactionDeleted,
      message: "Transaction '${transaction.category}' deleted",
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
    ref.invalidate(recentActivityProvider);
  }
}