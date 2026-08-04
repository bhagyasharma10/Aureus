import 'package:drift/drift.dart';

import '../../core/database/app_database.dart';

class FolderRepository {
  FolderRepository(this._database);

  final AppDatabase _database;

  Future<List<Folder>> getAllFolders() {
    return (_database.select(_database.folders)
          ..orderBy([(f) => OrderingTerm.asc(f.name)]))
        .get();
  }

  Future<void> insertFolder(FoldersCompanion folder) async {
    await _database.into(_database.folders).insert(folder);
  }

  Future<void> updateFolder(Folder folder) async {
    await _database.update(_database.folders).replace(folder);
  }

  Future<void> deleteFolder(String id) async {
    await (_database.delete(_database.folders)
          ..where((f) => f.id.equals(id)))
        .go();
  }
}