import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/database/app_database.dart';
import '../../core/database/database_provider.dart';
import '../repositories/finance_repository.dart';

/// Repository

final financeRepositoryProvider =
    Provider<FinanceRepository>((ref) {
  return FinanceRepository(
    ref.watch(databaseProvider),
  );
});

/// Raw data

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

/// Transaction type filter

enum TransactionTypeFilter { all, income, expense }

class TransactionTypeFilterNotifier
    extends Notifier<TransactionTypeFilter> {
  @override
  TransactionTypeFilter build() => TransactionTypeFilter.all;

  void setFilter(TransactionTypeFilter filter) {
    state = filter;
  }
}

final transactionTypeFilterProvider = NotifierProvider<
    TransactionTypeFilterNotifier, TransactionTypeFilter>(
  TransactionTypeFilterNotifier.new,
);

/// Transaction search query

class TransactionSearchNotifier extends Notifier<String> {
  @override
  String build() => '';

  void setQuery(String value) {
    state = value;
  }

  void clear() {
    state = '';
  }
}

final transactionSearchProvider =
    NotifierProvider<TransactionSearchNotifier, String>(
  TransactionSearchNotifier.new,
);

/// Selected account (null = all accounts)

class SelectedAccountNotifier extends Notifier<String?> {
  @override
  String? build() => null;

  void select(String? accountId) {
    state = accountId;
  }
}

final selectedAccountProvider =
    NotifierProvider<SelectedAccountNotifier, String?>(
  SelectedAccountNotifier.new,
);

/// Transactions filtered by account, type, and search query, newest first.
///
/// This is a plain synchronous [Provider] derived from
/// `transactionsProvider`'s [AsyncValue] rather than a `FutureProvider`
/// chained off `transactionsProvider.future`. Chaining two FutureProviders
/// together is fragile: after an invalidate + refetch, the dependent
/// FutureProvider does not always resolve on the same frame, which is
/// what caused the Finance page to show stale totals right after
/// creating/editing a record. A synchronous provider derived straight
/// from the AsyncValue recomputes the instant the upstream data changes,
/// with no intermediate Future to go stale.
final filteredTransactionsProvider =
    Provider<List<Transaction>>((ref) {
  final all = ref.watch(transactionsProvider).maybeWhen(
        data: (value) => value,
        orElse: () => const <Transaction>[],
      );

  final search =
      ref.watch(transactionSearchProvider).trim().toLowerCase();
  final typeFilter = ref.watch(transactionTypeFilterProvider);
  final accountId = ref.watch(selectedAccountProvider);

  var filtered = [...all];

  if (accountId != null) {
    filtered = filtered.where((t) => t.accountId == accountId).toList();
  }

  switch (typeFilter) {
    case TransactionTypeFilter.income:
      filtered = filtered.where((t) => t.amount >= 0).toList();
      break;
    case TransactionTypeFilter.expense:
      filtered = filtered.where((t) => t.amount < 0).toList();
      break;
    case TransactionTypeFilter.all:
      break;
  }

  if (search.isNotEmpty) {
    filtered = filtered.where((t) {
      return t.category.toLowerCase().contains(search) ||
          (t.note ?? '').toLowerCase().contains(search);
    }).toList();
  }

  filtered.sort((a, b) => b.date.compareTo(a.date));

  return filtered;
});

/// Sum of every account's current balance.
///
/// See the note on [filteredTransactionsProvider] above for why this is
/// a plain synchronous [Provider] rather than a chained FutureProvider.
final totalBalanceProvider = Provider<double>((ref) {
  final accounts = ref.watch(accountsProvider).maybeWhen(
        data: (value) => value,
        orElse: () => const <Account>[],
      );

  return accounts.fold<double>(0, (sum, a) => sum + a.balance);
});

/// Income / expense totals for the current calendar month.

class MonthlySummary {
  const MonthlySummary({required this.income, required this.expense});

  /// Positive total of all income transactions this month.
  final double income;

  /// Negative total of all expense transactions this month (i.e. <= 0).
  final double expense;

  double get net => income + expense;

  static const zero = MonthlySummary(income: 0, expense: 0);
}

final monthlySummaryProvider = Provider<MonthlySummary>((ref) {
  final transactions = ref.watch(transactionsProvider).maybeWhen(
        data: (value) => value,
        orElse: () => const <Transaction>[],
      );

  final now = DateTime.now();

  final thisMonth = transactions.where((t) {
    return t.date.year == now.year && t.date.month == now.month;
  });

  var income = 0.0;
  var expense = 0.0;

  for (final t in thisMonth) {
    if (t.amount >= 0) {
      income += t.amount;
    } else {
      expense += t.amount;
    }
  }

  return MonthlySummary(income: income, expense: expense);
});