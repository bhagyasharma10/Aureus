import 'package:drift/drift.dart';

/// A user-defined academic institution (university, college, certification
/// provider, etc). Academic OS v1 foundation keeps this flat -- no
/// Faculty/Programme/Degree hierarchy yet (see Chat 07 for expansion).
/// Nothing is hardcoded to LUT specifically -- this stays a normal user
/// record so the model works for any institution, per the "Configuration
/// Over Hardcoding" principle. LUT-specific ergonomics live in the Course
/// model and form (ECTS labeling, Period dropdown, course-site link)
/// instead.
class Institutions extends Table {
  TextColumn get id => text()();

  TextColumn get name => text()();

  DateTimeColumn get createdAt => dateTime()();

  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}