import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest_all.dart' as tz_data;

class LocalReminderScheduler {
  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  static const _channelId = 'zenith_reminders';
  static const _channelName = 'Problem Reminders';
  static const _channelDesc = 'Reminders to solve your daily LeetCode problems';

  Future<void> initialize() async {
    tz_data.initializeTimeZones();

    const androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const darwinSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const initSettings = InitializationSettings(
      android: androidSettings,
      iOS: darwinSettings,
      macOS: darwinSettings,
    );

    await _plugin.initialize(initSettings);
  }

  Future<void> scheduleReminders({
    required String template,
    required List<String> customTimes,
    required String timezone,
    required String problemTitle,
  }) async {
    await cancelAll();

    final times = _resolveReminderTimes(template, customTimes);
    final location = tz.getLocation(timezone);

    for (int i = 0; i < times.length; i++) {
      final parts = times[i].split(':');
      final hour = int.parse(parts[0]);
      final minute = int.parse(parts[1]);

      final now = tz.TZDateTime.now(location);
      var scheduledDate = tz.TZDateTime(
        location,
        now.year,
        now.month,
        now.day,
        hour,
        minute,
      );

      // If time already passed today, schedule for tomorrow
      if (scheduledDate.isBefore(now)) {
        scheduledDate = scheduledDate.add(const Duration(days: 1));
      }

      await _plugin.zonedSchedule(
        i,
        'Zenith - Time to solve!',
        'You still have "$problemTitle" waiting',
        scheduledDate,
        NotificationDetails(
          android: const AndroidNotificationDetails(
            _channelId,
            _channelName,
            channelDescription: _channelDesc,
            importance: Importance.high,
            priority: Priority.high,
          ),
          iOS: const DarwinNotificationDetails(
            presentAlert: true,
            presentBadge: true,
            presentSound: true,
          ),
        ),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
        matchDateTimeComponents: DateTimeComponents.time,
      );
    }
  }

  Future<void> cancelAll() async {
    await _plugin.cancelAll();
  }

  List<String> _resolveReminderTimes(String template, List<String> customTimes) {
    switch (template) {
      case 'gentle':
        return ['09:00', '19:00'];
      case 'moderate':
        return ['09:00', '12:00', '17:00', '21:00'];
      case 'aggressive':
        return ['08:00', '10:00', '12:00', '14:00', '16:00', '18:00', '20:00', '22:00'];
      case 'custom':
        return customTimes;
      default:
        return ['09:00', '19:00'];
    }
  }
}
