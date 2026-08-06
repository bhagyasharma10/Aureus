import 'package:drift/drift.dart';

import '../../core/database/app_database.dart';

class TaskRepository {
  TaskRepository(this._database);

  final AppDatabase _database;

  Future<List<Task>> getAllTasks() {
    return (_database.select(_database.tasks)
          ..where((t) => t.deletedAt.isNull())
          ..orderBy([(t) => OrderingTerm.asc(t.createdAt)]))
        .get();
  }

  Future<Task?> getTask(String id) {
    return (_database.select(_database.tasks)..where((t) => t.id.equals(id)))
        .getSingleOrNull();
  }

  Future<void> insertTask(TasksCompanion task) async {
    await _database.into(_database.tasks).insert(task);
  }

  Future<void> updateTask(Task task) async {
    await _database.update(_database.tasks).replace(task);
  }

  /// Soft delete (Chat 10, Rule 4). Row is never physically removed --
  /// deletedAt is populated instead so it drops out of getAllTasks()
  /// while remaining recoverable and safe to reference from ActivityLog.
  Future<void> deleteTask(String id) async {
    await (_database.update(_database.tasks)..where((t) => t.id.equals(id)))
        .write(TasksCompanion(deletedAt: Value(DateTime.now())));
  }

  Future<void> restoreTask(String id) async {
    await (_database.update(_database.tasks)..where((t) => t.id.equals(id)))
        .write(const TasksCompanion(deletedAt: Value(null)));
  }
}