/// EntityType and Action string constants for the shared ActivityLog.
class EntityTypes {
  EntityTypes._();

  static const String task = 'TASK';
  static const String account = 'ACCOUNT';
  static const String transaction = 'TRANSACTION';
  static const String document = 'DOCUMENT';
  static const String folder = 'FOLDER';
  static const String institution = 'INSTITUTION';
  static const String course = 'COURSE';
  static const String academicEvent = 'ACADEMIC_EVENT';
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

  static const String institutionCreated = 'INSTITUTION_CREATED';
  static const String institutionRenamed = 'INSTITUTION_RENAMED';
  static const String institutionDeleted = 'INSTITUTION_DELETED';

  static const String courseCreated = 'COURSE_CREATED';
  static const String courseUpdated = 'COURSE_UPDATED';
  static const String courseDeleted = 'COURSE_DELETED';

  static const String academicEventCreated = 'ACADEMIC_EVENT_CREATED';
  static const String academicEventUpdated = 'ACADEMIC_EVENT_UPDATED';
  static const String academicEventDeleted = 'ACADEMIC_EVENT_DELETED';
  static const String academicEventCompleted = 'ACADEMIC_EVENT_COMPLETED';
  static const String academicEventReopened = 'ACADEMIC_EVENT_REOPENED';
}