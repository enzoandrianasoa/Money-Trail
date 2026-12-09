import 'package:gestiondepense/features/reminders/domain/reminder_preferences.dart';

/// Persistence boundary for the student's daily reminder preferences.
abstract class ReminderPreferencesRepository {
  /// Loads reminder preferences for [userId], defaulting to disabled at 20:00.
  Future<ReminderPreferences> load({required String userId});

  /// Persists [preferences] for [userId].
  Future<void> save({
    required String userId,
    required ReminderPreferences preferences,
  });
}
