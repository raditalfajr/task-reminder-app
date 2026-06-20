import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz_data;

class NotificationService {
  static final FlutterLocalNotificationsPlugin notifications =
      FlutterLocalNotificationsPlugin();

  static Future<void> cancelTaskNotifications(
    String docId,
  ) async {
    final baseId = docId.hashCode.abs();

    await notifications.cancel(baseId + 1);
    await notifications.cancel(baseId + 2);
    await notifications.cancel(baseId + 3);
    await notifications.cancel(baseId + 4);
  }

  static Future<void> showInstantNotification(
    String title,
    String body,
  ) async {
    const androidDetails = AndroidNotificationDetails(
      'task_reminder_channel',
      'Task Reminder',
      importance: Importance.max,
      priority: Priority.high,
    );

    const details = NotificationDetails(
      android: androidDetails,
    );

    await notifications.show(
      999,
      title,
      body,
      details,
    );
  }

  static Future<void> init() async {
    tz_data.initializeTimeZones();

    tz.setLocalLocation(
      tz.getLocation('Asia/Jakarta'),
    );

    const android = AndroidInitializationSettings(
      '@mipmap/ic_launcher',
    );

    const settings = InitializationSettings(
      android: android,
    );

    await notifications.initialize(settings);
  }

  static Future<void> requestPermission() async {
    await notifications
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();
  }

  static Future<void> scheduleNotification({
    required int id,
    required String title,
    required String body,
    required DateTime scheduleTime,
  }) async {
    const AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
      'task_reminder_channel',
      'Task Reminder',
      channelDescription: 'Channel notifikasi Task Reminder',
      importance: Importance.max,
      priority: Priority.high,
    );

    await notifications.zonedSchedule(
      id,
      title,
      body,
      tz.TZDateTime.from(scheduleTime, tz.local),
      const NotificationDetails(
        android: androidDetails,
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
    );
  }

  static Future<void> scheduleDeadlineNotifications({
    required String docId,
    required String mataKuliah,
    required String judul,
    required DateTime deadline,
  }) async {
    final now = DateTime.now();
    final baseId = docId.hashCode.abs();
    final reminder24 = deadline.subtract(
      const Duration(hours: 24),
    );

    final reminder12 = deadline.subtract(
      const Duration(hours: 12),
    );

    final reminder6 = deadline.subtract(
      const Duration(hours: 6),
    );

    if (reminder24.isAfter(now)) {
      await scheduleNotification(
        id: baseId + 1,
        title: 'Deadline 24 Jam Lagi',
        body: '$judul ($mataKuliah)',
        scheduleTime: reminder24,
      );
    }

    if (reminder12.isAfter(now)) {
      await scheduleNotification(
        id: baseId + 2,
        title: 'Deadline 12 Jam Lagi',
        body: '$judul ($mataKuliah)',
        scheduleTime: reminder12,
      );
    }

    if (reminder6.isAfter(now)) {
      await scheduleNotification(
        id: baseId + 3,
        title: 'Deadline 6 Jam Lagi',
        body: '$judul ($mataKuliah)',
        scheduleTime: reminder6,
      );
    }

    if (deadline.isAfter(now)) {
      await scheduleNotification(
        id: baseId + 4,
        title: 'Deadline Sekarang!',
        body: '$judul ($mataKuliah)',
        scheduleTime: deadline,
      );
    }
  }
}