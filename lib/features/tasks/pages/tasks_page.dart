import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../../shared/providers/task_provider.dart';
import '../components/task_list.dart';
import '../components/task_toolbar.dart';
import '../controllers/task_controller.dart';
import '../widgets/task_form_dialog.dart';

class TasksPage extends ConsumerWidget {
  const TasksPage({super.key});

  Future<void> _deleteTask(
    BuildContext context,
    WidgetRef ref,
    Task task,
  ) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Delete Task'),
          content: Text(
            'Delete "${task.title}"?\n\nThis action cannot be undone.',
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

    await ref
        .read(taskControllerProvider)
        .deleteTask(task.id);

    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Task deleted'),
        ),
      );
    }
  }

  Future<void> _toggleTask(
    WidgetRef ref,
    Task task,
  ) async {
    await ref
        .read(taskControllerProvider)
        .toggleCompleted(task);
  }

  void _editTask(
  BuildContext context,
  Task task,
) {
  TaskFormDialog.show(
    context,
    task: task,
  );
}

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filter = ref.watch(taskFilterProvider);
    final tasks = ref.watch(taskListProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tasks'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: FilledButton.icon(
              onPressed: () {
                TaskFormDialog.show(context);
              },
              icon: const Icon(Icons.add),
              label: const Text('New Task'),
            ),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TaskToolbar(
              selected: filter,
              onChanged: (value) {
                ref
                    .read(taskFilterProvider.notifier)
                    .setFilter(value);
              },
            ),

            const SizedBox(height: 16),

            Expanded(
              child: tasks.when(
                data: (items) {
                  return TaskList(
                    tasks: items,

                    onToggleCompleted: (task) {
                      _toggleTask(ref, task);
                    },

                    onEdit: (task) {
                      _editTask(context, task);
                    },

                    onDelete: (task) {
                      _deleteTask(
                        context,
                        ref,
                        task,
                      );
                    },
                  );
                },

                loading: () => const Center(
                  child: CircularProgressIndicator(),
                ),

                error: (error, _) => Center(
                  child: Text(
                    error.toString(),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}