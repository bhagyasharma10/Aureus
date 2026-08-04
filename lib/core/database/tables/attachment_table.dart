import 'package:drift/drift.dart';

/// Shared Attachment entity (Chat 02 spec). Stores a reference to a
/// file on disk plus which entity it belongs to. Direct
/// entityType/entityId linking, same pattern as Reminders/Notes.
class Attachments extends Table {
  TextColumn get id => text()();

  TextColumn get entityType => text()();

  TextColumn get entityId => text()();

  TextColumn get fileName => text()();

  TextColumn get filePath => text()();

  IntColumn get fileSize => integer().nullable()();

  TextColumn get mimeType => text().nullable()();

  /// Optional folder grouping. Used only by Documents OS standalone
  /// documents (entityType == DOCUMENT). Attachments belonging to
  /// other modules (e.g. a receipt on a Transaction) leave this null.
  TextColumn get folderId => text().nullable()();

  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}