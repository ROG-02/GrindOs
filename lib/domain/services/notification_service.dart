// lib/domain/services/notification_service.dart
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

class NotificationService {
  NotificationService(this._notificationsPlugin);

  static const int _dailyReminderId = 801;
  static const int _streakRiskId = 930;
  static const int _weeklySummaryId = 700;

  final FlutterLocalNotificationsPlugin _notificationsPlugin;

  Future<void> initialize() async {
    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const ios = DarwinInitializationSettings();

    await _notificationsPlugin.initialize(
      const InitializationSettings(android: android, iOS: ios),
    );

    tz.initializeTimeZones();

    await _requestPermissions();
  }

  Future<void> scheduleForDay({
    required DateTime now,
    required bool gymLoggedToday,
    required bool isSunday,
    required int currentStreak,
  }) async {
    await _cancelDailyGymNotifications();

    if (isSunday) {
      await _scheduleWeeklySummary(now: now, currentStreak: currentStreak);
      return;
    }

    if (gymLoggedToday) {
      return;
    }

    await _notificationsPlugin.zonedSchedule(
      _dailyReminderId,
      'Time to train \u{1F4AA}',
      'Log your workout and lock in today.',
      _nextTime(now, const _ClockTime(hour: 20, minute: 0)),
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'grindos_daily',
          'Daily reminders',
          channelDescription: 'Workout reminders',
          importance: Importance.high,
          priority: Priority.high,
        ),
        iOS: DarwinNotificationDetails(),
      ),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
    );

    await _notificationsPlugin.zonedSchedule(
      _streakRiskId,
      'Streak at risk!',
      'Log your workout before midnight.',
      _nextTime(now, const _ClockTime(hour: 21, minute: 30)),
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'grindos_risk',
          'Streak risk reminders',
          channelDescription: 'Late evening streak risk reminders',
          importance: Importance.high,
          priority: Priority.high,
        ),
        iOS: DarwinNotificationDetails(),
      ),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
    );

    await _scheduleWeeklySummary(now: now, currentStreak: currentStreak);
  }

  Future<void> cancelIfGymLoggedToday({required bool gymLoggedToday}) async {
    if (!gymLoggedToday) {
      return;
    }
    await _cancelDailyGymNotifications();
  }

  Future<void> _scheduleWeeklySummary({
    required DateTime now,
    required int currentStreak,
  }) async {
    await _notificationsPlugin.cancel(_weeklySummaryId);

    final nextSunday = _nextSundayAt1900(now);
    await _notificationsPlugin.zonedSchedule(
      _weeklySummaryId,
      'Weekly GrindOS summary',
      'You are on a $currentStreak day streak. Keep momentum this week.',
      nextSunday,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'grindos_weekly',
          'Weekly summaries',
          channelDescription: 'Sunday weekly summary',
          importance: Importance.defaultImportance,
        ),
        iOS: DarwinNotificationDetails(),
      ),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
    );
  }

  Future<void> _cancelDailyGymNotifications() async {
    await _notificationsPlugin.cancel(_dailyReminderId);
    await _notificationsPlugin.cancel(_streakRiskId);
  }

  tz.TZDateTime _nextTime(DateTime now, _ClockTime time) {
    final local = tz.local;
    final candidate = DateTime(
      now.year,
      now.month,
      now.day,
      time.hour,
      time.minute,
    );

    if (candidate.isAfter(now)) {
      return tz.TZDateTime.from(candidate, local);
    }

    return tz.TZDateTime.from(candidate.add(const Duration(days: 1)), local);
  }

  tz.TZDateTime _nextSundayAt1900(DateTime now) {
    final local = tz.local;
    final daysUntilSunday = (DateTime.sunday - now.weekday + 7) % 7;
    final base = DateTime(
      now.year,
      now.month,
      now.day,
    ).add(Duration(days: daysUntilSunday));
    final candidate = DateTime(base.year, base.month, base.day, 19);
    if (candidate.isAfter(now)) {
      return tz.TZDateTime.from(candidate, local);
    }
    return tz.TZDateTime.from(candidate.add(const Duration(days: 7)), local);
  }

  Future<void> _requestPermissions() async {
    await _notificationsPlugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.requestNotificationsPermission();

    await _notificationsPlugin
        .resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin
        >()
        ?.requestPermissions(alert: true, badge: true, sound: true);

    await _notificationsPlugin
        .resolvePlatformSpecificImplementation<
          MacOSFlutterLocalNotificationsPlugin
        >()
        ?.requestPermissions(alert: true, badge: true, sound: true);
  }
}

class _ClockTime {
  const _ClockTime({required this.hour, required this.minute});

  final int hour;
  final int minute;
}
