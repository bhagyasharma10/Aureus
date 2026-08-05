import 'package:flutter/material.dart';

import '../../../core/database/app_database.dart';
import '../../../core/theme/design_tokens/app_colors.dart';
import '../../../core/theme/design_tokens/app_radius.dart';
import '../../../core/theme/design_tokens/app_spacing.dart';

class AcademicEventCard extends StatelessWidget {
  const AcademicEventCard({
    super.key,
    required this.event,
    required this.courseName,
    required this.onToggleCompleted,
    required this.onEdit,
    required this.onDelete,
  });

  final AcademicEvent event;
  final String? courseName;
  final VoidCallback onToggleCompleted;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  IconData get _icon {
    switch (event.type) {
      case 'LECTURE':
        return Icons.school_outlined;
      case 'TUTORIAL':
        return Icons.groups_outlined;
      case 'LABORATORY':
        return Icons.science_outlined;
      case 'SEMINAR':
        return Icons.forum_outlined;
      case 'ASSIGNMENT':
        return Icons.assignment_outlined;
      case 'EXAM':
        return Icons.edit_note_outlined;
      case 'PRESENTATION':
        return Icons.slideshow_outlined;
      case 'STUDY_SESSION':
        return Icons.menu_book_outlined;
      default:
        return Icons.event_outlined;
    }
  }

  bool get _isOverdue =>
      !event.completed && event.startTime.isBefore(DateTime.now());

  String _formatDateTime(DateTime dt) {
    return '${dt.day}/${dt.month}/${dt.year} '
        '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final color = event.completed
        ? AppColors.success
        : (_isOverdue ? AppColors.error : AppColors.primary);

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadius.card,
        side: BorderSide(color: theme.dividerColor),
      ),
      child: ListTile(
        onTap: onEdit,
        leading: IconButton(
          tooltip: event.completed ? 'Mark incomplete' : 'Mark complete',
          icon: Icon(
            event.completed
                ? Icons.check_circle
                : Icons.radio_button_unchecked,
            color: event.completed ? AppColors.success : null,
          ),
          onPressed: onToggleCompleted,
        ),
        title: Text(
          event.title,
          style: TextStyle(
            decoration: event.completed ? TextDecoration.lineThrough : null,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(_icon, size: 14, color: color),
                const SizedBox(width: 4),
                Text(event.type.replaceAll('_', ' ')),
                if (courseName != null) ...[
                  const Text(' · '),
                  Expanded(
                    child: Text(courseName!, overflow: TextOverflow.ellipsis),
                  ),
                ],
              ],
            ),
            const SizedBox(height: AppSpacing.xxs),
            Text(
              _isOverdue
                  ? 'Overdue · ${_formatDateTime(event.startTime)}'
                  : _formatDateTime(event.startTime),
              style: theme.textTheme.bodySmall?.copyWith(
                color: _isOverdue ? AppColors.error : null,
              ),
            ),
            if (event.location != null && event.location!.isNotEmpty)
              Text(event.location!, style: theme.textTheme.bodySmall),
          ],
        ),
        trailing: PopupMenuButton<String>(
          onSelected: (value) {
            switch (value) {
              case 'edit':
                onEdit();
                break;
              case 'delete':
                onDelete();
                break;
            }
          },
          itemBuilder: (context) => const [
            PopupMenuItem(
              value: 'edit',
              child: Row(
                children: [
                  Icon(Icons.edit_outlined),
                  SizedBox(width: 12),
                  Text('Edit'),
                ],
              ),
            ),
            PopupMenuItem(
              value: 'delete',
              child: Row(
                children: [
                  Icon(Icons.delete_outline),
                  SizedBox(width: 12),
                  Text('Delete'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}