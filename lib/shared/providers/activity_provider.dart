import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../core/database/app_database.dart';
import '../../core/database/database_provider.dart';
import '../repositories/activity_log_repository.dart';
import '../repositories/reminder_repository.dart';

final activityLogRepositoryProvider = Provider<ActivityLogRepository>((ref) {
  return ActivityLogRepository(ref.watch(databaseProvider));
});

final reminderRepositoryProvider = Provider<ReminderRepository>((ref) {
  return ReminderRepository(ref.watch(databaseProvider));
});

const _uuid = Uuid();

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

/// Chat 10: capped at 20 (was 10) per user request, still newest-first.
final recentActivityProvider = FutureProvider<List<ActivityLog>>((ref) async {
  return ref.watch(activityLogRepositoryProvider).getRecent(limit: 20);
});