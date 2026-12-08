import 'package:gestiondepense/features/budget/domain/budget.dart';

/// Persistence boundary for monthly student budgets.
abstract class BudgetRepository {
  /// Returns the [Budget] for [userId] and the cycle containing [cycleDate],
  /// or `null` if none has been configured yet.
  Future<Budget?> getBudgetForCycle({
    required String userId,
    required DateTime cycleDate,
  });

  /// Creates or updates the monthly [Budget] in integer MGA for [cycleDate].
  Future<Budget> upsertBudget({
    required String userId,
    required DateTime cycleDate,
    required int amountMga,
  });
}
