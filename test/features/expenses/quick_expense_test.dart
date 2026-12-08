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

import '../../fakes/fake_clock.dart';
import '../../fakes/in_memory_auth_repository.dart';
import '../../fakes/in_memory_budget_repository.dart';
import '../../fakes/in_memory_category_repository.dart';
import '../../fakes/in_memory_expense_repository.dart';

void main() {
  Widget buildTestApp({
    required InMemoryAuthRepository authRepo,
    required InMemoryBudgetRepository budgetRepo,
    required InMemoryCategoryRepository categoryRepo,
    required InMemoryExpenseRepository expenseRepo,
    required FakeClock clock,
  }) {
    return ProviderScope(
      overrides: [
        authRepositoryProvider.overrideWithValue(authRepo),
        budgetRepositoryProvider.overrideWithValue(budgetRepo),
        categoryRepositoryProvider.overrideWithValue(categoryRepo),
        expenseRepositoryProvider.overrideWithValue(expenseRepo),
        clockProvider.overrideWithValue(clock),
      ],
      child: const MoneyTrailApp(),
    );
  }

  testWidgets('student can add a quick expense via + button and see Reste à vivre update', (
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
    final categoryRepo = InMemoryCategoryRepository();
    final expenseRepo = InMemoryExpenseRepository();
    final clock = FakeClock(DateTime(2026, 6, 1, 12, 0));
    addTearDown(authRepo.dispose);

    await tester.pumpWidget(
      buildTestApp(
        authRepo: authRepo,
        budgetRepo: budgetRepo,
        categoryRepo: categoryRepo,
        expenseRepo: expenseRepo,
        clock: clock,
      ),
    );
    await tester.pumpAndSettle();

    expect(
      tester.widget<Text>(find.byKey(const Key('daily_remaining_amount'))).data,
      '10 000 Ar',
    );

    await tester.tap(find.byKey(const Key('add_expense_fab')));
    await tester.pumpAndSettle();

    for (final name in ['Alimentation', 'Transport', 'Sorties', 'Études', 'Santé', 'Autre']) {
      expect(find.text(name), findsOneWidget);
    }

    await tester.enterText(find.byKey(const Key('expense_amount_field')), '4000');
    await tester.tap(find.text('Alimentation'));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('expense_save_button')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('expense_save_button')), findsNothing);
    expect(expenseRepo.allExpenses, hasLength(1));
    expect(expenseRepo.allExpenses.first.amountMga, 4000);
    expect(expenseRepo.allExpenses.first.categoryName, 'Alimentation');
    expect(expenseRepo.allExpenses.first.date, DateTime(2026, 6, 1));
    expect(expenseRepo.allExpenses.first.note, isNull);

    expect(
      tester.widget<Text>(find.byKey(const Key('daily_remaining_amount'))).data,
      '6 000 Ar',
    );
    expect(
      tester.widget<Text>(find.byKey(const Key('weekly_remaining_amount'))).data,
      '66 000 Ar',
    );
    expect(
      tester.widget<Text>(find.byKey(const Key('monthly_remaining_amount'))).data,
      '296 000 Ar',
    );
    expect(
      tester
          .widget<LinearProgressIndicator>(
            find.byKey(const Key('daily_progress_indicator')),
          )
          .value,
      closeTo(0.4, 0.001),
    );
  });

  testWidgets('student can optionally pick an earlier date and add a note', (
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
    final categoryRepo = InMemoryCategoryRepository();
    final expenseRepo = InMemoryExpenseRepository();
    // Day 2 (2026-06-02): 29 remaining days
    final clock = FakeClock(DateTime(2026, 6, 2, 10, 0));
    addTearDown(authRepo.dispose);

    await tester.pumpWidget(
      buildTestApp(
        authRepo: authRepo,
        budgetRepo: budgetRepo,
        categoryRepo: categoryRepo,
        expenseRepo: expenseRepo,
        clock: clock,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('add_expense_fab')));
    await tester.pumpAndSettle();

    expect(find.text("Aujourd'hui"), findsOneWidget);
    await tester.tap(find.byKey(const Key('expense_date_button')));
    await tester.pumpAndSettle();

    // Pick day 1 (yesterday, 2026-06-01)
    await tester.tap(find.text('1'));
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();

    expect(find.text('01/06/2026'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('expense_amount_field')), '10000');
    await tester.tap(find.text('Transport'));
    await tester.enterText(
      find.byKey(const Key('expense_note_field')),
      'Taxi-be campus',
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('expense_save_button')));
    await tester.pumpAndSettle();

    expect(expenseRepo.allExpenses, hasLength(1));
    expect(expenseRepo.allExpenses.first.date, DateTime(2026, 6, 1));
    expect(expenseRepo.allExpenses.first.note, 'Taxi-be campus');
    expect(expenseRepo.allExpenses.first.categoryName, 'Transport');

    // (300 000 - 10 000) / 29 = 10 000 Ar daily quota, 0 spent today -> 10 000 Ar
    expect(
      tester.widget<Text>(find.byKey(const Key('daily_remaining_amount'))).data,
      '10 000 Ar',
    );
    expect(
      tester.widget<Text>(find.byKey(const Key('monthly_remaining_amount'))).data,
      '290 000 Ar',
    );
  });

  testWidgets('quick expense sheet validates category selection and surfaces save errors', (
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
    final categoryRepo = InMemoryCategoryRepository();
    final expenseRepo = InMemoryExpenseRepository()
      ..nextError = const ExpenseFailure('Connexion impossible');
    final clock = FakeClock(DateTime(2026, 6, 1, 12, 0));
    addTearDown(authRepo.dispose);

    await tester.pumpWidget(
      buildTestApp(
        authRepo: authRepo,
        budgetRepo: budgetRepo,
        categoryRepo: categoryRepo,
        expenseRepo: expenseRepo,
        clock: clock,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('add_expense_fab')));
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('expense_amount_field')), '2500');
    await tester.tap(find.byKey(const Key('expense_save_button')));
    await tester.pumpAndSettle();

    expect(find.text('Choisis une catégorie'), findsOneWidget);
    expect(expenseRepo.allExpenses, isEmpty);

    await tester.tap(find.text('Santé'));
    await tester.tap(find.byKey(const Key('expense_save_button')));
    await tester.pumpAndSettle();

    expect(find.text('Connexion impossible'), findsOneWidget);
    expect(find.byKey(const Key('expense_save_button')), findsOneWidget);
    expect(expenseRepo.allExpenses, isEmpty);
  });

  testWidgets('overspending shows negative Reste à vivre with alert without blocking new expenses', (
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
    final categoryRepo = InMemoryCategoryRepository();
    final expenseRepo = InMemoryExpenseRepository();
    final clock = FakeClock(DateTime(2026, 6, 1, 12, 0));
    addTearDown(authRepo.dispose);

    await tester.pumpWidget(
      buildTestApp(
        authRepo: authRepo,
        budgetRepo: budgetRepo,
        categoryRepo: categoryRepo,
        expenseRepo: expenseRepo,
        clock: clock,
      ),
    );
    await tester.pumpAndSettle();

    // First expense exceeds today's 10 000 Ar quota -> -15 000 Ar
    await tester.tap(find.byKey(const Key('add_expense_fab')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('expense_amount_field')), '25000');
    await tester.tap(find.text('Sorties'));
    await tester.tap(find.byKey(const Key('expense_save_button')));
    await tester.pumpAndSettle();

    expect(
      tester.widget<Text>(find.byKey(const Key('daily_remaining_amount'))).data,
      '-15 000 Ar',
    );
    expect(
      tester
          .widget<LinearProgressIndicator>(
            find.byKey(const Key('daily_progress_indicator')),
          )
          .value,
      1.0,
    );
    expect(find.text('Quota du jour dépassé'), findsOneWidget);

    // + FAB is still accessible when overspent: record another expense
    await tester.tap(find.byKey(const Key('add_expense_fab')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('expense_amount_field')), '290000');
    await tester.tap(find.text('Études'));
    await tester.tap(find.byKey(const Key('expense_save_button')));
    await tester.pumpAndSettle();

    expect(
      tester.widget<Text>(find.byKey(const Key('daily_remaining_amount'))).data,
      '-305 000 Ar',
    );
    expect(
      tester.widget<Text>(find.byKey(const Key('monthly_remaining_amount'))).data,
      '-15 000 Ar',
    );
    expect(expenseRepo.allExpenses, hasLength(2));
  });
}
