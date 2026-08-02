import 'package:drift/drift.dart';

import '../../core/database/app_database.dart';

class ActivityLogRepository {
  ActivityLogRepository(this._database);

  final AppDatabase _database;

  Future<void> log({
    required String id,
    required String entityType,
    required String entityId,
    required String action,
    required String message,
    String? metadata,
  }) async {
    await _database.into(_database.activityLogs).insert(
          ActivityLogsCompanion.insert(
            id: id,
            entityType: entityType,
            entityId: entityId,
            action: action,
            message: message,
            metadata: Value(metadata),
            createdAt: DateTime.now(),
          ),
        );
  }

  Future<List<ActivityLog>> getRecent({int limit = 10}) {
    return (_database.select(_database.activityLogs)
          ..orderBy([
            (a) => OrderingTerm.desc(a.createdAt),
          ])
          ..limit(limit))
        .get();
  }
}