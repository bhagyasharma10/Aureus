import 'package:drift/drift.dart';

class Tasks extends Table {
  TextColumn get id => text()();

  TextColumn get title => text()();

  TextColumn get description => text().nullable()();

  BoolColumn get completed =>
      boolean().withDefault(const Constant(false))();

  TextColumn get category =>
      text().withDefault(const Constant('General'))();

  DateTimeColumn get dueDate => dateTime().nullable()();

  DateTimeColumn get createdAt => dateTime()();

  /// Soft delete (Chat 10). Null = active. Rule 4.
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}