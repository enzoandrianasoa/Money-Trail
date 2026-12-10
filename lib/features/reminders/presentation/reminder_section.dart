import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:gestiondepense/features/auth/presentation/auth_providers.dart';
import 'package:gestiondepense/features/budget/presentation/budget_providers.dart';
import 'package:gestiondepense/features/reminders/domain/reminder_preferences.dart';
import 'package:gestiondepense/features/reminders/presentation/reminder_providers.dart';

/// Section in Budget & Réglages for configuring the daily local expense reminder.
class ReminderSection extends ConsumerWidget {
  const ReminderSection({super.key});

  String _formatTime(int hour, int minute) {
    final h = hour.toString().padLeft(2, '0');
    final m = minute.toString().padLeft(2, '0');
    return '${h}h$m';
  }

  Future<void> _applyPreferences(
    BuildContext context,
    WidgetRef ref,
    ReminderPreferences next,
  ) async {
    final user = ref.read(authStateProvider).value;
    if (user == null) return;

    try {
      final scheduler = ref.read(reminderSchedulerProvider);
      if (next.enabled) {
        await scheduler.scheduleDailyReminder(
          hour: next.hour,
          minute: next.minute,
        );
      } else {
        await scheduler.cancelDailyReminder();
      }
      await ref.read(reminderPreferencesRepositoryProvider).save(
            userId: user.id,
            preferences: next,
          );
      ref.read(cycleRefreshProvider.notifier).refresh();
    } on ReminderFailure catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.message)),
        );
      }
    }
  }

  Future<void> _pickTime(
    BuildContext context,
    WidgetRef ref,
    ReminderPreferences current,
  ) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: current.hour, minute: current.minute),
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
        child: child!,
      ),
    );
    if (picked == null || !context.mounted) return;

    await _applyPreferences(
      context,
      ref,
      current.copyWith(hour: picked.hour, minute: picked.minute),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final prefsAsync = ref.watch(reminderPreferencesProvider);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Rappel quotidien',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            prefsAsync.when(
              loading: () => const Center(
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: 12),
                  child: CircularProgressIndicator(),
                ),
              ),
              error: (error, _) => Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    error.toString(),
                    style: TextStyle(color: theme.colorScheme.error),
                  ),
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed: () =>
                        ref.read(cycleRefreshProvider.notifier).refresh(),
                    child: const Text('Réessayer'),
                  ),
                ],
              ),
              data: (prefs) => Column(
                children: [
                  SwitchListTile(
                    key: const Key('daily_reminder_switch'),
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Rappel de saisie des dépenses'),
                    subtitle: const Text(
                      'Pense à noter tes dépenses chaque jour',
                    ),
                    value: prefs.enabled,
                    onChanged: (value) => _applyPreferences(
                      context,
                      ref,
                      prefs.copyWith(enabled: value),
                    ),
                  ),
                  ListTile(
                    key: const Key('daily_reminder_time_button'),
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.notifications_active_outlined),
                    title: const Text('Heure du rappel'),
                    trailing: Text(
                      _formatTime(prefs.hour, prefs.minute),
                      key: const Key('daily_reminder_time_text'),
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    onTap: () => _pickTime(context, ref, prefs),
                  ),
                  if (kIsWeb)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(
                        'Note : les notifications automatiques nécessitent l\'application mobile (Android / iOS).',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
