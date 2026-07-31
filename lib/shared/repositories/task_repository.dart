import 'package:drift/drift.dart';

import '../../core/database/app_database.dart';

class TaskRepository {
  TaskRepository(this._database);

  final AppDatabase _database;

  Future<List<Task>> getAllTasks() {
    return (_database.select(_database.tasks)
          ..orderBy([
            (t) => OrderingTerm.asc(t.createdAt),
          ]))
        .get();
  }

  Future<Task?> getTask(String id) {
    return (_database.select(_database.tasks)
          ..where((t) => t.id.equals(id)))
        .getSingleOrNull();
  }

  Future<void> insertTask(TasksCompanion task) async {
    await _database.into(_database.tasks).insert(task);
  }

  Future<void> updateTask(Task task) async {
    await _database.update(_database.tasks).replace(task);
  }

  Future<void> deleteTask(String id) async {
    await (_database.delete(_database.tasks)
          ..where((t) => t.id.equals(id)))
        .go();
  }
}