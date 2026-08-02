import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../core/database/app_database.dart';
import '../../core/database/database_provider.dart';
import '../repositories/activity_log_repository.dart';
import '../repositories/reminder_repository.dart';

final activityLogRepositoryProvider =
    Provider<ActivityLogRepository>((ref) {
  return ActivityLogRepository(ref.watch(databaseProvider));
});

final reminderRepositoryProvider = Provider<ReminderRepository>((ref) {
  return ReminderRepository(ref.watch(databaseProvider));
});

const _uuid = Uuid();

/// Convenience so every feature controller writes an ActivityLog entry
/// the same way, instead of each one generating its own UUID and
/// repeating the same repository call shape. Task and Finance
/// controllers both call this after every create/update/delete.
Future<void> logActivity(
  Ref ref, {
  required String entityType,
  required String entityId,
  required String action,
  required String message,
  String? metadata,
}) {
  return ref.read(activityLogRepositoryProvider).log(
        id: _uuid.v4(),
        entityType: entityType,
        entityId: entityId,
        action: action,
        message: message,
        metadata: metadata,
      );
}

/// Most recent activity across every module, newest first. Consumed
/// directly by the Dashboard's Recent Activity widget — nothing else
/// should query ActivityLogs independently (One Source of Truth).
final recentActivityProvider =
    FutureProvider<List<ActivityLog>>((ref) async {
  return ref.watch(activityLogRepositoryProvider).getRecent(limit: 10);
});