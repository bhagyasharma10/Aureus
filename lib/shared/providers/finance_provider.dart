import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/database/app_database.dart';
import '../../core/database/database_provider.dart';
import '../repositories/finance_repository.dart';

final financeRepositoryProvider =
    Provider<FinanceRepository>((ref) {
  return FinanceRepository(
    ref.watch(databaseProvider),
  );
});

final accountsProvider =
    FutureProvider<List<Account>>((ref) async {
  return ref
      .watch(financeRepositoryProvider)
      .getAccounts();
});

final transactionsProvider =
    FutureProvider<List<Transaction>>((ref) async {
  return ref
      .watch(financeRepositoryProvider)
      .getTransactions();
});