import 'package:shared_preferences/shared_preferences.dart';

import 'package:gestiondepense/features/reminders/domain/reminder_preferences.dart';
import 'package:gestiondepense/features/reminders/domain/reminder_preferences_repository.dart';

/// [ReminderPreferencesRepository] backed by [SharedPreferences].
class SharedPreferencesReminderRepository implements ReminderPreferencesRepository {
  static String _enabledKey(String userId) => 'reminder_enabled_$userId';
  static String _hourKey(String userId) => 'reminder_hour_$userId';
  static String _minuteKey(String userId) => 'reminder_minute_$userId';

  @override
  Future<ReminderPreferences> load({required String userId}) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return ReminderPreferences(
        enabled: prefs.getBool(_enabledKey(userId)) ?? false,
        hour: prefs.getInt(_hourKey(userId)) ?? 20,
        minute: prefs.getInt(_minuteKey(userId)) ?? 0,
      );
    } catch (_) {
      throw const ReminderFailure(
        'Impossible de charger les préférences de rappel.',
      );
    }
  }

  @override
  Future<void> save({
    required String userId,
    required ReminderPreferences preferences,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_enabledKey(userId), preferences.enabled);
      await prefs.setInt(_hourKey(userId), preferences.hour);
      await prefs.setInt(_minuteKey(userId), preferences.minute);
    } catch (_) {
      throw const ReminderFailure(
        'Impossible d\'enregistrer les préférences de rappel.',
      );
    }
  }
}
