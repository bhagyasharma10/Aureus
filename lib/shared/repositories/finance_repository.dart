import '../../core/database/app_database.dart';

class FinanceRepository {
  FinanceRepository(this._database);

  final AppDatabase _database;

  // ---------------- Accounts ----------------

  Future<List<Account>> getAccounts() {
    return _database.select(_database.accounts).get();
  }

  Future<Account?> getAccount(String id) {
    return (_database.select(_database.accounts)
          ..where((a) => a.id.equals(id)))
        .getSingleOrNull();
  }

  Future<void> insertAccount(
    AccountsCompanion account,
  ) async {
    await _database.into(_database.accounts).insert(account);
  }

  Future<void> updateAccount(
    Account account,
  ) async {
    await _database.update(_database.accounts).replace(account);
  }

  Future<void> deleteAccount(
    String id,
  ) async {
    await (_database.delete(_database.accounts)
          ..where((a) => a.id.equals(id)))
        .go();
  }

  // ---------------- Transactions ----------------

  Future<List<Transaction>> getTransactions() {
    return _database.select(_database.transactions).get();
  }

  Future<void> insertTransaction(
    TransactionsCompanion transaction,
  ) async {
    await _database.into(_database.transactions).insert(transaction);
  }

  Future<void> updateTransaction(
    Transaction transaction,
  ) async {
    await _database
        .update(_database.transactions)
        .replace(transaction);
  }

  Future<void> deleteTransaction(
    String id,
  ) async {
    await (_database.delete(_database.transactions)
          ..where((t) => t.id.equals(id)))
        .go();
  }
}