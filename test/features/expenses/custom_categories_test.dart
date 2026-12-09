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
import 'package:gestiondepense/features/expenses/domain/expense_category.dart';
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
        reminderPreferencesRepositoryProvider.overrideWithValue(
          InMemoryReminderPreferencesRepository(),
        ),
        reminderSchedulerProvider.overrideWithValue(FakeReminderScheduler()),
        clockProvider.overrideWithValue(clock),
      ],
      child: const MoneyTrailApp(),
    );
  }

  testWidgets('student can create a custom category in Budget & Réglages', (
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

    await tester.tap(find.text('Budget & Réglages'));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.byKey(const Key('add_category_button')),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();

    expect(find.text('Catégories de dépenses'), findsOneWidget);

    await tester.tap(find.byKey(const Key('add_category_button')));
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('category_name_field')), 'Loisirs');
    await tester.tap(find.byKey(const Key('category_save_button')));
    await tester.pumpAndSettle();

    expect(find.text('Loisirs'), findsOneWidget);
    final categories = await categoryRepo.getCategories(userId: 'u1');
    expect(categories.any((c) => c.name == 'Loisirs' && !c.isPredefined), isTrue);
  });

  testWidgets(
      'student can rename and delete custom categories without breaking existing expenses', (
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
    final categoryRepo = InMemoryCategoryRepository(
      initialCategories: [
        ...ExpenseCategory.predefined,
        const ExpenseCategory(
          id: 'cat-1',
          userId: 'u1',
          name: 'Loisirs',
          isPredefined: false,
        ),
      ],
    );
    final expenseRepo = InMemoryExpenseRepository(
      initialExpenses: [
        Expense(
          id: 'e1',
          userId: 'u1',
          categoryId: 'cat-1',
          categoryName: 'Loisirs',
          amountMga: 4000,
          date: DateTime(2026, 6, 10),
          note: 'Cinéma',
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

    await tester.tap(find.text('Budget & Réglages'));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.byKey(const Key('edit_category_cat-1')),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();

    // Predefined categories cannot be edited or deleted.
    expect(
      find.byKey(const Key('edit_category_00000000-0000-0000-0000-000000000001')),
      findsNothing,
    );
    expect(
      find.byKey(const Key('delete_category_00000000-0000-0000-0000-000000000001')),
      findsNothing,
    );

    // Rename Loisirs -> Sport
    await tester.tap(find.byKey(const Key('edit_category_cat-1')));
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('category_name_field')), 'Sport');
    await tester.tap(find.byKey(const Key('category_save_button')));
    await tester.pumpAndSettle();

    expect(find.text('Sport'), findsOneWidget);
    expect(find.text('Loisirs'), findsNothing);

    // Delete Sport
    await tester.tap(find.byKey(const Key('delete_category_cat-1')));
    await tester.pumpAndSettle();

    expect(find.text('Supprimer cette catégorie ?'), findsOneWidget);
    await tester.tap(find.byKey(const Key('confirm_delete_category_button')));
    await tester.pumpAndSettle();

    expect(find.text('Sport'), findsNothing);

    // Existing expense still renders cleanly in Historique.
    await tester.tap(find.text('Historique'));
    await tester.pumpAndSettle();

    expect(find.text('Loisirs'), findsOneWidget);
    expect(find.text('Cinéma'), findsOneWidget);
    expect(find.text('4 000 Ar'), findsOneWidget);
  });

  testWidgets(
      'newly created custom category is immediately available in quick entry and history filter', (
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
          id: 'e-other',
          userId: 'u1',
          categoryId: '00000000-0000-0000-0000-000000000001',
          categoryName: 'Alimentation',
          amountMga: 2000,
          date: DateTime(2026, 6, 10),
          note: 'Goûter',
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

    // Create custom category in Budget & Réglages.
    await tester.tap(find.text('Budget & Réglages'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.byKey(const Key('add_category_button')),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('add_category_button')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('category_name_field')), 'Loisirs');
    await tester.tap(find.byKey(const Key('category_save_button')));
    await tester.pumpAndSettle();

    // Use it immediately in QuickExpenseSheet on Accueil.
    await tester.tap(find.text('Accueil'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('add_expense_fab')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('category_chip_cat-custom-1')), findsOneWidget);
    await tester.enterText(find.byKey(const Key('expense_amount_field')), '7500');
    await tester.tap(find.byKey(const Key('category_chip_cat-custom-1')));
    await tester.tap(find.byKey(const Key('expense_save_button')));
    await tester.pumpAndSettle();

    // Filter by the new custom category in Historique.
    await tester.tap(find.text('Historique'));
    await tester.pumpAndSettle();

    expect(find.text('Goûter'), findsOneWidget);
    expect(find.text('7 500 Ar'), findsOneWidget);

    final filterChip = find.byKey(const Key('history_filter_category_cat-custom-1'));
    await tester.scrollUntilVisible(
      filterChip,
      100,
      scrollable: find.byType(Scrollable).at(1),
    );
    await tester.tap(filterChip);
    await tester.pumpAndSettle();

    expect(find.text('7 500 Ar'), findsOneWidget);
    expect(find.text('Goûter'), findsNothing);
  });
}
