import 'package:drift/drift.dart';

/// Shared Reminder entity (Chat 02 Database Architecture spec).
///
/// Simplification for this chat: rather than the full junction-table
/// pattern (TaskReminder, InterviewReminder, etc.) specced for later,
/// this stores [entityType]/[entityId] directly on the Reminder row.
/// This gets a working, queryable Reminder table in place now; if a
/// future chat needs many-to-many reminders it can migrate to junction
/// tables without changing the columns that matter here. Not wired
/// into any UI yet in this chat — the table + repository exist so
/// Chat 3's ActivityLog work has a sibling shared entity to sit next
/// to, and so a future "reminders" feature has somewhere to start.
class Reminders extends Table {
  TextColumn get id => text()();

  TextColumn get title => text()();

  /// The entity this reminder belongs to, e.g. 'TASK', 'TRANSACTION'.
  TextColumn get entityType => text()();

  TextColumn get entityId => text()();

  DateTimeColumn get remindAt => dateTime()();

  /// NONE, DAILY, WEEKLY, MONTHLY, YEARLY.
  TextColumn get repeatType =>
      text().withDefault(const Constant('NONE'))();

  BoolColumn get completed =>
      boolean().withDefault(const Constant(false))();

  DateTimeColumn get createdAt => dateTime()();

  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}