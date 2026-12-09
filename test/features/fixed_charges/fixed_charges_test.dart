import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:gestiondepense/app.dart';
import 'package:gestiondepense/core/clock/app_clock.dart';
import 'package:gestiondepense/features/auth/domain/auth_user.dart';
import 'package:gestiondepense/features/auth/presentation/auth_providers.dart';
import 'package:gestiondepense/features/budget/domain/budget.dart';
import 'package:gestiondepense/features/budget/presentation/budget_providers.dart';
import 'package:gestiondepense/features/expenses/presentation/expense_providers.dart';
import 'package:gestiondepense/features/fixed_charges/domain/fixed_charge.dart';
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
    required InMemoryFixedChargeRepository fixedChargeRepo,
    required FakeClock clock,
  }) {
    return ProviderScope(
      overrides: [
        authRepositoryProvider.overrideWithValue(authRepo),
        budgetRepositoryProvider.overrideWithValue(budgetRepo),
        categoryRepositoryProvider.overrideWithValue(InMemoryCategoryRepository()),
        expenseRepositoryProvider.overrideWithValue(InMemoryExpenseRepository()),
        fixedChargeRepositoryProvider.overrideWithValue(fixedChargeRepo),
        reminderPreferencesRepositoryProvider.overrideWithValue(
          InMemoryReminderPreferencesRepository(),
        ),
        reminderSchedulerProvider.overrideWithValue(FakeReminderScheduler()),
        clockProvider.overrideWithValue(clock),
      ],
      child: const MoneyTrailApp(),
    );
  }

  testWidgets('student can add a fixed charge and see Reste à vivre update on Accueil', (
    tester,
  ) async {
    final authRepo = InMemoryAuthRepository(
      initialUser: const AuthUser(id: 'u1', email: 'soavina@univ.mg'),
    );
    final budgetRepo = InMemoryBudgetRepository(
      initialBudgets: const [
        Budget(id: 'b1', userId: 'u1', cycleMonth: '2026-06', amountMga: 300000),
      ],
    );
    final fixedChargeRepo = InMemoryFixedChargeRepository();
    final clock = FakeClock(DateTime(2026, 6, 1, 9, 0));
    addTearDown(authRepo.dispose);

    await tester.pumpWidget(
      buildTestApp(
        authRepo: authRepo,
        budgetRepo: budgetRepo,
        fixedChargeRepo: fixedChargeRepo,
        clock: clock,
      ),
    );
    await tester.pumpAndSettle();

    expect(
      tester.widget<Text>(find.byKey(const Key('daily_remaining_amount'))).data,
      '10 000 Ar',
    );

    await tester.tap(find.text('Budget & Réglages'));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('add_fixed_charge_button')));
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('fixed_charge_label_field')), 'Loyer');
    await tester.enterText(find.byKey(const Key('fixed_charge_amount_field')), '90000');
    await tester.tap(find.byKey(const Key('fixed_charge_save_button')));
    await tester.pumpAndSettle();

    expect(find.text('Loyer'), findsOneWidget);
    expect(find.text('90 000 Ar'), findsOneWidget);
    expect(find.text('Total actif : 90 000 Ar'), findsOneWidget);

    await tester.tap(find.text('Accueil'));
    await tester.pumpAndSettle();

    // (300 000 - 90 000) / 30 = 7 000 Ar
    expect(
      tester.widget<Text>(find.byKey(const Key('daily_remaining_amount'))).data,
      '7 000 Ar',
    );
    expect(
      tester.widget<Text>(find.byKey(const Key('monthly_remaining_amount'))).data,
      '210 000 Ar',
    );
  });

  testWidgets('student can toggle, edit, and delete fixed charges', (
    tester,
  ) async {
    final authRepo = InMemoryAuthRepository(
      initialUser: const AuthUser(id: 'u1', email: 'soavina@univ.mg'),
    );
    final budgetRepo = InMemoryBudgetRepository(
      initialBudgets: const [
        Budget(id: 'b1', userId: 'u1', cycleMonth: '2026-06', amountMga: 300000),
      ],
    );
    final fixedChargeRepo = InMemoryFixedChargeRepository(
      initialCharges: const [
        FixedCharge(
          id: 'fc1',
          userId: 'u1',
          label: 'Loyer',
          amountMga: 90000,
          isActive: true,
        ),
        FixedCharge(
          id: 'fc2',
          userId: 'u1',
          label: 'Forfait',
          amountMga: 30000,
          isActive: true,
        ),
      ],
    );
    final clock = FakeClock(DateTime(2026, 6, 1, 9, 0));
    addTearDown(authRepo.dispose);

    await tester.pumpWidget(
      buildTestApp(
        authRepo: authRepo,
        budgetRepo: budgetRepo,
        fixedChargeRepo: fixedChargeRepo,
        clock: clock,
      ),
    );
    await tester.pumpAndSettle();

    // Initially: (300 000 - 120 000) / 30 = 6 000 Ar
    expect(
      tester.widget<Text>(find.byKey(const Key('daily_remaining_amount'))).data,
      '6 000 Ar',
    );

    await tester.tap(find.text('Budget & Réglages'));
    await tester.pumpAndSettle();

    // Disable Loyer (fc1) -> only Forfait (30 000 Ar) remains active
    await tester.tap(find.byKey(const Key('fixed_charge_toggle_fc1')));
    await tester.pumpAndSettle();

    expect(find.text('Total actif : 30 000 Ar'), findsOneWidget);

    await tester.tap(find.text('Accueil'));
    await tester.pumpAndSettle();
    expect(
      tester.widget<Text>(find.byKey(const Key('daily_remaining_amount'))).data,
      '9 000 Ar',
    );

    // Edit Forfait (fc2) from 30 000 to 60 000
    await tester.tap(find.text('Budget & Réglages'));
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ListView), const Offset(0, -300));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('fixed_charge_edit_fc2')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('fixed_charge_amount_field')), '60000');
    await tester.tap(find.byKey(const Key('fixed_charge_save_button')));
    await tester.pumpAndSettle();

    expect(find.text('Total actif : 60 000 Ar'), findsOneWidget);

    // Delete Forfait (fc2) -> 0 active fixed charges
    await tester.tap(find.byKey(const Key('fixed_charge_delete_fc2')));
    await tester.pumpAndSettle();
    expect(find.text('Forfait'), findsNothing);

    await tester.tap(find.text('Accueil'));
    await tester.pumpAndSettle();
    expect(
      tester.widget<Text>(find.byKey(const Key('daily_remaining_amount'))).data,
      '10 000 Ar',
    );
  });

  testWidgets('fixed charges exceeding budget produce negative Reste à vivre without blocking', (
    tester,
  ) async {
    final authRepo = InMemoryAuthRepository(
      initialUser: const AuthUser(id: 'u1', email: 'soavina@univ.mg'),
    );
    final budgetRepo = InMemoryBudgetRepository(
      initialBudgets: const [
        Budget(id: 'b1', userId: 'u1', cycleMonth: '2026-06', amountMga: 300000),
      ],
    );
    final fixedChargeRepo = InMemoryFixedChargeRepository(
      initialCharges: const [
        FixedCharge(
          id: 'fc1',
          userId: 'u1',
          label: 'Loyer',
          amountMga: 360000,
          isActive: true,
        ),
      ],
    );
    final clock = FakeClock(DateTime(2026, 6, 1, 9, 0));
    addTearDown(authRepo.dispose);

    await tester.pumpWidget(
      buildTestApp(
        authRepo: authRepo,
        budgetRepo: budgetRepo,
        fixedChargeRepo: fixedChargeRepo,
        clock: clock,
      ),
    );
    await tester.pumpAndSettle();

    expect(
      tester.widget<Text>(find.byKey(const Key('daily_remaining_amount'))).data,
      '-2 000 Ar',
    );
    expect(
      tester.widget<Text>(find.byKey(const Key('monthly_remaining_amount'))).data,
      '-60 000 Ar',
    );
    expect(find.text('Quota du jour dépassé'), findsOneWidget);
  });

  testWidgets('fixed charge dialog validates label and surfaces save errors', (
    tester,
  ) async {
    final authRepo = InMemoryAuthRepository(
      initialUser: const AuthUser(id: 'u1', email: 'soavina@univ.mg'),
    );
    final budgetRepo = InMemoryBudgetRepository(
      initialBudgets: const [
        Budget(id: 'b1', userId: 'u1', cycleMonth: '2026-06', amountMga: 300000),
      ],
    );
    final fixedChargeRepo = InMemoryFixedChargeRepository();
    final clock = FakeClock(DateTime(2026, 6, 1, 9, 0));
    addTearDown(authRepo.dispose);

    await tester.pumpWidget(
      buildTestApp(
        authRepo: authRepo,
        budgetRepo: budgetRepo,
        fixedChargeRepo: fixedChargeRepo,
        clock: clock,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Budget & Réglages'));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('add_fixed_charge_button')));
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('fixed_charge_amount_field')), '50000');
    await tester.tap(find.byKey(const Key('fixed_charge_save_button')));
    await tester.pumpAndSettle();

    expect(find.text('Entre un libellé'), findsOneWidget);

    fixedChargeRepo.nextError = const FixedChargeFailure('Erreur réseau');
    await tester.enterText(find.byKey(const Key('fixed_charge_label_field')), 'Internet');
    await tester.tap(find.byKey(const Key('fixed_charge_save_button')));
    await tester.pumpAndSettle();

    expect(find.text('Erreur réseau'), findsOneWidget);
    expect(fixedChargeRepo.allCharges, isEmpty);
  });
}
