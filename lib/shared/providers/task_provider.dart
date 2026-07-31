import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/database/app_database.dart';
import '../../core/database/database_provider.dart';
import '../../features/tasks/models/task_view_filter.dart';
import '../repositories/task_repository.dart';

/// Repository

final taskRepositoryProvider = Provider<TaskRepository>((ref) {
  return TaskRepository(
    ref.watch(databaseProvider),
  );
});

/// Current Filter

class TaskFilterNotifier extends Notifier<TaskViewFilter> {
  @override
  TaskViewFilter build() {
    return TaskViewFilter.all;
  }

  void setFilter(TaskViewFilter filter) {
    state = filter;
  }
}

final taskFilterProvider =
    NotifierProvider<TaskFilterNotifier, TaskViewFilter>(
  TaskFilterNotifier.new,
);

/// Search Query

class TaskSearchNotifier extends Notifier<String> {
  @override
  String build() => '';

  void setQuery(String value) {
    state = value;
  }

  void clear() {
    state = '';
  }
}

final taskSearchProvider =
    NotifierProvider<TaskSearchNotifier, String>(
  TaskSearchNotifier.new,
);

/// Sorting

List<Task> _sortTasks(List<Task> tasks) {
  final now = DateTime.now();

  final today = DateTime(
    now.year,
    now.month,
    now.day,
  );

  final sorted = [...tasks];

  sorted.sort((a, b) {
    int priority(Task task) {
      if (task.completed) return 4;
      if (task.dueDate == null) return 3;

      final due = DateTime(
        task.dueDate!.year,
        task.dueDate!.month,
        task.dueDate!.day,
      );

      if (due.isBefore(today)) return 0;
      if (due == today) return 1;

      return 2;
    }

    final pa = priority(a);
    final pb = priority(b);

    if (pa != pb) {
      return pa.compareTo(pb);
    }

    if (a.dueDate == null && b.dueDate == null) {
      return a.createdAt.compareTo(b.createdAt);
    }

    if (a.dueDate == null) return 1;
    if (b.dueDate == null) return -1;

    return a.dueDate!.compareTo(b.dueDate!);
  });

  return sorted;
}

/// Task List

final taskListProvider = FutureProvider<List<Task>>((ref) async {
  final repository = ref.watch(taskRepositoryProvider);

  final filter = ref.watch(taskFilterProvider);

  final search =
      ref.watch(taskSearchProvider).trim().toLowerCase();

  final allTasks = await repository.getAllTasks();

  List<Task> filtered;

  switch (filter) {
    case TaskViewFilter.all:
      filtered = allTasks;
      break;

    case TaskViewFilter.completed:
      filtered =
          allTasks.where((t) => t.completed).toList();
      break;

    case TaskViewFilter.today:
      final today = DateTime.now();

      filtered = allTasks.where((task) {
        if (task.dueDate == null) return false;

        final due = task.dueDate!;

        return due.year == today.year &&
            due.month == today.month &&
            due.day == today.day;
      }).toList();

      break;

    case TaskViewFilter.upcoming:
      final now = DateTime.now();

      filtered = allTasks.where((task) {
        return task.dueDate != null &&
            task.dueDate!.isAfter(now);
      }).toList();

      break;
  }

  if (search.isNotEmpty) {
    filtered = filtered.where((task) {
      return task.title
              .toLowerCase()
              .contains(search) ||
          (task.description ?? '')
              .toLowerCase()
              .contains(search) ||
          task.category
              .toLowerCase()
              .contains(search);
    }).toList();
  }

  return _sortTasks(filtered);
});