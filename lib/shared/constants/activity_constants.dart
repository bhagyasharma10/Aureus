/// EntityType and Action string constants for the shared ActivityLog.
class EntityTypes {
  EntityTypes._();

  static const String task = 'TASK';
  static const String account = 'ACCOUNT';
  static const String transaction = 'TRANSACTION';
  static const String document = 'DOCUMENT';
  static const String folder = 'FOLDER';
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

  static const String documentUploaded = 'DOCUMENT_UPLOADED';
  static const String documentDeleted = 'DOCUMENT_DELETED';
  static const String documentRenamed = 'DOCUMENT_RENAMED';
  static const String documentMoved = 'DOCUMENT_MOVED';

  static const String folderCreated = 'FOLDER_CREATED';
  static const String folderRenamed = 'FOLDER_RENAMED';
  static const String folderDeleted = 'FOLDER_DELETED';
}