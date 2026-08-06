import 'package:drift/drift.dart';

class Accounts extends Table {
  TextColumn get id => text()();

  TextColumn get name => text()();

  RealColumn get balance => real().withDefault(const Constant(0))();

  TextColumn get currency => text().withDefault(const Constant('EUR'))();

  DateTimeColumn get createdAt => dateTime()();

  /// Soft delete (Chat 10). Null = active. Rule 4.
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}