import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

/// Thin wrapper around flutter_local_notifications.
///
/// KNOWN LIMITATION: flutter_local_notifications has no Windows
/// implementation. Since Windows is Aureus' primary platform, every
/// method here checks the platform first and safely no-ops on
/// Windows/Linux/macOS rather than throwing -- notifications are
/// Android-only in this chat. This is a real functionality gap, not
/// an oversight; see the Master Plan for the honest accounting.
class NotificationService {
  NotificationService._();
  static final NotificationService instance = NotificationService._();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  bool _initialized = false;

  static const _channelId = 'aureus_reminders';
  static const _channelName = 'Aureus Reminders';
  static const _channelDescription =
      'Due-date reminders and Aureus notifications';

  bool get _supported => !kIsWeb && (Platform.isAndroid || Platform.isIOS);

  Future<void> initialize() async {
    if (_initialized || !_supported) return;

    try {
      tzdata.initializeTimeZones();
      try {
        tz.setLocalLocation(tz.getLocation(DateTime.now().timeZoneName));
      } catch (_) {
        tz.setLocalLocation(tz.UTC);
      }

      const androidSettings =
          AndroidInitializationSettings('@mipmap/ic_launcher');
      const iosSettings = DarwinInitializationSettings();
      const settings = InitializationSettings(
        android: androidSettings,
        iOS: iosSettings,
      );

      await _plugin.initialize(settings);

      const androidChannel = AndroidNotificationChannel(
        _channelId,
        _channelName,
        description: _channelDescription,
      );

      // Split into an explicitly-typed local variable rather than one
      // long chained `.resolvePlatformSpecificImplementation<T>()?.foo()`
      // expression -- the generic call chained directly into `?.` on
      // its own line was ambiguous enough to break parsing in the
      // field, per Chat 12's follow-up fix.
      final androidPlugin =
        _plugin.resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();

      if (androidPlugin != null) {
        await androidPlugin.createNotificationChannel(androidChannel);
        }

      _initialized = true;
    } catch (_) {
      // Notifications degrade gracefully -- the rest of Aureus must
      // never fail because this plugin couldn't initialize.
    }
  }

  Future<bool> requestPermission() async {
    if (!_supported) return false;

    try {
      final androidImpl =
        _plugin.resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();

      if (androidImpl != null) {
        final granted = await androidImpl.requestNotificationsPermission();
        return granted ?? false;
      }

      final iosImpl =
        _plugin.resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin>();

      if (iosImpl != null) {
        final granted = await iosImpl.requestPermissions(
          alert: true,
          badge: true,
          sound: true,
        );
        return granted ?? false;
      }

      return false;
    } catch (_) {
      return false;
    }
  }

  /// Stable ids are derived from a string key (e.g. a Task's UUID) via
  /// hashing, so scheduling the "same" reminder twice (e.g. editing a
  /// due date) naturally replaces rather than duplicates it.
  int idFor(String key) => key.hashCode & 0x7fffffff;

  Future<void> schedule({
    required String key,
    required String title,
    required String body,
    required DateTime scheduledAt,
    DateTimeComponents? matchDateTimeComponents,
  }) async {
    if (!_supported || !_initialized) return;
    if (matchDateTimeComponents == null &&
        scheduledAt.isBefore(DateTime.now())) {
      return;
    }

    try {
      await _plugin.zonedSchedule(
        idFor(key),
        title,
        body,
        tz.TZDateTime.from(scheduledAt, tz.local),
        const NotificationDetails(
          android: AndroidNotificationDetails(
            _channelId,
            _channelName,
            channelDescription: _channelDescription,
          ),
          iOS: DarwinNotificationDetails(),
        ),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
        matchDateTimeComponents: matchDateTimeComponents,
      );
    } catch (_) {
      // Scheduling failures (e.g. permission denied) never block the
      // underlying Task/Event/Reminder write that triggered this call.
    }
  }

  Future<void> cancel(String key) async {
    if (!_supported) return;
    try {
      await _plugin.cancel(idFor(key));
    } catch (_) {}
  }

  Future<void> cancelAll() async {
    if (!_supported) return;
    try {
      await _plugin.cancelAll();
    } catch (_) {}
  }
}