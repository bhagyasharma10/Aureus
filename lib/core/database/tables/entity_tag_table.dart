import 'package:drift/drift.dart';

/// Generic many-to-many junction between Tags and any entity (Task,
/// Transaction, ...). One shared junction table (entityType + entityId +
/// tagId) rather than a separate TaskTag/DocumentTag/... table per
/// module — extends the simplification precedent Reminders set in
/// Chat 3, applied here because Tag is genuinely N:N by nature.
class EntityTags extends Table {
  TextColumn get id => text()();

  TextColumn get entityType => text()();

  TextColumn get entityId => text()();

  TextColumn get tagId => text()();

  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}