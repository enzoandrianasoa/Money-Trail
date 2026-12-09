/// User preferences for the daily expense-logging reminder.
class ReminderPreferences {
  const ReminderPreferences({
    this.enabled = false,
    this.hour = 20,
    this.minute = 0,
  });

  final bool enabled;
  final int hour;
  final int minute;

  ReminderPreferences copyWith({
    bool? enabled,
    int? hour,
    int? minute,
  }) {
    return ReminderPreferences(
      enabled: enabled ?? this.enabled,
      hour: hour ?? this.hour,
      minute: minute ?? this.minute,
    );
  }
}

/// Domain failure thrown by reminder preference or notification operations.
class ReminderFailure implements Exception {
  const ReminderFailure(this.message);

  final String message;

  @override
  String toString() => message;
}
