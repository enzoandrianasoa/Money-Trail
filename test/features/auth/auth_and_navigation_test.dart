import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:gestiondepense/app.dart';
import 'package:gestiondepense/core/clock/app_clock.dart';
import 'package:gestiondepense/core/money/mga_formatter.dart';
import 'package:gestiondepense/features/auth/domain/auth_user.dart';
import 'package:gestiondepense/features/auth/presentation/auth_providers.dart';
import 'package:gestiondepense/features/budget/domain/budget.dart';
import 'package:gestiondepense/features/budget/presentation/budget_providers.dart';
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
  Widget buildTestApp(
    InMemoryAuthRepository authRepo, {
    List<Budget>? initialBudgets,
  }) {
    final now = DateTime(2026, 6, 1, 9, 0);
    final cycleMonth = formatCycleMonth(now);
    final budgetRepo = InMemoryBudgetRepository(
      initialBudgets: initialBudgets ??
          [
            Budget(
              id: 'b-default',
              userId: 'u1',
              cycleMonth: cycleMonth,
              amountMga: 300000,
            ),
            Budget(
              id: 'b-koto',
              userId: 'user-koto@univ.mg',
              cycleMonth: cycleMonth,
              amountMga: 300000,
            ),
          ],
    );

    return ProviderScope(
      overrides: [
        authRepositoryProvider.overrideWithValue(authRepo),
        budgetRepositoryProvider.overrideWithValue(budgetRepo),
        fixedChargeRepositoryProvider.overrideWithValue(
          InMemoryFixedChargeRepository(),
        ),
        categoryRepositoryProvider.overrideWithValue(
          InMemoryCategoryRepository(),
        ),
        expenseRepositoryProvider.overrideWithValue(
          InMemoryExpenseRepository(),
        ),
        reminderPreferencesRepositoryProvider.overrideWithValue(
          InMemoryReminderPreferencesRepository(),
        ),
        reminderSchedulerProvider.overrideWithValue(FakeReminderScheduler()),
        clockProvider.overrideWithValue(FakeClock(now)),
      ],
      child: const MoneyTrailApp(),
    );
  }

  testWidgets('unauthenticated user can sign up and access the 3-tab shell', (
    tester,
  ) async {
    final authRepo = InMemoryAuthRepository();
    addTearDown(authRepo.dispose);

    await tester.pumpWidget(buildTestApp(authRepo));
    await tester.pumpAndSettle();

    expect(find.text('Connecte-toi pour suivre ton budget'), findsOneWidget);

    await tester.tap(find.byKey(const Key('auth_toggle_mode_button')));
    await tester.pump();
    expect(find.text('Crée ton compte étudiant'), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('auth_email_field')),
      'rabe@univ.mg',
    );
    await tester.enterText(
      find.byKey(const Key('auth_password_field')),
      'secret123',
    );
    await tester.tap(find.byKey(const Key('auth_submit_button')));
    await tester.pumpAndSettle();

    expect(find.text('Accueil'), findsOneWidget);
    expect(find.text('Historique'), findsOneWidget);
    expect(find.text('Budget & Réglages'), findsOneWidget);
  });

  testWidgets('user can sign in with email/password or see auth error', (
    tester,
  ) async {
    final authRepo = InMemoryAuthRepository(
      registeredAccounts: {'koto@univ.mg': 'motdepasse'},
    );
    addTearDown(authRepo.dispose);

    await tester.pumpWidget(buildTestApp(authRepo));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('auth_email_field')),
      'koto@univ.mg',
    );
    await tester.enterText(
      find.byKey(const Key('auth_password_field')),
      'mauvais',
    );
    await tester.tap(find.byKey(const Key('auth_submit_button')));
    await tester.pumpAndSettle();

    expect(find.text('Email ou mot de passe incorrect.'), findsOneWidget);
    expect(find.text('Accueil'), findsNothing);

    await tester.enterText(
      find.byKey(const Key('auth_password_field')),
      'motdepasse',
    );
    await tester.tap(find.byKey(const Key('auth_submit_button')));
    await tester.pumpAndSettle();

    expect(find.text('Accueil — Reste à vivre'), findsOneWidget);
  });

  testWidgets('Google sign-in button is not shown on auth screen', (tester) async {
    final authRepo = InMemoryAuthRepository();
    addTearDown(authRepo.dispose);

    await tester.pumpWidget(buildTestApp(authRepo));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('auth_google_button')), findsNothing);
  });

  testWidgets('existing session is restored on startup and user can navigate and sign out', (
    tester,
  ) async {
    final authRepo = InMemoryAuthRepository(
      initialUser: const AuthUser(id: 'u1', email: 'soavina@univ.mg'),
    );
    addTearDown(authRepo.dispose);

    await tester.pumpWidget(buildTestApp(authRepo));
    await tester.pumpAndSettle();

    expect(find.text('Accueil — Reste à vivre'), findsOneWidget);

    await tester.tap(find.text('Historique'));
    await tester.pumpAndSettle();
    expect(find.text('Historique des dépenses'), findsOneWidget);

    await tester.tap(find.text('Budget & Réglages'));
    await tester.pumpAndSettle();
    expect(find.text('soavina@univ.mg'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.byKey(const Key('sign_out_button')),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('sign_out_button')));
    await tester.pumpAndSettle();

    expect(find.text('Connecte-toi pour suivre ton budget'), findsOneWidget);
  });

  testWidgets('auth stream error keeps user on AuthScreen instead of dead-end screen', (
    tester,
  ) async {
    final authRepo = InMemoryAuthRepository();
    addTearDown(authRepo.dispose);

    await tester.pumpWidget(buildTestApp(authRepo));
    await tester.pumpAndSettle();

    authRepo.emitError(
      const AuthFailure('Email link is invalid or has expired'),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('auth_submit_button')), findsOneWidget);
  });

  testWidgets('sign-up requiring email confirmation shows verification notice', (
    tester,
  ) async {
    final authRepo = InMemoryAuthRepository(requireEmailConfirmation: true);
    addTearDown(authRepo.dispose);

    await tester.pumpWidget(buildTestApp(authRepo));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('auth_toggle_mode_button')));
    await tester.pump();

    await tester.enterText(
      find.byKey(const Key('auth_email_field')),
      'rabe@univ.mg',
    );
    await tester.enterText(
      find.byKey(const Key('auth_password_field')),
      'secret123',
    );
    await tester.tap(find.byKey(const Key('auth_submit_button')));
    await tester.pumpAndSettle();

    expect(
      find.text(
        'Compte créé ! Vérifie ta boîte mail pour confirmer ton adresse avant de te connecter.',
      ),
      findsOneWidget,
    );
    expect(find.text('Se connecter'), findsOneWidget);
  });
}
