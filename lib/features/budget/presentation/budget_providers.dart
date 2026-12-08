import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart' as sb;

import 'package:gestiondepense/core/clock/app_clock.dart';
import 'package:gestiondepense/core/supabase/supabase_config.dart';
import 'package:gestiondepense/features/auth/presentation/auth_providers.dart';
import 'package:gestiondepense/features/budget/data/supabase_budget_repository.dart';
import 'package:gestiondepense/features/budget/domain/budget.dart';
import 'package:gestiondepense/features/budget/domain/budget_repository.dart';
import 'package:gestiondepense/features/budget/domain/remaining_budget_calculator.dart';
import 'package:gestiondepense/features/expenses/presentation/expense_providers.dart';
import 'package:gestiondepense/features/fixed_charges/presentation/fixed_charge_providers.dart';

/// Provides the active [BudgetRepository] (overridden in tests with an in-memory fake).
final budgetRepositoryProvider = Provider<BudgetRepository>((ref) {
  if (!SupabaseConfig.isConfigured) {
    throw StateError(
      'Supabase non configuré. Lance avec --dart-define=SUPABASE_URL=... '
      'et --dart-define=SUPABASE_ANON_KEY=...',
    );
  }
  return SupabaseBudgetRepository(sb.Supabase.instance.client);
});

/// Incremented when the app resumes on a new day or when budget inputs change.
class CycleRefreshNotifier extends Notifier<int> {
  @override
  int build() => 0;

  void refresh() => state++;
}

final cycleRefreshProvider = NotifierProvider<CycleRefreshNotifier, int>(
  CycleRefreshNotifier.new,
);

/// Loads the [Budget] for the authenticated user and current calendar cycle.
final currentCycleBudgetProvider = FutureProvider<Budget?>(
  (ref) async {
    ref.watch(cycleRefreshProvider);
    final user = ref.watch(authStateProvider).value;
    if (user == null) return null;

    final clock = ref.watch(clockProvider);
    final repo = ref.watch(budgetRepositoryProvider);
    return repo.getBudgetForCycle(
      userId: user.id,
      cycleDate: clock.now(),
    );
  },
  retry: (retryCount, error) => null,
);

/// Sum of active fixed charges for the current user.
final activeFixedChargesTotalProvider = Provider<int>((ref) {
  final charges = ref.watch(fixedChargesProvider).value ?? const [];
  return charges
      .where((c) => c.isActive)
      .fold<int>(0, (sum, c) => sum + c.amountMga);
});

/// Expenses for the current cycle mapped to [CycleExpense] for budget calculation.
final currentCycleExpensesProvider = Provider<List<CycleExpense>>((ref) {
  final expenses = ref.watch(currentCycleExpensesAsyncProvider).value ?? const [];
  return expenses
      .map((e) => CycleExpense(date: e.date, amountMga: e.amountMga))
      .toList();
});

const _calculator = RemainingBudgetCalculator();

/// Computes the Approach B "Reste à vivre" summary when a [Budget] exists.
final remainingBudgetSummaryProvider = Provider<RemainingBudgetSummary?>((ref) {
  final budget = ref.watch(currentCycleBudgetProvider).value;
  if (budget == null) return null;

  final clock = ref.watch(clockProvider);
  final activeFixedChargesMga = ref.watch(activeFixedChargesTotalProvider);
  final expenses = ref.watch(currentCycleExpensesProvider);

  return _calculator.calculate(
    today: clock.now(),
    budgetMga: budget.amountMga,
    activeFixedChargesMga: activeFixedChargesMga,
    expenses: expenses,
  );
});
