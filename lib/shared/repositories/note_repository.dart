import 'package:drift/drift.dart';

import '../../core/database/app_database.dart';

class NoteRepository {
  NoteRepository(this._database);

  final AppDatabase _database;

  Future<List<Note>> notesForEntity({
    required String entityType,
    required String entityId,
  }) {
    return (_database.select(_database.notes)
          ..where((n) =>
              n.entityType.equals(entityType) &
              n.entityId.equals(entityId) &
              n.deletedAt.isNull())
          ..orderBy([(n) => OrderingTerm.desc(n.createdAt)]))
        .get();
  }

  Future<void> insertNote(NotesCompanion note) async {
    await _database.into(_database.notes).insert(note);
  }

  Future<void> updateNote(Note note) async {
    await _database.update(_database.notes).replace(note);
  }

  /// Soft delete — Notes are new this chat, so unlike Task/Account
  /// (hard-delete, a tracked pre-existing gap) this follows Rule 4
  /// properly from the start.
  Future<void> deleteNote(String id) async {
    final note = await (_database.select(_database.notes)
          ..where((n) => n.id.equals(id)))
        .getSingleOrNull();

    if (note == null) return;

    await _database.update(_database.notes).replace(
          note.copyWith(deletedAt: Value(DateTime.now())),
        );
  }
}