import 'package:drift/drift.dart';

/// A reusable academic course entity (Academic OS Foundation).
///
/// Fields are shaped around LUT University's conventions while staying
/// generic enough for any institution:
/// - [credits] is labeled "ECTS Credits" in the UI (LUT, like most
///   Finnish/European universities, uses the ECTS system).
/// - [period] captures LUT's Period I-IV academic calendar (each course
///   typically runs in one period, not a full semester) as free-form
///   text with a suggested dropdown in the form -- not a hardcoded enum,
///   so a course spanning periods or a non-LUT institution's own terms
///   still fit.
/// - [resourceUrl] covers LUT's course site (Moodle) or student portal
///   (Peppi) link -- named generically so it isn't tied to one platform.
class Courses extends Table {
  TextColumn get id => text()();

  TextColumn get institutionId => text().nullable()();

  TextColumn get name => text()();

  /// e.g. LUT course code format "BL10A0100".
  TextColumn get code => text().nullable()();

  TextColumn get instructor => text().nullable()();

  /// ECTS credits.
  RealColumn get credits => real().nullable()();

  /// Free text, e.g. "Period 1", "Period 2", "Period 3", "Period 4",
  /// "Full Year", "Summer". The form offers LUT's four periods as quick
  /// picks but never restricts the value to them.
  TextColumn get period => text().nullable()();

  /// Course site / student portal link (Moodle, Peppi, or otherwise).
  TextColumn get resourceUrl => text().nullable()();

  TextColumn get color => text().nullable()();

  DateTimeColumn get createdAt => dateTime()();

  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}