import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:gestiondepense/features/auth/presentation/auth_providers.dart';
import 'package:gestiondepense/features/budget/presentation/budget_providers.dart';
import 'package:gestiondepense/features/reminders/data/local_reminder_scheduler.dart';
import 'package:gestiondepense/features/reminders/data/shared_preferences_reminder_repository.dart';
import 'package:gestiondepense/features/reminders/domain/reminder_preferences.dart';
import 'package:gestiondepense/features/reminders/domain/reminder_preferences_repository.dart';
import 'package:gestiondepense/features/reminders/domain/reminder_scheduler.dart';

/// Provides the active [ReminderPreferencesRepository] (overridden in tests).
final reminderPreferencesRepositoryProvider =
    Provider<ReminderPreferencesRepository>(
  (ref) => SharedPreferencesReminderRepository(),
);

/// Provides the active [ReminderScheduler] (overridden in tests).
final reminderSchedulerProvider = Provider<ReminderScheduler>(
  (ref) => LocalReminderScheduler(),
);

/// Loads daily reminder preferences for the authenticated student.
final reminderPreferencesProvider = FutureProvider<ReminderPreferences>(
  (ref) async {
    ref.watch(cycleRefreshProvider);
    final user = ref.watch(authStateProvider).value;
    if (user == null) return const ReminderPreferences();

    final repo = ref.watch(reminderPreferencesRepositoryProvider);
    return repo.load(userId: user.id);
  },
  retry: (retryCount, error) => null,
);
