import 'package:gestiondepense/features/reminders/domain/reminder_preferences.dart';
import 'package:gestiondepense/features/reminders/domain/reminder_scheduler.dart';

/// In-memory [ReminderScheduler] fake recording schedule/cancel calls in tests.
class FakeReminderScheduler implements ReminderScheduler {
  int scheduleCalls = 0;
  int cancelCalls = 0;
  int? scheduledHour;
  int? scheduledMinute;
  ReminderFailure? nextError;

  @override
  Future<void> scheduleDailyReminder({
    required int hour,
    required int minute,
  }) async {
    final error = nextError;
    if (error != null) {
      nextError = null;
      throw error;
    }
    scheduleCalls++;
    scheduledHour = hour;
    scheduledMinute = minute;
  }

  @override
  Future<void> cancelDailyReminder() async {
    final error = nextError;
    if (error != null) {
      nextError = null;
      throw error;
    }
    cancelCalls++;
    scheduledHour = null;
    scheduledMinute = null;
  }
}
