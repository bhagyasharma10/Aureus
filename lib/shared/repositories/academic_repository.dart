import 'package:drift/drift.dart';

import '../../core/database/app_database.dart';

/// Academic OS Foundation repository. Covers Institutions, Courses, and
/// AcademicEvents -- the three tables introduced in Chat 06. Mirrors the
/// Finance repository's shape (one repository per module covering
/// multiple related tables) rather than one file per table.
class AcademicRepository {
  AcademicRepository(this._database);

  final AppDatabase _database;

  // ---------------- Institutions ----------------

  Future<List<Institution>> getAllInstitutions() {
    return (_database.select(_database.institutions)
          ..orderBy([(i) => OrderingTerm.asc(i.name)]))
        .get();
  }

  Future<void> insertInstitution(InstitutionsCompanion institution) async {
    await _database.into(_database.institutions).insert(institution);
  }

  Future<void> updateInstitution(Institution institution) async {
    await _database.update(_database.institutions).replace(institution);
  }

  Future<void> deleteInstitution(String id) async {
    await (_database.delete(_database.institutions)
          ..where((i) => i.id.equals(id)))
        .go();
  }

  /// Un-assigns every course under [institutionId] back to "no
  /// institution" rather than deleting them, mirroring the Documents OS
  /// folder-deletion pattern (deleting an organizational entity never
  /// deletes the records inside it).
  Future<void> clearInstitution(String institutionId) async {
    await (_database.update(_database.courses)
          ..where((c) => c.institutionId.equals(institutionId)))
        .write(const CoursesCompanion(institutionId: Value(null)));
  }

  // ---------------- Courses ----------------

  Future<List<Course>> getAllCourses() {
    return (_database.select(_database.courses)
          ..orderBy([(c) => OrderingTerm.asc(c.name)]))
        .get();
  }

  Future<Course?> getCourse(String id) {
    return (_database.select(_database.courses)
          ..where((c) => c.id.equals(id)))
        .getSingleOrNull();
  }

  Future<void> insertCourse(CoursesCompanion course) async {
    await _database.into(_database.courses).insert(course);
  }

  Future<void> updateCourse(Course course) async {
    await _database.update(_database.courses).replace(course);
  }

  Future<void> deleteCourse(String id) async {
    await (_database.delete(_database.courses)..where((c) => c.id.equals(id)))
        .go();
  }

  // ---------------- Academic Events ----------------
  // No UI consumes these yet (Chat 07 adds the timetable). Repository
  // exists now so Chat 07 has somewhere to start, following the same
  // precedent Reminders set in Chat 03.

  Future<List<AcademicEvent>> getAllAcademicEvents() {
    return (_database.select(_database.academicEvents)
          ..orderBy([(e) => OrderingTerm.asc(e.startTime)]))
        .get();
  }

  Future<List<AcademicEvent>> getEventsForCourse(String courseId) {
    return (_database.select(_database.academicEvents)
          ..where((e) => e.courseId.equals(courseId))
          ..orderBy([(e) => OrderingTerm.asc(e.startTime)]))
        .get();
  }

  Future<void> insertAcademicEvent(AcademicEventsCompanion event) async {
    await _database.into(_database.academicEvents).insert(event);
  }

  Future<void> updateAcademicEvent(AcademicEvent event) async {
    await _database.update(_database.academicEvents).replace(event);
  }

  Future<void> deleteAcademicEvent(String id) async {
    await (_database.delete(_database.academicEvents)
          ..where((e) => e.id.equals(id)))
        .go();
  }
}