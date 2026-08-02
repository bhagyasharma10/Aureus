/// EntityType and Action string constants for the shared ActivityLog.
///
/// Stored as plain TEXT columns (per the Database Architecture SQLite
/// notes: "store enums as strings for readability and easier
/// migrations") rather than a Drift-generated enum type — matching how
/// Task.category and Transaction's implicit income/expense sign are
/// already handled in this codebase.
class EntityTypes {
  EntityTypes._();

  static const String task = 'TASK';
  static const String account = 'ACCOUNT';
  static const String transaction = 'TRANSACTION';
}

class ActivityActions {
  ActivityActions._();

  static const String taskCreated = 'TASK_CREATED';
  static const String taskCompleted = 'TASK_COMPLETED';
  static const String taskReopened = 'TASK_REOPENED';
  static const String taskUpdated = 'TASK_UPDATED';
  static const String taskDeleted = 'TASK_DELETED';

  static const String accountCreated = 'ACCOUNT_CREATED';
  static const String accountUpdated = 'ACCOUNT_UPDATED';
  static const String accountDeleted = 'ACCOUNT_DELETED';

  static const String transactionAdded = 'TRANSACTION_ADDED';
  static const String transactionUpdated = 'TRANSACTION_UPDATED';
  static const String transactionDeleted = 'TRANSACTION_DELETED';
}