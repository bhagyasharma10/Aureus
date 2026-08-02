import 'package:drift/drift.dart';

/// Shared Note entity (Chat 02 spec). Uses the same direct
/// entityType/entityId linking pattern as Reminders (Chat 3) rather than
/// a junction table, since a Note conceptually belongs to exactly one
/// parent record. Unlike Task/Account (hard-delete, a known pre-existing
/// gap — see Master Plan Section 2), Notes get real soft-delete from
/// day one since this is a brand-new table.
class Notes extends Table {
  TextColumn get id => text()();

  TextColumn get title => text().nullable()();

  TextColumn get content => text()();

  TextColumn get entityType => text()();

  TextColumn get entityId => text()();

  DateTimeColumn get createdAt => dateTime()();

  DateTimeColumn get updatedAt => dateTime()();

  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}
