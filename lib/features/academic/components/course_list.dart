import 'package:flutter/material.dart';

import '../../../core/database/app_database.dart';
import '../../../core/theme/design_tokens/app_spacing.dart';
import 'course_card.dart';

class CourseList extends StatelessWidget {
  const CourseList({
    super.key,
    required this.courses,
    required this.institutionNameFor,
    required this.onEdit,
    required this.onDelete,
  });

  final List<Course> courses;
  final String? Function(String? institutionId) institutionNameFor;
  final ValueChanged<Course> onEdit;
  final ValueChanged<Course> onDelete;

  @override
  Widget build(BuildContext context) {
    if (courses.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.menu_book_outlined, size: 72),
            SizedBox(height: AppSpacing.sm),
            Text(
              'No courses yet',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
            SizedBox(height: AppSpacing.xxs),
            Text('Add your first course using the button above.'),
          ],
        ),
      );
    }

    return ListView.separated(
      itemCount: courses.length,
      separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
      itemBuilder: (context, index) {
        final course = courses[index];
        return CourseCard(
          course: course,
          institutionName: institutionNameFor(course.institutionId),
          onEdit: () => onEdit(course),
          onDelete: () => onDelete(course),
        );
      },
    );
  }
}