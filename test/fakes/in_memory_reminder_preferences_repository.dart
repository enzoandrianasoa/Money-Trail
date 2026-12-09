import 'package:gestiondepense/features/reminders/domain/reminder_preferences.dart';
import 'package:gestiondepense/features/reminders/domain/reminder_preferences_repository.dart';

/// In-memory [ReminderPreferencesRepository] fake for widget tests.
class InMemoryReminderPreferencesRepository
    implements ReminderPreferencesRepository {
  InMemoryReminderPreferencesRepository({
    Map<String, ReminderPreferences>? initialByUser,
  }) : _byUser = Map.of(initialByUser ?? const {});

  final Map<String, ReminderPreferences> _byUser;
  ReminderFailure? nextError;

  ReminderPreferences currentFor(String userId) =>
      _byUser[userId] ?? const ReminderPreferences();

  @override
  Future<ReminderPreferences> load({required String userId}) async {
    final error = nextError;
    if (error != null) {
      nextError = null;
      throw error;
    }
    return _byUser[userId] ?? const ReminderPreferences();
  }

  @override
  Future<void> save({
    required String userId,
    required ReminderPreferences preferences,
  }) async {
    final error = nextError;
    if (error != null) {
      nextError = null;
      throw error;
    }
    _byUser[userId] = preferences;
  }
}
