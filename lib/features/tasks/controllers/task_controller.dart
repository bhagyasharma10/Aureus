import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../core/database/app_database.dart';
import '../../../shared/constants/activity_constants.dart';
import '../../../shared/providers/activity_provider.dart';
import '../../../shared/providers/task_provider.dart';
import '../../../shared/repositories/task_repository.dart';

final taskControllerProvider = Provider<TaskController>((ref) {
  return TaskController(ref);
});

class TaskController {
  TaskController(this.ref);

  final Ref ref;

  final Uuid _uuid = const Uuid();

  TaskRepository get _repository => ref.read(taskRepositoryProvider);

  Future<void> createTask({
    required String title,
    String? description,
    String category = 'General',
    DateTime? dueDate,
  }) async {
    final id = _uuid.v4();
    final trimmedTitle = title.trim();

    final companion = TasksCompanion.insert(
      id: id,
      title: trimmedTitle,
      description: Value(description),
      category: Value(category),
      dueDate: Value(dueDate),
      createdAt: DateTime.now(),
    );

    await _repository.insertTask(companion);

    await logActivity(
      ref,
      entityType: EntityTypes.task,
      entityId: id,
      action: ActivityActions.taskCreated,
      message: "Task '$trimmedTitle' created",
    );

    _refreshAll();
  }

  Future<void> updateTask({
    required Task task,
    required String title,
    String? description,
    required String category,
    DateTime? dueDate,
  }) async {
    final trimmedTitle = title.trim();

    final updatedTask = task.copyWith(
      title: trimmedTitle,
      description: Value(description),
      category: category.trim(),
      dueDate: Value(dueDate),
    );

    await _repository.updateTask(updatedTask);

    await logActivity(
      ref,
      entityType: EntityTypes.task,
      entityId: task.id,
      action: ActivityActions.taskUpdated,
      message: "Task '$trimmedTitle' updated",
    );

    _refreshAll();
  }

  Future<void> deleteTask(String id) async {
    // Fetched before delete purely so the ActivityLog message can name
    // the task — the row itself is gone by the time we'd otherwise read it.
    final task = await _repository.getTask(id);

    await _repository.deleteTask(id);

    await logActivity(
      ref,
      entityType: EntityTypes.task,
      entityId: id,
      action: ActivityActions.taskDeleted,
      message: "Task '${task?.title ?? 'Unknown'}' deleted",
    );

    _refreshAll();
  }

  Future<void> toggleCompleted(Task task) async {
    final updated = task.copyWith(completed: !task.completed);

    await _repository.updateTask(updated);

    await logActivity(
      ref,
      entityType: EntityTypes.task,
      entityId: task.id,
      action: updated.completed
          ? ActivityActions.taskCompleted
          : ActivityActions.taskReopened,
      message: updated.completed
          ? "Task '${task.title}' completed"
          : "Task '${task.title}' reopened",
    );

    _refreshAll();
  }

  void _refreshAll() {
    ref.invalidate(taskListProvider);
    ref.invalidate(recentActivityProvider);
  }
}