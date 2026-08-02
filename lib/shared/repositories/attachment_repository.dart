import '../../core/database/app_database.dart';

class AttachmentRepository {
  AttachmentRepository(this._database);

  final AppDatabase _database;

  Future<List<Attachment>> attachmentsForEntity({
    required String entityType,
    required String entityId,
  }) {
    return (_database.select(_database.attachments)
          ..where((a) =>
              a.entityType.equals(entityType) & a.entityId.equals(entityId)))
        .get();
  }

  Future<void> insertAttachment(AttachmentsCompanion attachment) async {
    await _database.into(_database.attachments).insert(attachment);
  }

  Future<void> deleteAttachment(String id) async {
    await (_database.delete(_database.attachments)
          ..where((a) => a.id.equals(id)))
        .go();
  }
}