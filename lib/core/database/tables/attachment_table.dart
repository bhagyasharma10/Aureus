import 'package:drift/drift.dart';

/// Shared Attachment entity (Chat 02 spec). Stores a reference to a
/// file on disk plus which entity it belongs to. Direct
/// entityType/entityId linking, same pattern as Reminders/Notes.
/// File-picker UI and actual file copy/storage logic are out of scope
/// for this chat — this lands the table + repository so Documents OS
/// (Chat 5) has something to build on rather than inventing its own
/// attachment mechanism.
class Attachments extends Table {
  TextColumn get id => text()();

  TextColumn get entityType => text()();

  TextColumn get entityId => text()();

  TextColumn get fileName => text()();

  TextColumn get filePath => text()();

  IntColumn get fileSize => integer().nullable()();

  TextColumn get mimeType => text().nullable()();

  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}