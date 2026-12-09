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

import '../../fakes/fake_clock.dart';
import '../../fakes/in_memory_auth_repository.dart';
import '../../fakes/in_memory_budget_repository.dart';
import '../../fakes/in_memory_category_repository.dart';
import '../../fakes/in_memory_expense_repository.dart';
import '../../fakes/in_memory_fixed_charge_repository.dart';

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
        fixedChargeRepositoryProvider.overrideWithValue(
          InMemoryFixedChargeRepository(),
        ),
        clockProvider.overrideWithValue(clock),
      ],
      child: const MoneyTrailApp(),
    );
  }

  testWidgets('Historique groups current cycle expenses by day from newest to oldest', (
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
    final expenseRepo = InMemoryExpenseRepository(
      initialExpenses: [
        Expense(
          id: 'e1',
          userId: 'u1',
          categoryId: '00000000-0000-0000-0000-000000000002',
          categoryName: 'Transport',
          amountMga: 1200,
          date: DateTime(2026, 6, 3),
          note: 'Taxi-be',
        ),
        Expense(
          id: 'e2',
          userId: 'u1',
          categoryId: '00000000-0000-0000-0000-000000000001',
          categoryName: 'Alimentation',
          amountMga: 5000,
          date: DateTime(2026, 6, 10),
          note: 'Déjeuner',
        ),
        Expense(
          id: 'e3',
          userId: 'u1',
          categoryId: '00000000-0000-0000-0000-000000000004',
          categoryName: 'Études',
          amountMga: 2500,
          date: DateTime(2026, 6, 9),
        ),
        // Previous month expense should not appear in current cycle history.
        Expense(
          id: 'e-prev',
          userId: 'u1',
          categoryId: '00000000-0000-0000-0000-000000000001',
          categoryName: 'Alimentation',
          amountMga: 9900,
          date: DateTime(2026, 5, 28),
          note: 'Mois précédent',
        ),
      ],
    );
    final clock = FakeClock(DateTime(2026, 6, 10, 14, 0));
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

    await tester.tap(find.text('Historique'));
    await tester.pumpAndSettle();

    expect(find.text('Historique des dépenses'), findsOneWidget);
    expect(find.text('Mois précédent'), findsNothing);
    expect(find.text('9 900 Ar'), findsNothing);

    final todayHeader = find.text("Aujourd'hui");
    final yesterdayHeader = find.text('Hier');
    final olderHeader = find.text('03/06/2026');

    expect(todayHeader, findsOneWidget);
    expect(yesterdayHeader, findsOneWidget);
    expect(olderHeader, findsOneWidget);

    // Ordered from newest day to oldest day.
    expect(
      tester.getTopLeft(todayHeader).dy,
      lessThan(tester.getTopLeft(yesterdayHeader).dy),
    );
    expect(
      tester.getTopLeft(yesterdayHeader).dy,
      lessThan(tester.getTopLeft(olderHeader).dy),
    );

    expect(find.text('5 000 Ar'), findsOneWidget);
    expect(find.text('Déjeuner'), findsOneWidget);
    expect(find.text('2 500 Ar'), findsOneWidget);
    expect(find.text('1 200 Ar'), findsOneWidget);
    expect(find.text('Taxi-be'), findsOneWidget);
  });

  testWidgets('student can filter expenses by category and by date', (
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
        Expense(
          id: 'e2',
          userId: 'u1',
          categoryId: '00000000-0000-0000-0000-000000000002',
          categoryName: 'Transport',
          amountMga: 1200,
          date: DateTime(2026, 6, 10),
          note: 'Bus',
        ),
        Expense(
          id: 'e3',
          userId: 'u1',
          categoryId: '00000000-0000-0000-0000-000000000001',
          categoryName: 'Alimentation',
          amountMga: 3000,
          date: DateTime(2026, 6, 8),
          note: 'Dîner',
        ),
      ],
    );
    final clock = FakeClock(DateTime(2026, 6, 10, 14, 0));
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

    await tester.tap(find.text('Historique'));
    await tester.pumpAndSettle();

    // Filter by category: Alimentation
    await tester.tap(
      find.byKey(const Key('history_filter_category_00000000-0000-0000-0000-000000000001')),
    );
    await tester.pumpAndSettle();

    expect(find.text('Déjeuner'), findsOneWidget);
    expect(find.text('Dîner'), findsOneWidget);
    expect(find.text('Bus'), findsNothing);

    // Combine with date filter: 8 juin 2026
    await tester.tap(find.byKey(const Key('history_filter_date_button')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('8'));
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();

    expect(find.text('Dîner'), findsOneWidget);
    expect(find.text('Déjeuner'), findsNothing);
    expect(find.text('Bus'), findsNothing);

    // Clear date filter and reset category filter to Toutes
    await tester.tap(find.byKey(const Key('history_filter_date_clear')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('history_filter_category_all')));
    await tester.pumpAndSettle();

    expect(find.text('Déjeuner'), findsOneWidget);
    expect(find.text('Dîner'), findsOneWidget);
    expect(find.text('Bus'), findsOneWidget);
  });

  testWidgets('student can edit an expense and Reste à vivre recalculates immediately', (
    tester,
  ) async {
    final authRepo = InMemoryAuthRepository(
      initialUser: const AuthUser(id: 'u1', email: 'soavina@univ.mg'),
    );
    // 30-day month (June), day 10 -> 21 remaining days (10..30).
    // Budget 300 000, no fixed charges, 1 expense of 5 000 on June 10:
    // Morning quota = 300 000 ~/ 21 = 14 285; today remaining = 14 285 - 5 000 = 9 285.
    // Monthly remaining = 300 000 - 5 000 = 295 000.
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
    final clock = FakeClock(DateTime(2026, 6, 10, 14, 0));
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
      tester.widget<Text>(find.byKey(const Key('monthly_remaining_amount'))).data,
      '295 000 Ar',
    );

    await tester.tap(find.text('Historique'));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('expense_item_e1')));
    await tester.pumpAndSettle();

    expect(find.text('Modifier la dépense'), findsOneWidget);
    expect(find.text('5000'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const Key('expense_note_field')),
        matching: find.text('Déjeuner'),
      ),
      findsOneWidget,
    );

    await tester.enterText(find.byKey(const Key('expense_amount_field')), '8000');
    await tester.tap(
      find.byKey(const Key('category_chip_00000000-0000-0000-0000-000000000002')),
    );
    await tester.enterText(find.byKey(const Key('expense_note_field')), 'Taxi');
    await tester.tap(find.byKey(const Key('expense_date_button')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('9'));
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('expense_save_button')));
    await tester.pumpAndSettle();

    expect(find.text('Modifier la dépense'), findsNothing);
    expect(find.text('8 000 Ar'), findsOneWidget);
    expect(find.text('Transport'), findsWidgets);
    expect(find.text('Taxi'), findsOneWidget);
    expect(find.text('Hier'), findsOneWidget);

    expect(expenseRepo.allExpenses.single.amountMga, 8000);
    expect(expenseRepo.allExpenses.single.categoryName, 'Transport');
    expect(expenseRepo.allExpenses.single.date, DateTime(2026, 6, 9));
    expect(expenseRepo.allExpenses.single.note, 'Taxi');

    await tester.tap(find.text('Accueil'));
    await tester.pumpAndSettle();

    expect(
      tester.widget<Text>(find.byKey(const Key('monthly_remaining_amount'))).data,
      '292 000 Ar',
    );
  });

  testWidgets('student can delete an expense from Historique and Reste à vivre updates', (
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
    final clock = FakeClock(DateTime(2026, 6, 10, 14, 0));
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
      tester.widget<Text>(find.byKey(const Key('monthly_remaining_amount'))).data,
      '295 000 Ar',
    );

    await tester.tap(find.text('Historique'));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('expense_delete_e1')));
    await tester.pumpAndSettle();

    expect(find.text('Supprimer cette dépense ?'), findsOneWidget);
    await tester.tap(find.byKey(const Key('confirm_delete_expense_button')));
    await tester.pumpAndSettle();

    expect(expenseRepo.allExpenses, isEmpty);
    expect(find.text('Déjeuner'), findsNothing);
    expect(find.text('Aucune dépense enregistrée pour ce cycle.'), findsOneWidget);

    await tester.tap(find.text('Accueil'));
    await tester.pumpAndSettle();

    expect(
      tester.widget<Text>(find.byKey(const Key('monthly_remaining_amount'))).data,
      '300 000 Ar',
    );
  });
}
