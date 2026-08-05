import 'package:drift/drift.dart';

/// A single academic activity (lecture, assignment, exam, ...) per the
/// Academic Event Engine concept in the frozen spec. Optionally linked
/// to one Course. Data layer only in this chat -- no UI consumes this
/// table yet; Chat 07 (Academic OS Completion) adds the timetable and
/// dashboard widget that read from it.
class AcademicEvents extends Table {
  TextColumn get id => text()();

  TextColumn get courseId => text().nullable()();

  TextColumn get title => text()();

  /// LECTURE, TUTORIAL, LABORATORY, SEMINAR, ASSIGNMENT, EXAM,
  /// PRESENTATION, STUDY_SESSION, OTHER.
  TextColumn get type => text().withDefault(const Constant('LECTURE'))();

  DateTimeColumn get startTime => dateTime()();

  DateTimeColumn get endTime => dateTime().nullable()();

  TextColumn get location => text().nullable()();

  BoolColumn get completed => boolean().withDefault(const Constant(false))();

  DateTimeColumn get createdAt => dateTime()();

  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}