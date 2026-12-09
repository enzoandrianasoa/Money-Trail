/// Local notification scheduling boundary for the daily expense reminder.
abstract class ReminderScheduler {
  /// Schedules a daily local notification at [hour]:[minute] local time.
  Future<void> scheduleDailyReminder({
    required int hour,
    required int minute,
  });

  /// Cancels any previously scheduled daily reminder notification.
  Future<void> cancelDailyReminder();
}
