import 'package:drift/drift.dart';

class Accounts extends Table {
  TextColumn get id => text()();

  TextColumn get name => text()();

  RealColumn get balance =>
      real().withDefault(const Constant(0))();

  TextColumn get currency =>
      text().withDefault(const Constant('INR'))();

  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}