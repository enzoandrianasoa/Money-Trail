import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

import 'package:gestiondepense/features/reminders/domain/reminder_preferences.dart';
import 'package:gestiondepense/features/reminders/domain/reminder_scheduler.dart';

/// [ReminderScheduler] backed by `flutter_local_notifications`.
class LocalReminderScheduler implements ReminderScheduler {
  LocalReminderScheduler({
    FlutterLocalNotificationsPlugin? plugin,
    this.isWeb = kIsWeb,
  }) : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  static const int _dailyReminderId = 1001;
  static const String _channelId = 'daily_expense_reminder';
  static const String _channelName = 'Rappel quotidien';

  final FlutterLocalNotificationsPlugin _plugin;
  final bool isWeb;
  bool _initialized = false;

  Future<void> _ensureInitialized() async {
    if (_initialized) return;
    tz.initializeTimeZones();
    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const darwinSettings = DarwinInitializationSettings();
    const linuxSettings = LinuxInitializationSettings(
      defaultActionName: 'Ouvrir la notification',
    );
    const windowsSettings = WindowsInitializationSettings(
      appName: 'Money Trail',
      appUserModelId: 'com.gestiondepense.moneytrail',
      guid: 'd49b0314-ee7a-4626-bf79-97cdb8a991bb',
    );
    const settings = InitializationSettings(
      android: androidSettings,
      iOS: darwinSettings,
      macOS: darwinSettings,
      linux: linuxSettings,
      windows: windowsSettings,
    );
    await _plugin.initialize(settings: settings);
    _initialized = true;
  }

  tz.TZDateTime _nextInstanceOfTime(int hour, int minute) {
    final now = DateTime.now();
    var scheduledLocal = DateTime(now.year, now.month, now.day, hour, minute);
    if (scheduledLocal.isBefore(now)) {
      scheduledLocal = scheduledLocal.add(const Duration(days: 1));
    }
    return tz.TZDateTime.from(scheduledLocal, tz.UTC);
  }

  Future<void> _requestPermissions() async {
    await _plugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();
    await _plugin
        .resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin>()
        ?.requestPermissions(alert: true, badge: true, sound: true);
  }

  @override
  Future<void> scheduleDailyReminder({
    required int hour,
    required int minute,
  }) async {
    if (isWeb) return;
    try {
      await _ensureInitialized();
      await _requestPermissions();
      const details = NotificationDetails(
        android: AndroidNotificationDetails(
          _channelId,
          _channelName,
          channelDescription: 'Rappel quotidien pour noter tes dépenses',
          importance: Importance.defaultImportance,
          priority: Priority.defaultPriority,
        ),
        iOS: DarwinNotificationDetails(),
        macOS: DarwinNotificationDetails(),
        linux: LinuxNotificationDetails(),
        windows: WindowsNotificationDetails(),
      );
      await _plugin.zonedSchedule(
        id: _dailyReminderId,
        title: 'Money Trail',
        body: 'N\'oublie pas de noter tes dépenses du jour !',
        scheduledDate: _nextInstanceOfTime(hour, minute),
        notificationDetails: details,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        matchDateTimeComponents: DateTimeComponents.time,
      );
    } catch (_) {
      throw const ReminderFailure(
        'Impossible de programmer le rappel quotidien sur cet appareil.',
      );
    }
  }

  @override
  Future<void> cancelDailyReminder() async {
    if (isWeb) return;
    try {
      await _ensureInitialized();
      await _plugin.cancel(id: _dailyReminderId);
    } catch (_) {
      throw const ReminderFailure(
        'Impossible d\'annuler le rappel quotidien.',
      );
    }
  }
}
