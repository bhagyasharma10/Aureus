import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../shared/providers/finance_provider.dart';

class FinanceToolbar extends ConsumerStatefulWidget {
  const FinanceToolbar({super.key});

  @override
  ConsumerState<FinanceToolbar> createState() => _FinanceToolbarState();
}

class _FinanceToolbarState extends ConsumerState<FinanceToolbar> {
  late final TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final typeFilter = ref.watch(transactionTypeFilterProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 350,
          child: TextField(
            controller: _searchController,
            onChanged: (value) {
              ref.read(transactionSearchProvider.notifier).setQuery(value);
              setState(() {});
            },
            decoration: InputDecoration(
              hintText: 'Search transactions...',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _searchController.text.isEmpty
                  ? null
                  : IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        _searchController.clear();
                        ref
                            .read(transactionSearchProvider.notifier)
                            .clear();
                        setState(() {});
                      },
                    ),
              border: const OutlineInputBorder(),
            ),
          ),
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 12,
          runSpacing: 8,
          children: TransactionTypeFilter.values.map((filter) {
            return ChoiceChip(
              label: Text(_label(filter)),
              selected: typeFilter == filter,
              onSelected: (_) => ref
                  .read(transactionTypeFilterProvider.notifier)
                  .setFilter(filter),
            );
          }).toList(),
        ),
      ],
    );
  }

  String _label(TransactionTypeFilter filter) {
    switch (filter) {
      case TransactionTypeFilter.all:
        return 'All';
      case TransactionTypeFilter.income:
        return 'Income';
      case TransactionTypeFilter.expense:
        return 'Expense';
    }
  }
}