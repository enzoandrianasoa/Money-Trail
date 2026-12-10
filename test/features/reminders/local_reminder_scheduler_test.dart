import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
// ignore: depend_on_referenced_packages
import 'package:plugin_platform_interface/plugin_platform_interface.dart';
import 'package:timezone/timezone.dart' as tz;

import 'package:gestiondepense/features/reminders/data/local_reminder_scheduler.dart';

class _FakeWindowsPlatform extends Fake
    with MockPlatformInterfaceMixin
    implements FlutterLocalNotificationsWindows {
  bool initialized = false;
  int zonedScheduleCalls = 0;
  int cancelCalls = 0;

  @override
  Future<bool> initialize({
    required WindowsInitializationSettings settings,
    DidReceiveNotificationResponseCallback? onDidReceiveNotificationResponse,
  }) async {
    initialized = true;
    return true;
  }

  @override
  Future<void> zonedSchedule({
    required int id,
    String? title,
    String? body,
    required tz.TZDateTime scheduledDate,
    String? payload,
    DateTimeComponents? matchDateTimeComponents,
    WindowsNotificationDetails? notificationDetails,
  }) async {
    zonedScheduleCalls++;
  }

  @override
  Future<void> cancel({required int id}) async {
    cancelCalls++;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('LocalReminderScheduler schedules daily reminder on Windows', () async {
    final fakePlatform = _FakeWindowsPlatform();
    FlutterLocalNotificationsPlatform.instance = fakePlatform;
    debugDefaultTargetPlatformOverride = TargetPlatform.windows;

    try {
      final scheduler = LocalReminderScheduler();
      await scheduler.scheduleDailyReminder(hour: 20, minute: 0);
      expect(fakePlatform.initialized, isTrue);
      expect(fakePlatform.zonedScheduleCalls, 1);

      await scheduler.cancelDailyReminder();
      expect(fakePlatform.cancelCalls, 1);
    } finally {
      debugDefaultTargetPlatformOverride = null;
    }
  });

  test('LocalReminderScheduler is a safe no-op on web', () async {
    final scheduler = LocalReminderScheduler(isWeb: true);
    await scheduler.scheduleDailyReminder(hour: 20, minute: 0);
    await scheduler.cancelDailyReminder();
  });
}
