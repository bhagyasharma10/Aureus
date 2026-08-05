import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../../core/theme/design_tokens/app_spacing.dart';
import '../../../shared/providers/academic_provider.dart';
import '../components/academic_event_list.dart';
import '../components/course_list.dart';
import '../components/degree_progress_panel.dart';
import '../components/institution_list.dart';
import '../controllers/academic_controller.dart';
import '../widgets/academic_event_form_dialog.dart';
import '../widgets/course_form_dialog.dart';
import '../widgets/institution_form_dialog.dart';

/// Academic OS page. Chat 06 built Institutions/Courses (the "Courses"
/// tab below). Chat 07 adds Timetable, Assignments & Exams, and a
/// simplified Progress view -- all reading from AcademicEvents for the
/// first time.
class AcademicPage extends ConsumerStatefulWidget {
  const AcademicPage({super.key});

  @override
  ConsumerState<AcademicPage> createState() => _AcademicPageState();
}

class _AcademicPageState extends ConsumerState<AcademicPage>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _tabController.addListener(() {
      if (!_tabController.indexIsChanging) setState(() {});
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _deleteInstitution(
    BuildContext context,
    WidgetRef ref,
    Institution institution,
  ) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Delete Institution'),
          content: Text(
            'Delete "${institution.name}"?\n\n'
            'Courses under it will move back to No Institution -- nothing '
            'is deleted.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (confirm != true) return;

    await ref.read(academicControllerProvider).deleteInstitution(institution);
  }

  Future<void> _deleteCourse(
    BuildContext context,
    WidgetRef ref,
    Course course,
  ) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Delete Course'),
          content: Text(
            'Delete "${course.name}"?\n\nThis action cannot be undone.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (confirm != true) return;

    await ref.read(academicControllerProvider).deleteCourse(course);

    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Course deleted')),
      );
    }
  }

  Future<void> _deleteEvent(
    BuildContext context,
    WidgetRef ref,
    AcademicEvent event,
  ) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Delete Event'),
          content: Text(
            'Delete "${event.title}"?\n\nThis action cannot be undone.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (confirm != true) return;

    await ref.read(academicControllerProvider).deleteAcademicEvent(event);

    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Event deleted')),
      );
    }
  }

  Widget? _primaryAction() {
    switch (_tabController.index) {
      case 0:
        return FilledButton.icon(
          onPressed: () => CourseFormDialog.show(context),
          icon: const Icon(Icons.add),
          label: const Text('Add Course'),
        );
      case 1:
      case 2:
        return FilledButton.icon(
          onPressed: () => AcademicEventFormDialog.show(context),
          icon: const Icon(Icons.add),
          label: const Text('New Event'),
        );
      default:
        return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final institutionsAsync = ref.watch(institutionsProvider);
    final courses = ref.watch(filteredCoursesProvider);
    final selectedInstitutionId = ref.watch(selectedInstitutionProvider);
    final allEvents = ref.watch(sortedAcademicEventsProvider);
    final assignmentsAndExams = ref.watch(assignmentsAndExamsProvider);
    final allCourses = ref.watch(coursesProvider).maybeWhen(
          data: (value) => value,
          orElse: () => const <Course>[],
        );

    String? courseNameFor(String? id) {
      if (id == null) return null;
      final match = allCourses.where((c) => c.id == id).toList();
      return match.isEmpty ? null : match.first.name;
    }

    final action = _primaryAction();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Academic'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Courses'),
            Tab(text: 'Timetable'),
            Tab(text: 'Assignments & Exams'),
            Tab(text: 'Progress'),
          ],
        ),
        actions: [
          if (action != null)
            Padding(
              padding: const EdgeInsets.only(right: 16),
              child: action,
            ),
        ],
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          // ---------------- Courses ----------------
          Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final isWide = constraints.maxWidth >= 900;

                final institutionPanel = institutionsAsync.when(
                  data: (institutions) => InstitutionList(
                    institutions: institutions,
                    selectedInstitutionId: selectedInstitutionId,
                    onSelect: (id) => ref
                        .read(selectedInstitutionProvider.notifier)
                        .select(id),
                    onRename: (institution) => InstitutionFormDialog.show(
                      context,
                      institution: institution,
                    ),
                    onDelete: (institution) =>
                        _deleteInstitution(context, ref, institution),
                    onCreate: () => InstitutionFormDialog.show(context),
                  ),
                  loading: () =>
                      const Center(child: CircularProgressIndicator()),
                  error: (error, _) => Center(child: Text(error.toString())),
                );

                final coursesPanel = CourseList(
                  courses: courses,
                  institutionNameFor: (id) {
                    if (id == null) return null;
                    return institutionsAsync.maybeWhen(
                      data: (institutions) {
                        final match =
                            institutions.where((i) => i.id == id).toList();
                        return match.isEmpty ? null : match.first.name;
                      },
                      orElse: () => null,
                    );
                  },
                  onEdit: (course) =>
                      CourseFormDialog.show(context, course: course),
                  onDelete: (course) => _deleteCourse(context, ref, course),
                );

                if (!isWide) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      institutionPanel,
                      const SizedBox(height: AppSpacing.lg),
                      Expanded(child: coursesPanel),
                    ],
                  );
                }

                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: 260,
                      child: SingleChildScrollView(child: institutionPanel),
                    ),
                    const SizedBox(width: AppSpacing.lg),
                    Expanded(child: coursesPanel),
                  ],
                );
              },
            ),
          ),
          // ---------------- Timetable ----------------
          Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: AcademicEventList(
              events: allEvents,
              courseNameFor: courseNameFor,
              emptyTitle: 'No academic events yet',
              emptyMessage:
                  'Add lectures, tutorials, assignments and exams using '
                  'the button above.',
              onToggleCompleted: (event) => ref
                  .read(academicControllerProvider)
                  .toggleEventCompleted(event),
              onEdit: (event) =>
                  AcademicEventFormDialog.show(context, event: event),
              onDelete: (event) => _deleteEvent(context, ref, event),
            ),
          ),
          // ---------------- Assignments & Exams ----------------
          Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: AcademicEventList(
              events: assignmentsAndExams,
              courseNameFor: courseNameFor,
              emptyTitle: 'No assignments or exams yet',
              emptyMessage:
                  'Create an event with type Assignment or Exam to see it '
                  'here.',
              onToggleCompleted: (event) => ref
                  .read(academicControllerProvider)
                  .toggleEventCompleted(event),
              onEdit: (event) =>
                  AcademicEventFormDialog.show(context, event: event),
              onDelete: (event) => _deleteEvent(context, ref, event),
            ),
          ),
          // ---------------- Progress ----------------
          const Padding(
            padding: EdgeInsets.all(AppSpacing.lg),
            child: DegreeProgressPanel(),
          ),
        ],
      ),
    );
  }
}