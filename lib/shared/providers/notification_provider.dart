import 'dart:math';

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/services/notification_service.dart';
import '../constants/reengagement_messages.dart';
import 'preference_provider.dart';

final notificationServiceProvider = Provider<NotificationService>((ref) {
  return NotificationService.instance;
});

/// Schedules/cancels the three kinds of local notifications Aureus
/// sends: Task/AcademicEvent due-date reminders, the weekly Finance
/// reminder, and the randomized re-engagement nudge. Each method is
/// independently callable so controllers only touch the one relevant
/// to their entity (Rule 12's "one owner per side effect" precedent).
///
/// See NotificationService's doc comment: none of this fires on
/// Windows in this chat.
class NotificationScheduler {
  NotificationScheduler(this.ref);

  final Ref ref;

  NotificationService get _service => ref.read(notificationServiceProvider);

  // ---------------- Task reminders ----------------

  Future<void> scheduleTaskReminder({
    required String taskId,
    required String title,
    required bool completed,
    DateTime? dueDate,
  }) async {
    final key = 'task_$taskId';

    if (completed || dueDate == null) {
      await _service.cancel(key);
      return;
    }

    await _service.schedule(
      key: key,
      title: 'Due: $title',
      body: 'This task is due. Open Aureus to review it.',
      scheduledAt: dueDate,
    );
  }

  Future<void> cancelTaskReminder(String taskId) {
    return _service.cancel('task_$taskId');
  }

  // ---------------- Academic Event reminders ----------------

  Future<void> scheduleAcademicEventReminder({
    required String eventId,
    required String title,
    required String type,
    required bool completed,
    required DateTime startTime,
  }) async {
    final key = 'academic_event_$eventId';

    if (completed) {
      await _service.cancel(key);
      return;
    }

    final leadTime = (type == 'ASSIGNMENT' || type == 'EXAM')
        ? const Duration(hours: 24)
        : Duration.zero;

    final remindAt = startTime.subtract(leadTime);

    final label = type == 'EXAM'
        ? 'Exam'
        : type == 'ASSIGNMENT'
            ? 'Assignment'
            : type.replaceAll('_', ' ').toLowerCase();

    await _service.schedule(
      key: key,
      title: '$label: $title',
      body: leadTime == Duration.zero
          ? 'Starting now. Open Aureus for details.'
          : 'Due tomorrow. Open Aureus to prepare.',
      scheduledAt: remindAt,
    );
  }

  Future<void> cancelAcademicEventReminder(String eventId) {
    return _service.cancel('academic_event_$eventId');
  }

  // ---------------- Weekly Finance reminder ----------------

  static const _financeReminderKey = 'weekly_finance_reminder';

  /// Uses matchDateTimeComponents so the OS repeats this weekly on its
  /// own -- Aureus doesn't need to be reopened for next week's
  /// reminder to fire. Safe to call repeatedly (app start, or whenever
  /// the setting changes): re-registering under the same stable key
  /// simply replaces the pending schedule.
  Future<void> scheduleWeeklyFinanceReminder() async {
    final prefs = ref.read(preferenceRepositoryProvider);
    final weekday = prefs.getFinanceReminderWeekday();
    final hour = prefs.getFinanceReminderHour();
    final minute = prefs.getFinanceReminderMinute();

    final anchor =
        _nextOccurrence(weekday: weekday, hour: hour, minute: minute);

    await _service.schedule(
      key: _financeReminderKey,
      title: 'Time to log your spending',
      body: 'A quick check-in keeps your Finance picture accurate.',
      scheduledAt: anchor,
      matchDateTimeComponents: DateTimeComponents.dayOfWeekAndTime,
    );
  }

  Future<void> cancelWeeklyFinanceReminder() {
    return _service.cancel(_financeReminderKey);
  }

  DateTime _nextOccurrence({
    required int weekday,
    required int hour,
    required int minute,
  }) {
    final now = DateTime.now();
    var candidate = DateTime(now.year, now.month, now.day, hour, minute);

    while (candidate.weekday != weekday || candidate.isBefore(now)) {
      candidate = candidate.add(const Duration(days: 1));
    }

    return candidate;
  }

  // ---------------- Re-engagement nudge ----------------

  static const _reengagementKey = 'reengagement_nudge';

  /// Called when the app is backgrounded/closed. Schedules a single
  /// one-shot nudge 15-20 hours out (randomized within that window),
  /// picking a message different from whichever fired last time.
  Future<void> scheduleReengagementNudge() async {
    final prefs = ref.read(preferenceRepositoryProvider);
    final lastIndex = prefs.getLastReengagementMessageIndex();

    final random = Random();
    var nextIndex = random.nextInt(reengagementMessages.length);

    if (reengagementMessages.length > 1) {
      while (nextIndex == lastIndex) {
        nextIndex = random.nextInt(reengagementMessages.length);
      }
    }

    await prefs.setLastReengagementMessageIndex(nextIndex);

    final hoursOut = 15 + random.nextInt(6); // 15-20 inclusive
    final scheduledAt = DateTime.now().add(Duration(hours: hoursOut));

    await _service.schedule(
      key: _reengagementKey,
      title: 'Aureus',
      body: reengagementMessages[nextIndex],
      scheduledAt: scheduledAt,
    );
  }

  /// Called when the app resumes -- the user is back, so any pending
  /// nudge that hasn't fired yet is no longer relevant.
  Future<void> cancelReengagementNudge() {
    return _service.cancel(_reengagementKey);
  }
}

final notificationSchedulerProvider = Provider<NotificationScheduler>((ref) {
  return NotificationScheduler(ref);
});