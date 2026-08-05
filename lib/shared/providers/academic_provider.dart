import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/database/app_database.dart';
import '../../core/database/database_provider.dart';
import '../repositories/academic_repository.dart';

final academicRepositoryProvider = Provider<AcademicRepository>((ref) {
  return AcademicRepository(ref.watch(databaseProvider));
});

final institutionsProvider = FutureProvider<List<Institution>>((ref) {
  return ref.watch(academicRepositoryProvider).getAllInstitutions();
});

final coursesProvider = FutureProvider<List<Course>>((ref) {
  return ref.watch(academicRepositoryProvider).getAllCourses();
});

/// Chat 07: now consumed by the Timetable, Assignments & Exams, and
/// Progress tabs, plus the Academic dashboard widget.
final academicEventsProvider = FutureProvider<List<AcademicEvent>>((ref) {
  return ref.watch(academicRepositoryProvider).getAllAcademicEvents();
});

/// Selected institution filter on the Academic page. `null` means
/// "All Institutions".
class SelectedInstitutionNotifier extends Notifier<String?> {
  @override
  String? build() => null;

  void select(String? institutionId) {
    state = institutionId;
  }
}

final selectedInstitutionProvider =
    NotifierProvider<SelectedInstitutionNotifier, String?>(
  SelectedInstitutionNotifier.new,
);

/// Courses filtered by the selected institution. Derived synchronously
/// from [coursesProvider]'s AsyncValue rather than a chained
/// FutureProvider -- see the note on Finance's filteredTransactionsProvider
/// for why (avoids stale results right after a mutation).
final filteredCoursesProvider = Provider<List<Course>>((ref) {
  final all = ref.watch(coursesProvider).maybeWhen(
        data: (value) => value,
        orElse: () => const <Course>[],
      );

  final selectedInstitution = ref.watch(selectedInstitutionProvider);

  if (selectedInstitution == null) return all;

  return all.where((c) => c.institutionId == selectedInstitution).toList();
});

/// LUT University's four teaching periods, offered as quick picks in the
/// Course form. Free text underneath -- see [Courses.period] -- so this
/// list is a convenience, never a constraint.
const List<String> suggestedAcademicPeriods = [
  'Period 1',
  'Period 2',
  'Period 3',
  'Period 4',
  'Full Year',
  'Summer',
];

// ---------------- Chat 07: Timetable / Assignments / Progress ----------------

/// Supported Academic Event types (frozen spec's Academic Event Engine).
/// Free-standing constant rather than a Drift enum column, per Rule 13.
const List<String> academicEventTypes = [
  'LECTURE',
  'TUTORIAL',
  'LABORATORY',
  'SEMINAR',
  'ASSIGNMENT',
  'EXAM',
  'PRESENTATION',
  'STUDY_SESSION',
  'OTHER',
];

/// All academic events sorted chronologically, derived synchronously
/// from [academicEventsProvider]'s AsyncValue (see the note on
/// [filteredCoursesProvider] for why this pattern avoids stale results
/// right after a mutation).
final sortedAcademicEventsProvider = Provider<List<AcademicEvent>>((ref) {
  final all = ref.watch(academicEventsProvider).maybeWhen(
        data: (value) => value,
        orElse: () => const <AcademicEvent>[],
      );

  final sorted = [...all]..sort((a, b) => a.startTime.compareTo(b.startTime));
  return sorted;
});

/// Events of type ASSIGNMENT or EXAM only -- feeds the "Assignments &
/// Exams" tab and the Degree Progress completion ratio.
final assignmentsAndExamsProvider = Provider<List<AcademicEvent>>((ref) {
  return ref
      .watch(sortedAcademicEventsProvider)
      .where((e) => e.type == 'ASSIGNMENT' || e.type == 'EXAM')
      .toList();
});

/// Upcoming (not completed, startTime in the future), soonest first.
/// Feeds the Academic dashboard widget.
final upcomingAcademicEventsProvider = Provider<List<AcademicEvent>>((ref) {
  final now = DateTime.now();
  return ref
      .watch(sortedAcademicEventsProvider)
      .where((e) => !e.completed && e.startTime.isAfter(now))
      .toList();
});

class DegreeProgressStats {
  const DegreeProgressStats({
    required this.totalCourses,
    required this.totalCredits,
    required this.totalAssignmentsAndExams,
    required this.completedAssignmentsAndExams,
  });

  final int totalCourses;
  final double totalCredits;
  final int totalAssignmentsAndExams;
  final int completedAssignmentsAndExams;

  double get completionRatio => totalAssignmentsAndExams == 0
      ? 0
      : completedAssignmentsAndExams / totalAssignmentsAndExams;

  static const zero = DegreeProgressStats(
    totalCourses: 0,
    totalCredits: 0,
    totalAssignmentsAndExams: 0,
    completedAssignmentsAndExams: 0,
  );
}

/// Simplified degree-progress proxy.
///
/// The frozen Academic OS spec's full Degree Progress Engine requires
/// Degree/Requirement Group tables that do not exist in this project --
/// only Institution/Course/AcademicEvent were built (Chat 06). Rather
/// than invent a fake "requirement" model, this computes what's honestly
/// derivable from existing data: total ECTS credits across all courses,
/// and how many Assignment/Exam events are completed vs outstanding. A
/// real Degree/Requirement Group model is future work, not this chat.
final degreeProgressProvider = Provider<DegreeProgressStats>((ref) {
  final courses = ref.watch(coursesProvider).maybeWhen(
        data: (value) => value,
        orElse: () => const <Course>[],
      );

  final assignmentsAndExams = ref.watch(assignmentsAndExamsProvider);

  final totalCredits = courses.fold<double>(
    0,
    (sum, c) => sum + (c.credits ?? 0),
  );

  return DegreeProgressStats(
    totalCourses: courses.length,
    totalCredits: totalCredits,
    totalAssignmentsAndExams: assignmentsAndExams.length,
    completedAssignmentsAndExams:
        assignmentsAndExams.where((e) => e.completed).length,
  );
});