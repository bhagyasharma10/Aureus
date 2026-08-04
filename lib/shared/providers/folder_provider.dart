import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/database/app_database.dart';
import '../../core/database/database_provider.dart';
import '../repositories/folder_repository.dart';
import 'shared_infra_provider.dart';

final folderRepositoryProvider = Provider<FolderRepository>((ref) {
  return FolderRepository(ref.watch(databaseProvider));
});

final foldersProvider = FutureProvider<List<Folder>>((ref) {
  return ref.watch(folderRepositoryProvider).getAllFolders();
});

/// Currently selected folder in the Documents page. `null` means
/// "All Documents" â€” v1 folders are flat, so there's no path/breadcrumb.
class SelectedFolderNotifier extends Notifier<String?> {
  @override
  String? build() => null;

  void select(String? folderId) {
    state = folderId;
  }
}

final selectedFolderProvider =
    NotifierProvider<SelectedFolderNotifier, String?>(
  SelectedFolderNotifier.new,
);

enum DocumentSortOption { nameAsc, dateNewest, sizeLargest }

class DocumentSortNotifier extends Notifier<DocumentSortOption> {
  @override
  DocumentSortOption build() => DocumentSortOption.dateNewest;

  void setSort(DocumentSortOption option) {
    state = option;
  }
}

final documentSortProvider =
    NotifierProvider<DocumentSortNotifier, DocumentSortOption>(
  DocumentSortNotifier.new,
);

class DocumentSearchNotifier extends Notifier<String> {
  @override
  String build() => '';

  void setQuery(String value) {
    state = value;
  }

  void clear() {
    state = '';
  }
}

final documentSearchProvider =
    NotifierProvider<DocumentSearchNotifier, String>(
  DocumentSearchNotifier.new,
);

/// Documents in the currently-selected folder, matching the search
/// query, in the chosen sort order. Derived synchronously from
/// [standaloneDocumentsProvider]'s AsyncValue rather than a chained
/// FutureProvider â€” see the note on Finance's filteredTransactionsProvider
/// for why (avoids stale results right after a mutation).
final filteredDocumentsProvider = Provider<List<Attachment>>((ref) {
  final all = ref.watch(standaloneDocumentsProvider).maybeWhen(
        data: (value) => value,
        orElse: () => const <Attachment>[],
      );

  final selectedFolder = ref.watch(selectedFolderProvider);
  final search = ref.watch(documentSearchProvider).trim().toLowerCase();
  final sort = ref.watch(documentSortProvider);

  var filtered = [...all];

  if (selectedFolder != null) {
    filtered = filtered.where((d) => d.folderId == selectedFolder).toList();
  }

  if (search.isNotEmpty) {
    filtered = filtered
        .where((d) => d.fileName.toLowerCase().contains(search))
        .toList();
  }

  switch (sort) {
    case DocumentSortOption.nameAsc:
      filtered.sort(
        (a, b) =>
            a.fileName.toLowerCase().compareTo(b.fileName.toLowerCase()),
      );
      break;
    case DocumentSortOption.dateNewest:
      filtered.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      break;
    case DocumentSortOption.sizeLargest:
      filtered.sort((a, b) => (b.fileSize ?? 0).compareTo(a.fileSize ?? 0));
      break;
  }

  return filtered;
});