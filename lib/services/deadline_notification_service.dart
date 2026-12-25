import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

import '../models/deadline.dart';

class DeadlineNotificationService {
  DeadlineNotificationService();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  bool _initialized = false;
  bool _available = false;

  static const AndroidNotificationChannel channel = AndroidNotificationChannel(
    'duevia_deadlines',
    'Deadline reminders',
    description: 'Upcoming government deadline reminders',
    importance: Importance.high,
  );

  static const reminderOffsets = <int>[7, 3, 1];

  static int notificationId(int deadlineId, int offset) {
    final offsetIndex = reminderOffsets.indexOf(offset);
    return deadlineId * 10 + (offsetIndex + 1);
  }

  static DateTime reminderDateTime(Deadline deadline, int offset) {
    final due = deadline.dueDate;
    return DateTime(due.year, due.month, due.day - offset, 9);
  }

  static bool hasPendingReminder(Deadline deadline, int offset, DateTime now) {
    if (deadline.completed) return false;
    final reminder = reminderDateTime(deadline, offset);
    return reminder.isAfter(now);
  }

  Future<void> initialize() async {
    if (_initialized) return;
    tz.initializeTimeZones();

    const androidSettings = AndroidInitializationSettings(
      '@mipmap/ic_launcher',
    );
    const settings = InitializationSettings(android: androidSettings);
    try {
      await _plugin.initialize(settings);
      await _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >()
          ?.createNotificationChannel(channel);
    } catch (_) {
      _initialized = true;
      _available = false;
      return;
    }

    _initialized = true;
    _available = true;
  }

  Future<bool> requestPermission() async {
    await initialize();
    try {
      final android = _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      final notificationsGranted = await android
          ?.requestNotificationsPermission();
      await android?.requestExactAlarmsPermission();
      return notificationsGranted ?? true;
    } catch (_) {
      return false;
    }
  }

  Future<void> scheduleDeadline(Deadline deadline) async {
    await initialize();
    if (!_available) return;
    if (deadline.id == null) return;

    await cancelDeadline(deadline);
    if (deadline.completed) return;

    final now = DateTime.now();
    for (final offset in reminderOffsets) {
      if (!hasPendingReminder(deadline, offset, now)) continue;

      final scheduled = reminderDateTime(deadline, offset);
      try {
        await _plugin.zonedSchedule(
          notificationId(deadline.id!, offset),
          'Upcoming deadline',
          '${deadline.title} is due in $offset ${offset == 1 ? 'day' : 'days'}',
          tz.TZDateTime.from(scheduled, tz.local),
          NotificationDetails(
            android: AndroidNotificationDetails(
              channel.id,
              channel.name,
              channelDescription: channel.description,
              importance: Importance.high,
              priority: Priority.high,
            ),
          ),
          androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
          payload: 'deadline:${deadline.id}',
        );
      } catch (_) {
        return;
      }
    }
  }

  Future<void> cancelDeadline(Deadline deadline) async {
    await initialize();
    if (!_available) return;
    if (deadline.id == null) return;
    for (final offset in reminderOffsets) {
      await _plugin.cancel(notificationId(deadline.id!, offset));
    }
  }

  Future<void> reconcile(List<Deadline> deadlines) async {
    await initialize();
    if (!_available) return;
    await _plugin.cancelAll();
    for (final deadline in deadlines) {
      await scheduleDeadline(deadline);
    }
  }
}
