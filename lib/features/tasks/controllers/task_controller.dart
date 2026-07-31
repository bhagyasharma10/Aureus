import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../core/database/app_database.dart';
import '../../../shared/providers/task_provider.dart';
import '../../../shared/repositories/task_repository.dart';

final taskControllerProvider = Provider<TaskController>((ref) {
  return TaskController(ref);
});

class TaskController {
  TaskController(this.ref);

  final Ref ref;

  final Uuid _uuid = const Uuid();

  TaskRepository get _repository =>
      ref.read(taskRepositoryProvider);

  Future<void> createTask({
    required String title,
    String? description,
    String category = 'General',
    DateTime? dueDate,
  }) async {
    final companion = TasksCompanion.insert(
      id: _uuid.v4(),
      title: title.trim(),
      description: Value(description),
      category: Value(category),
      dueDate: Value(dueDate),
      createdAt: DateTime.now(),
    );

    await _repository.insertTask(companion);

    ref.invalidate(taskListProvider);
  }

  Future<void> updateTask({
  required Task task,
  required String title,
  String? description,
  required String category,
  DateTime? dueDate,
}) async {
  final updatedTask = task.copyWith(
    title: title.trim(),
    description: Value(description),
    category: category.trim(),
    dueDate: Value(dueDate),
  );

  await _repository.updateTask(updatedTask);

  ref.invalidate(taskListProvider);
}

  Future<void> deleteTask(String id) async {
    await _repository.deleteTask(id);

    ref.invalidate(taskListProvider);
  }

  Future<void> toggleCompleted(Task task) async {
    final updated = task.copyWith(
      completed: !task.completed,
    );

    await _repository.updateTask(updated);

    ref.invalidate(taskListProvider);
  }
}