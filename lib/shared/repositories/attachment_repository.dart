import 'package:drift/drift.dart';

import '../../core/database/app_database.dart';
import '../constants/activity_constants.dart';

class AttachmentRepository {
  AttachmentRepository(this._database);

  final AppDatabase _database;

  Future<List<Attachment>> attachmentsForEntity({
    required String entityType,
    required String entityId,
  }) {
    return (_database.select(_database.attachments)
          ..where((a) =>
              a.entityType.equals(entityType) & a.entityId.equals(entityId))
          ..orderBy([(a) => OrderingTerm.desc(a.createdAt)]))
        .get();
  }

  /// Standalone documents managed by Documents OS â€” Attachment rows
  /// with entityType DOCUMENT (self-referencing entityId).
  Future<List<Attachment>> getStandaloneDocuments() {
    return (_database.select(_database.attachments)
          ..where((a) => a.entityType.equals(EntityTypes.document))
          ..orderBy([(a) => OrderingTerm.desc(a.createdAt)]))
        .get();
  }

  Future<void> insertAttachment(AttachmentsCompanion attachment) async {
    await _database.into(_database.attachments).insert(attachment);
  }

  Future<void> updateAttachment(Attachment attachment) async {
    await _database.update(_database.attachments).replace(attachment);
  }

  Future<void> deleteAttachment(String id) async {
    await (_database.delete(_database.attachments)
          ..where((a) => a.id.equals(id)))
        .go();
  }

  /// Un-assigns every document in [folderId] back to "All Documents"
  /// (folderId = null). Used when a folder is deleted â€” deleting a
  /// folder never deletes the documents inside it.
  Future<void> clearFolder(String folderId) async {
    await (_database.update(_database.attachments)
          ..where((a) => a.folderId.equals(folderId)))
        .write(const AttachmentsCompanion(folderId: Value(null)));
  }
}