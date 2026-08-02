import 'package:drift/drift.dart';

/// Shared Tag entity (Chat 02 Database Architecture spec). Tags are
/// global — one Tag row can be attached to any entity in any module via
/// the EntityTags junction table.
class Tags extends Table {
  TextColumn get id => text()();

  TextColumn get name => text()();

  TextColumn get color => text().nullable()();

  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}