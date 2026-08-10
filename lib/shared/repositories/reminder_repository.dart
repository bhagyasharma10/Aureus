import 'package:drift/drift.dart';

import '../../core/database/app_database.dart';

class ReminderRepository {
  ReminderRepository(this._database);

  final AppDatabase _database;

  Future<List<Reminder>> getAll() {
    return _database.select(_database.reminders).get();
  }

  Future<List<Reminder>> upcoming() {
    return (_database.select(_database.reminders)
          ..where((r) => r.completed.equals(false)))
        .get();
  }

  /// Chat 12: v1 assumes at most one Reminder per (entityType,
  /// entityId) pair -- Task/AcademicEvent controllers use this to
  /// find-or-update rather than accumulate duplicate reminders every
  /// time a due date is edited.
  Future<Reminder?> findForEntity({
    required String entityType,
    required String entityId,
  }) {
    return (_database.select(_database.reminders)
          ..where(
            (r) =>
                r.entityType.equals(entityType) &
                r.entityId.equals(entityId),
          ))
        .getSingleOrNull();
  }

  Future<void> insertReminder(RemindersCompanion reminder) async {
    await _database.into(_database.reminders).insert(reminder);
  }

  Future<void> updateReminder(Reminder reminder) async {
    await _database.update(_database.reminders).replace(reminder);
  }

  Future<void> deleteReminder(String id) async {
    await (_database.delete(_database.reminders)
          ..where((r) => r.id.equals(id)))
        .go();
  }

  Future<void> deleteForEntity({
    required String entityType,
    required String entityId,
  }) async {
    await (_database.delete(_database.reminders)
          ..where(
            (r) =>
                r.entityType.equals(entityType) &
                r.entityId.equals(entityId),
          ))
        .go();
  }
}