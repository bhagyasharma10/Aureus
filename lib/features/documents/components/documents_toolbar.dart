import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../shared/providers/folder_provider.dart';

class DocumentsToolbar extends ConsumerStatefulWidget {
  const DocumentsToolbar({super.key});

  @override
  ConsumerState<DocumentsToolbar> createState() => _DocumentsToolbarState();
}

class _DocumentsToolbarState extends ConsumerState<DocumentsToolbar> {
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

  String _label(DocumentSortOption option) {
    switch (option) {
      case DocumentSortOption.nameAsc:
        return 'Name (A-Z)';
      case DocumentSortOption.dateNewest:
        return 'Newest First';
      case DocumentSortOption.sizeLargest:
        return 'Largest First';
    }
  }

  @override
  Widget build(BuildContext context) {
    final sort = ref.watch(documentSortProvider);

    return Row(
      children: [
        Expanded(
          child: TextField(
            controller: _searchController,
            onChanged: (value) {
              ref.read(documentSearchProvider.notifier).setQuery(value);
              setState(() {});
            },
            decoration: InputDecoration(
              hintText: 'Search documents by name...',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _searchController.text.isEmpty
                  ? null
                  : IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        _searchController.clear();
                        ref.read(documentSearchProvider.notifier).clear();
                        setState(() {});
                      },
                    ),
              border: const OutlineInputBorder(),
            ),
          ),
        ),
        const SizedBox(width: 12),
        DropdownButton<DocumentSortOption>(
          value: sort,
          items: DocumentSortOption.values
              .map(
                (option) => DropdownMenuItem(
                  value: option,
                  child: Text(_label(option)),
                ),
              )
              .toList(),
          onChanged: (value) {
            if (value != null) {
              ref.read(documentSortProvider.notifier).setSort(value);
            }
          },
        ),
      ],
    );
  }
}