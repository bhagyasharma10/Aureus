import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../core/database/app_database.dart';
import '../../../shared/constants/activity_constants.dart';
import '../../../shared/providers/academic_provider.dart';
import '../../../shared/providers/activity_provider.dart';

final academicControllerProvider = Provider<AcademicController>((ref) {
  return AcademicController(ref);
});

/// Academic OS controller. Coordinates Institution/Course writes (Chat
/// 06) and, as of Chat 07, AcademicEvent writes -- Timetable,
/// Assignments/Exams, and completion toggles all funnel through here,
/// mirroring the Task/Finance/Documents controllers already established.
class AcademicController {
  AcademicController(this.ref);

  final Ref ref;

  final Uuid _uuid = const Uuid();

  String? _clean(String? value) {
    final trimmed = value?.trim();
    return (trimmed == null || trimmed.isEmpty) ? null : trimmed;
  }

  // ---------------- Institutions ----------------

  Future<void> createInstitution(String name) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;

    final id = _uuid.v4();
    final now = DateTime.now();

    await ref.read(academicRepositoryProvider).insertInstitution(
          InstitutionsCompanion.insert(
            id: id,
            name: trimmed,
            createdAt: now,
            updatedAt: now,
          ),
        );

    await logActivity(
      ref,
      entityType: EntityTypes.institution,
      entityId: id,
      action: ActivityActions.institutionCreated,
      message: "Institution '$trimmed' created",
    );

    ref.invalidate(institutionsProvider);
  }

  Future<void> renameInstitution({
    required Institution institution,
    required String newName,
  }) async {
    final trimmed = newName.trim();
    if (trimmed.isEmpty) return;

    final updated =
        institution.copyWith(name: trimmed, updatedAt: DateTime.now());

    await ref.read(academicRepositoryProvider).updateInstitution(updated);

    await logActivity(
      ref,
      entityType: EntityTypes.institution,
      entityId: institution.id,
      action: ActivityActions.institutionRenamed,
      message: "Institution renamed to '$trimmed'",
    );

    ref.invalidate(institutionsProvider);
  }

  /// Deleting an institution never deletes its courses -- they return
  /// to "No Institution", mirroring the Documents OS folder pattern.
  Future<void> deleteInstitution(Institution institution) async {
    await ref
        .read(academicRepositoryProvider)
        .clearInstitution(institution.id);
    await ref.read(academicRepositoryProvider).deleteInstitution(
          institution.id,
        );

    await logActivity(
      ref,
      entityType: EntityTypes.institution,
      entityId: institution.id,
      action: ActivityActions.institutionDeleted,
      message: "Institution '${institution.name}' deleted",
    );

    if (ref.read(selectedInstitutionProvider) == institution.id) {
      ref.read(selectedInstitutionProvider.notifier).select(null);
    }

    ref.invalidate(institutionsProvider);
    _refreshCourses();
  }

  // ---------------- Courses ----------------

  Future<void> createCourse({
    required String name,
    String? institutionId,
    String? code,
    String? instructor,
    double? credits,
    String? period,
    String? resourceUrl,
  }) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;

    final id = _uuid.v4();
    final now = DateTime.now();

    await ref.read(academicRepositoryProvider).insertCourse(
          CoursesCompanion.insert(
            id: id,
            institutionId: Value(institutionId),
            name: trimmed,
            code: Value(_clean(code)),
            instructor: Value(_clean(instructor)),
            credits: Value(credits),
            period: Value(_clean(period)),
            resourceUrl: Value(_clean(resourceUrl)),
            createdAt: now,
            updatedAt: now,
          ),
        );

    await logActivity(
      ref,
      entityType: EntityTypes.course,
      entityId: id,
      action: ActivityActions.courseCreated,
      message: "Course '$trimmed' created",
    );

    _refreshCourses();
  }

  Future<void> updateCourse({
    required Course course,
    required String name,
    String? institutionId,
    String? code,
    String? instructor,
    double? credits,
    String? period,
    String? resourceUrl,
  }) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;

    final updated = course.copyWith(
      name: trimmed,
      institutionId: Value(institutionId),
      code: Value(_clean(code)),
      instructor: Value(_clean(instructor)),
      credits: Value(credits),
      period: Value(_clean(period)),
      resourceUrl: Value(_clean(resourceUrl)),
      updatedAt: DateTime.now(),
    );

    await ref.read(academicRepositoryProvider).updateCourse(updated);

    await logActivity(
      ref,
      entityType: EntityTypes.course,
      entityId: course.id,
      action: ActivityActions.courseUpdated,
      message: "Course '$trimmed' updated",
    );

    _refreshCourses();
  }

  Future<void> deleteCourse(Course course) async {
    await ref.read(academicRepositoryProvider).deleteCourse(course.id);

    await logActivity(
      ref,
      entityType: EntityTypes.course,
      entityId: course.id,
      action: ActivityActions.courseDeleted,
      message: "Course '${course.name}' deleted",
    );

    _refreshCourses();
  }

  // ---------------- Academic Events ----------------

  Future<void> createAcademicEvent({
    required String title,
    String? courseId,
    String type = 'LECTURE',
    required DateTime startTime,
    DateTime? endTime,
    String? location,
  }) async {
    final trimmed = title.trim();
    if (trimmed.isEmpty) return;

    final id = _uuid.v4();
    final now = DateTime.now();

    await ref.read(academicRepositoryProvider).insertAcademicEvent(
          AcademicEventsCompanion.insert(
            id: id,
            courseId: Value(courseId),
            title: trimmed,
            type: Value(type),
            startTime: startTime,
            endTime: Value(endTime),
            location: Value(_clean(location)),
            createdAt: now,
            updatedAt: now,
          ),
        );

    await logActivity(
      ref,
      entityType: EntityTypes.academicEvent,
      entityId: id,
      action: ActivityActions.academicEventCreated,
      message: "$type '$trimmed' scheduled",
    );

    _refreshEvents();
  }

  Future<void> updateAcademicEvent({
    required AcademicEvent event,
    required String title,
    String? courseId,
    required String type,
    required DateTime startTime,
    DateTime? endTime,
    String? location,
  }) async {
    final trimmed = title.trim();
    if (trimmed.isEmpty) return;

    final updated = event.copyWith(
      title: trimmed,
      courseId: Value(courseId),
      type: type,
      startTime: startTime,
      endTime: Value(endTime),
      location: Value(_clean(location)),
      updatedAt: DateTime.now(),
    );

    await ref.read(academicRepositoryProvider).updateAcademicEvent(updated);

    await logActivity(
      ref,
      entityType: EntityTypes.academicEvent,
      entityId: event.id,
      action: ActivityActions.academicEventUpdated,
      message: "$type '$trimmed' updated",
    );

    _refreshEvents();
  }

  Future<void> deleteAcademicEvent(AcademicEvent event) async {
    await ref.read(academicRepositoryProvider).deleteAcademicEvent(event.id);

    await logActivity(
      ref,
      entityType: EntityTypes.academicEvent,
      entityId: event.id,
      action: ActivityActions.academicEventDeleted,
      message: "${event.type} '${event.title}' deleted",
    );

    _refreshEvents();
  }

  Future<void> toggleEventCompleted(AcademicEvent event) async {
    final updated = event.copyWith(
      completed: !event.completed,
      updatedAt: DateTime.now(),
    );

    await ref.read(academicRepositoryProvider).updateAcademicEvent(updated);

    await logActivity(
      ref,
      entityType: EntityTypes.academicEvent,
      entityId: event.id,
      action: updated.completed
          ? ActivityActions.academicEventCompleted
          : ActivityActions.academicEventReopened,
      message: updated.completed
          ? "${event.type} '${event.title}' completed"
          : "${event.type} '${event.title}' reopened",
    );

    _refreshEvents();
  }

  void _refreshCourses() {
    ref.invalidate(coursesProvider);
    ref.invalidate(recentActivityProvider);
  }

  void _refreshEvents() {
    ref.invalidate(academicEventsProvider);
    ref.invalidate(recentActivityProvider);
  }
}