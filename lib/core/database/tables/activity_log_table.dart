import 'package:drift/drift.dart';

/// Single shared activity feed powering the Dashboard's Recent Activity
/// widget (Chat 02 Database Architecture spec, Chat 03 Dashboard spec).
///
/// [message] is stored pre-formatted rather than reconstructed at read
/// time from [entityType]/[entityId]. This avoids the widget needing to
/// join back into every module's repository just to render a sentence —
/// a deliberate denormalization the shared-infrastructure spec allows
/// for via the [metadata] column, reserved for raw values a future
/// feature (deep-linking to the original record, AI summaries, undo)
/// might need.
class ActivityLogs extends Table {
  TextColumn get id => text()();

  /// e.g. 'TASK', 'ACCOUNT', 'TRANSACTION'.
  TextColumn get entityType => text()();

  TextColumn get entityId => text()();

  /// e.g. 'TASK_CREATED', 'TRANSACTION_DELETED'. See
  /// lib/shared/constants/activity_constants.dart for the full set.
  TextColumn get action => text()();

  /// Pre-formatted, human-readable summary, e.g.
  /// "Task 'Buy groceries' completed".
  TextColumn get message => text()();

  /// Optional raw JSON payload for future use. Unused in this chat.
  TextColumn get metadata => text().nullable()();

  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}