import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'tables/academic_event_table.dart';
import 'tables/account_table.dart';
import 'tables/activity_log_table.dart';
import 'tables/attachment_table.dart';
import 'tables/course_table.dart';
import 'tables/entity_tag_table.dart';
import 'tables/folder_table.dart';
import 'tables/institution_table.dart';
import 'tables/note_table.dart';
import 'tables/reminder_table.dart';
import 'tables/tag_table.dart';
import 'tables/task_table.dart';
import 'tables/transaction_table.dart';

part 'app_database.g.dart';

@DriftDatabase(
  tables: [
    Tasks,
    Accounts,
    Transactions,
    Reminders,
    ActivityLogs,
    Tags,
    EntityTags,
    Notes,
    Attachments,
    Folders,
    Institutions,
    Courses,
    AcademicEvents,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  @override
  int get schemaVersion => 6;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) async {
          await m.createAll();
        },
        onUpgrade: (m, from, to) async {
          if (from < 2) {
            await m.createTable(reminders);
            await m.createTable(activityLogs);
          }
          if (from < 3) {
            await m.createTable(tags);
            await m.createTable(entityTags);
            await m.createTable(notes);
            await m.createTable(attachments);
          }
          if (from < 4) {
            await m.createTable(folders);
            await m.addColumn(attachments, attachments.folderId);
          }
          if (from < 5) {
            await m.createTable(institutions);
            await m.createTable(courses);
            await m.createTable(academicEvents);
          }
          if (from < 6) {
            // Chat 10: Task/Account soft delete.
            await m.addColumn(tasks, tasks.deletedAt);
            await m.addColumn(accounts, accounts.deletedAt);
          }
        },
      );
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final directory = await getApplicationDocumentsDirectory();
    final file = File(p.join(directory.path, 'aureus.sqlite'));
    return NativeDatabase(file);
  });
}