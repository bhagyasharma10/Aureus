import 'package:drift/drift.dart';

/// A user-created folder for organizing Documents OS attachments.
/// v1 supports only flat (non-nested) folders.
class Folders extends Table {
  TextColumn get id => text()();

  TextColumn get name => text()();

  DateTimeColumn get createdAt => dateTime()();

  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}