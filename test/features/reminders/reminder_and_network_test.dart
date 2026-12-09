import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:gestiondepense/app.dart';
import 'package:gestiondepense/core/clock/app_clock.dart';
import 'package:gestiondepense/features/auth/domain/auth_user.dart';
import 'package:gestiondepense/features/auth/presentation/auth_providers.dart';
import 'package:gestiondepense/features/budget/domain/budget.dart';
import 'package:gestiondepense/features/budget/presentation/budget_providers.dart';
import 'package:gestiondepense/features/expenses/domain/expense.dart';
import 'package:gestiondepense/features/expenses/presentation/expense_providers.dart';
import 'package:gestiondepense/features/fixed_charges/presentation/fixed_charge_providers.dart';
import 'package:gestiondepense/features/reminders/presentation/reminder_providers.dart';

import '../../fakes/fake_clock.dart';
import '../../fakes/fake_reminder_scheduler.dart';
import '../../fakes/in_memory_auth_repository.dart';
import '../../fakes/in_memory_budget_repository.dart';
import '../../fakes/in_memory_category_repository.dart';
import '../../fakes/in_memory_expense_repository.dart';
import '../../fakes/in_memory_fixed_charge_repository.dart';
import '../../fakes/in_memory_reminder_preferences_repository.dart';

void main() {
  Widget buildTestApp({
    required InMemoryAuthRepository authRepo,
    required InMemoryBudgetRepository budgetRepo,
    required InMemoryExpenseRepository expenseRepo,
    required InMemoryReminderPreferencesRepository reminderRepo,
    required FakeReminderScheduler scheduler,
    required FakeClock clock,
  }) {
    return ProviderScope(
      overrides: [
        authRepositoryProvider.overrideWithValue(authRepo),
        budgetRepositoryProvider.overrideWithValue(budgetRepo),
        categoryRepositoryProvider.overrideWithValue(
          InMemoryCategoryRepository(),
        ),
        expenseRepositoryProvider.overrideWithValue(expenseRepo),
        fixedChargeRepositoryProvider.overrideWithValue(
          InMemoryFixedChargeRepository(),
        ),
        reminderPreferencesRepositoryProvider.overrideWithValue(reminderRepo),
        reminderSchedulerProvider.overrideWithValue(scheduler),
        clockProvider.overrideWithValue(clock),
      ],
      child: const MoneyTrailApp(),
    );
  }

  testWidgets(
      'student can enable, update time (20h00 default), and disable daily reminder', (
    tester,
  ) async {
    final authRepo = InMemoryAuthRepository(
      initialUser: const AuthUser(id: 'u1', email: 'soavina@univ.mg'),
    );
    final budgetRepo = InMemoryBudgetRepository(
      initialBudgets: const [
        Budget(
          id: 'b1',
          userId: 'u1',
          cycleMonth: '2026-06',
          amountMga: 300000,
        ),
      ],
    );
    final expenseRepo = InMemoryExpenseRepository();
    final reminderRepo = InMemoryReminderPreferencesRepository();
    final scheduler = FakeReminderScheduler();
    final clock = FakeClock(DateTime(2026, 6, 10, 14, 0));
    addTearDown(authRepo.dispose);

    await tester.pumpWidget(
      buildTestApp(
        authRepo: authRepo,
        budgetRepo: budgetRepo,
        expenseRepo: expenseRepo,
        reminderRepo: reminderRepo,
        scheduler: scheduler,
        clock: clock,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Budget & Réglages'));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.byKey(const Key('daily_reminder_time_button')),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();

    expect(find.text('Rappel quotidien'), findsOneWidget);
    expect(
      tester.widget<Text>(find.byKey(const Key('daily_reminder_time_text'))).data,
      '20h00',
    );

    // Enable daily reminder -> schedules at 20:00 and persists.
    await tester.tap(find.byKey(const Key('daily_reminder_switch')));
    await tester.pumpAndSettle();

    expect(scheduler.scheduleCalls, 1);
    expect(scheduler.scheduledHour, 20);
    expect(scheduler.scheduledMinute, 0);
    expect(reminderRepo.currentFor('u1').enabled, isTrue);

    // Change reminder time via TimePicker keyboard input mode -> 21:30.
    await tester.tap(find.byKey(const Key('daily_reminder_time_button')));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.keyboard_outlined));
    await tester.pumpAndSettle();

    final timeInputs = find.byType(TextFormField);
    await tester.enterText(timeInputs.at(0), '21');
    await tester.enterText(timeInputs.at(1), '30');
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();

    expect(
      tester.widget<Text>(find.byKey(const Key('daily_reminder_time_text'))).data,
      '21h30',
    );
    expect(scheduler.scheduleCalls, 2);
    expect(scheduler.scheduledHour, 21);
    expect(scheduler.scheduledMinute, 30);
    expect(reminderRepo.currentFor('u1').hour, 21);
    expect(reminderRepo.currentFor('u1').minute, 30);

    // Disable daily reminder -> cancels notification and persists.
    await tester.tap(find.byKey(const Key('daily_reminder_switch')));
    await tester.pumpAndSettle();

    expect(scheduler.cancelCalls, 1);
    expect(reminderRepo.currentFor('u1').enabled, isFalse);
  });

  testWidgets(
      'network error on read shows clear message and allows retry', (
    tester,
  ) async {
    final authRepo = InMemoryAuthRepository(
      initialUser: const AuthUser(id: 'u1', email: 'soavina@univ.mg'),
    );
    final budgetRepo = InMemoryBudgetRepository(
      initialBudgets: const [
        Budget(
          id: 'b1',
          userId: 'u1',
          cycleMonth: '2026-06',
          amountMga: 300000,
        ),
      ],
    );
    final expenseRepo = InMemoryExpenseRepository(
      initialExpenses: [
        Expense(
          id: 'e1',
          userId: 'u1',
          categoryId: '00000000-0000-0000-0000-000000000001',
          categoryName: 'Alimentation',
          amountMga: 5000,
          date: DateTime(2026, 6, 10),
          note: 'Déjeuner',
        ),
      ],
    );
    final reminderRepo = InMemoryReminderPreferencesRepository();
    final scheduler = FakeReminderScheduler();
    final clock = FakeClock(DateTime(2026, 6, 10, 14, 0));
    addTearDown(authRepo.dispose);

    expenseRepo.nextReadError = const ExpenseFailure(
      'Impossible de charger les dépenses. Vérifie ta connexion.',
    );

    await tester.pumpWidget(
      buildTestApp(
        authRepo: authRepo,
        budgetRepo: budgetRepo,
        expenseRepo: expenseRepo,
        reminderRepo: reminderRepo,
        scheduler: scheduler,
        clock: clock,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Historique'));
    await tester.pumpAndSettle();

    expect(
      find.text('Impossible de charger les dépenses. Vérifie ta connexion.'),
      findsOneWidget,
    );
    expect(find.byKey(const Key('history_retry_button')), findsOneWidget);

    await tester.tap(find.byKey(const Key('history_retry_button')));
    await tester.pumpAndSettle();

    expect(find.text('Déjeuner'), findsOneWidget);
    expect(find.text('5 000 Ar'), findsOneWidget);
  });

  testWidgets(
      'network error on write preserves user input and allows retrying save', (
    tester,
  ) async {
    final authRepo = InMemoryAuthRepository(
      initialUser: const AuthUser(id: 'u1', email: 'soavina@univ.mg'),
    );
    final budgetRepo = InMemoryBudgetRepository(
      initialBudgets: const [
        Budget(
          id: 'b1',
          userId: 'u1',
          cycleMonth: '2026-06',
          amountMga: 300000,
        ),
      ],
    );
    final expenseRepo = InMemoryExpenseRepository();
    final reminderRepo = InMemoryReminderPreferencesRepository();
    final scheduler = FakeReminderScheduler();
    final clock = FakeClock(DateTime(2026, 6, 10, 14, 0));
    addTearDown(authRepo.dispose);

    await tester.pumpWidget(
      buildTestApp(
        authRepo: authRepo,
        budgetRepo: budgetRepo,
        expenseRepo: expenseRepo,
        reminderRepo: reminderRepo,
        scheduler: scheduler,
        clock: clock,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('add_expense_fab')));
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('expense_amount_field')), '5000');
    await tester.tap(
      find.byKey(const Key('category_chip_00000000-0000-0000-0000-000000000001')),
    );
    await tester.enterText(
      find.byKey(const Key('expense_note_field')),
      'Déjeuner',
    );

    expenseRepo.nextError = const ExpenseFailure(
      'Impossible d\'enregistrer la dépense. Vérifie ta connexion.',
    );
    await tester.tap(find.byKey(const Key('expense_save_button')));
    await tester.pumpAndSettle();

    // Error is shown, sheet stays open, and user input is preserved.
    expect(
      find.text('Impossible d\'enregistrer la dépense. Vérifie ta connexion.'),
      findsOneWidget,
    );
    expect(find.text('5000'), findsOneWidget);
    expect(find.text('Déjeuner'), findsOneWidget);
    expect(expenseRepo.allExpenses, isEmpty);

    // Retry save succeeds without re-entering data.
    await tester.tap(find.byKey(const Key('expense_save_button')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('expense_save_button')), findsNothing);
    expect(expenseRepo.allExpenses, hasLength(1));
    expect(
      tester.widget<Text>(find.byKey(const Key('monthly_remaining_amount'))).data,
      '295 000 Ar',
    );
  });
}
