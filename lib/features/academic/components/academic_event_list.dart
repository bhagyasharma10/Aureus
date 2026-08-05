import 'package:flutter/material.dart';

import '../../../core/database/app_database.dart';
import '../../../core/theme/design_tokens/app_spacing.dart';
import 'academic_event_card.dart';

class AcademicEventList extends StatelessWidget {
  const AcademicEventList({
    super.key,
    required this.events,
    required this.courseNameFor,
    required this.onToggleCompleted,
    required this.onEdit,
    required this.onDelete,
    this.emptyTitle = 'No events yet',
    this.emptyMessage =
        'Add your first academic event using the button above.',
  });

  final List<AcademicEvent> events;
  final String? Function(String? courseId) courseNameFor;
  final ValueChanged<AcademicEvent> onToggleCompleted;
  final ValueChanged<AcademicEvent> onEdit;
  final ValueChanged<AcademicEvent> onDelete;
  final String emptyTitle;
  final String emptyMessage;

  @override
  Widget build(BuildContext context) {
    if (events.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.event_outlined, size: 72),
            const SizedBox(height: AppSpacing.sm),
            Text(
              emptyTitle,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: AppSpacing.xxs),
            Text(emptyMessage),
          ],
        ),
      );
    }

    return ListView.separated(
      itemCount: events.length,
      separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
      itemBuilder: (context, index) {
        final event = events[index];
        return AcademicEventCard(
          event: event,
          courseName: courseNameFor(event.courseId),
          onToggleCompleted: () => onToggleCompleted(event),
          onEdit: () => onEdit(event),
          onDelete: () => onDelete(event),
        );
      },
    );
  }
}