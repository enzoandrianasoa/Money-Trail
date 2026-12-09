import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:gestiondepense/app.dart';
import 'package:gestiondepense/core/clock/app_clock.dart';
import 'package:gestiondepense/features/auth/domain/auth_user.dart';
import 'package:gestiondepense/features/auth/presentation/auth_providers.dart';
import 'package:gestiondepense/features/budget/domain/budget.dart';
import 'package:gestiondepense/features/budget/domain/remaining_budget_calculator.dart';
import 'package:gestiondepense/features/budget/presentation/budget_providers.dart';
import 'package:gestiondepense/features/expenses/presentation/expense_providers.dart';
import 'package:gestiondepense/features/reminders/presentation/reminder_providers.dart';

import '../../fakes/fake_clock.dart';
import '../../fakes/fake_reminder_scheduler.dart';
import '../../fakes/in_memory_auth_repository.dart';
import '../../fakes/in_memory_budget_repository.dart';
import '../../fakes/in_memory_category_repository.dart';
import '../../fakes/in_memory_reminder_preferences_repository.dart';

void main() {
  Widget buildTestApp({
    required InMemoryAuthRepository authRepo,
    required InMemoryBudgetRepository budgetRepo,
    required FakeClock clock,
    List<CycleExpense> expenses = const [],
  }) {
    return ProviderScope(
      overrides: [
        authRepositoryProvider.overrideWithValue(authRepo),
        budgetRepositoryProvider.overrideWithValue(budgetRepo),
        categoryRepositoryProvider.overrideWithValue(
          InMemoryCategoryRepository(),
        ),
        reminderPreferencesRepositoryProvider.overrideWithValue(
          InMemoryReminderPreferencesRepository(),
        ),
        reminderSchedulerProvider.overrideWithValue(FakeReminderScheduler()),
        clockProvider.overrideWithValue(clock),
        currentCycleExpensesProvider.overrideWithValue(expenses),
      ],
      child: const MoneyTrailApp(),
    );
  }

  testWidgets('new student without budget is guided to set monthly MGA budget and sees Reste à vivre', (
    tester,
  ) async {
    final authRepo = InMemoryAuthRepository(
      initialUser: const AuthUser(id: 'u1', email: 'soavina@univ.mg'),
    );
    final budgetRepo = InMemoryBudgetRepository();
    // 2026-06-01 is Monday, 30 days in June
    final clock = FakeClock(DateTime(2026, 6, 1, 9, 0));
    addTearDown(authRepo.dispose);

    await tester.pumpWidget(
      buildTestApp(authRepo: authRepo, budgetRepo: budgetRepo, clock: clock),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('budget_onboarding_card')), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('budget_amount_field')),
      '300000',
    );
    await tester.tap(find.byKey(const Key('budget_save_button')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('budget_onboarding_card')), findsNothing);
    expect(find.text('Accueil — Reste à vivre'), findsOneWidget);

    final dailyText = tester.widget<Text>(find.byKey(const Key('daily_remaining_amount')));
    final weeklyText = tester.widget<Text>(find.byKey(const Key('weekly_remaining_amount')));
    final monthlyText = tester.widget<Text>(find.byKey(const Key('monthly_remaining_amount')));

    expect(dailyText.data, '10 000 Ar');
    expect(weeklyText.data, '70 000 Ar');
    expect(monthlyText.data, '300 000 Ar');
    expect(find.byKey(const Key('daily_progress_indicator')), findsOneWidget);
  });

  testWidgets('student can update monthly budget from Budget & Réglages', (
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
    final clock = FakeClock(DateTime(2026, 6, 1, 9, 0));
    addTearDown(authRepo.dispose);

    await tester.pumpWidget(
      buildTestApp(authRepo: authRepo, budgetRepo: budgetRepo, clock: clock),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Budget & Réglages'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('settings_budget_amount_field')),
      '600000',
    );
    await tester.tap(find.byKey(const Key('settings_budget_save_button')));
    await tester.pumpAndSettle();

    expect(find.text('Budget mis à jour (600 000 Ar)'), findsOneWidget);

    await tester.tap(find.text('Accueil'));
    await tester.pumpAndSettle();

    final dailyText = tester.widget<Text>(find.byKey(const Key('daily_remaining_amount')));
    final weeklyText = tester.widget<Text>(find.byKey(const Key('weekly_remaining_amount')));
    final monthlyText = tester.widget<Text>(find.byKey(const Key('monthly_remaining_amount')));

    expect(dailyText.data, '20 000 Ar');
    expect(weeklyText.data, '140 000 Ar');
    expect(monthlyText.data, '600 000 Ar');
  });

  testWidgets('simulated day transition via AppClock recalculates Approach B Reste à vivre', (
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
    final clock = FakeClock(DateTime(2026, 6, 1, 18, 0));
    final expenses = [
      CycleExpense(date: DateTime(2026, 6, 1, 14, 0), amountMga: 39000),
    ];
    addTearDown(authRepo.dispose);

    await tester.pumpWidget(
      buildTestApp(
        authRepo: authRepo,
        budgetRepo: budgetRepo,
        clock: clock,
        expenses: expenses,
      ),
    );
    await tester.pumpAndSettle();

    // Day 1: quota 10 000 - spent 39 000 = -29 000 Ar
    expect(
      tester.widget<Text>(find.byKey(const Key('daily_remaining_amount'))).data,
      '-29 000 Ar',
    );

    // Advance to Day 2 (2026-06-02) and simulate app resume
    clock.advanceDays(1);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();

    // Day 2: (300 000 - 39 000) / 29 remaining days = 9 000 Ar
    expect(
      tester.widget<Text>(find.byKey(const Key('daily_remaining_amount'))).data,
      '9 000 Ar',
    );
  });

  testWidgets('budget load error surfaces immediately with retry button instead of spinning', (
    tester,
  ) async {
    final authRepo = InMemoryAuthRepository(
      initialUser: const AuthUser(id: 'u1', email: 'soavina@univ.mg'),
    );
    final budgetRepo = InMemoryBudgetRepository()
      ..nextError = const BudgetFailure('permission denied for table budgets');
    final clock = FakeClock(DateTime(2026, 6, 1, 9, 0));
    addTearDown(authRepo.dispose);

    await tester.pumpWidget(
      buildTestApp(authRepo: authRepo, budgetRepo: budgetRepo, clock: clock),
    );
    await tester.pumpAndSettle();

    expect(find.text('permission denied for table budgets'), findsOneWidget);
    expect(find.text('Réessayer'), findsOneWidget);

    await tester.tap(find.text('Réessayer'));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('budget_onboarding_card')), findsOneWidget);
  });
}
