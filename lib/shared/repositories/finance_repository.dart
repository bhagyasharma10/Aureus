import 'package:drift/drift.dart';

import '../../core/database/app_database.dart';

class FinanceRepository {
  FinanceRepository(this._database);

  final AppDatabase _database;

  // ---------------- Accounts ----------------

  Future<List<Account>> getAccounts() {
    return (_database.select(_database.accounts)
          ..where((a) => a.deletedAt.isNull()))
        .get();
  }

  Future<Account?> getAccount(String id) {
    return (_database.select(_database.accounts)
          ..where((a) => a.id.equals(id)))
        .getSingleOrNull();
  }

  Future<void> insertAccount(AccountsCompanion account) async {
    await _database.into(_database.accounts).insert(account);
  }

  Future<void> updateAccount(Account account) async {
    await _database.update(_database.accounts).replace(account);
  }

  /// Soft delete (Chat 10, Rule 4). Existing transactions keep
  /// referencing the account id; the UI already falls back to "Unknown
  /// Account" for display, unchanged from before this chat.
  Future<void> deleteAccount(String id) async {
    await (_database.update(_database.accounts)
          ..where((a) => a.id.equals(id)))
        .write(AccountsCompanion(deletedAt: Value(DateTime.now())));
  }

  Future<void> restoreAccount(String id) async {
    await (_database.update(_database.accounts)
          ..where((a) => a.id.equals(id)))
        .write(const AccountsCompanion(deletedAt: Value(null)));
  }

  // ---------------- Transactions ----------------

  Future<List<Transaction>> getTransactions() {
    return _database.select(_database.transactions).get();
  }

  Future<void> insertTransaction(TransactionsCompanion transaction) async {
    await _database.into(_database.transactions).insert(transaction);
  }

  Future<void> updateTransaction(Transaction transaction) async {
    await _database.update(_database.transactions).replace(transaction);
  }

  Future<void> deleteTransaction(String id) async {
    await (_database.delete(_database.transactions)
          ..where((t) => t.id.equals(id)))
        .go();
  }
}