import 'package:gestiondepense/core/money/mga_formatter.dart';
import 'package:gestiondepense/features/budget/domain/budget.dart';
import 'package:gestiondepense/features/budget/domain/budget_repository.dart';

/// In-memory [BudgetRepository] fake for end-to-end widget tests.
class InMemoryBudgetRepository implements BudgetRepository {
  InMemoryBudgetRepository({List<Budget> initialBudgets = const []}) {
    for (final budget in initialBudgets) {
      _budgets[_key(budget.userId, budget.cycleMonth)] = budget;
    }
  }

  final Map<String, Budget> _budgets = {};
  int _nextId = 1;
  BudgetFailure? nextError;

  String _key(String userId, String cycleMonth) => '$userId|$cycleMonth';

  @override
  Future<Budget?> getBudgetForCycle({
    required String userId,
    required DateTime cycleDate,
  }) async {
    final error = nextError;
    if (error != null) {
      nextError = null;
      throw error;
    }
    return _budgets[_key(userId, formatCycleMonth(cycleDate))];
  }

  @override
  Future<Budget> upsertBudget({
    required String userId,
    required DateTime cycleDate,
    required int amountMga,
  }) async {
    final cycleMonth = formatCycleMonth(cycleDate);
    final key = _key(userId, cycleMonth);
    final existing = _budgets[key];
    final saved = Budget(
      id: existing?.id ?? 'budget-${_nextId++}',
      userId: userId,
      cycleMonth: cycleMonth,
      amountMga: amountMga,
    );
    _budgets[key] = saved;
    return saved;
  }
}
