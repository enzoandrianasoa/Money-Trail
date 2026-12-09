import 'package:gestiondepense/features/expenses/domain/expense.dart';

/// Persistence boundary for daily student expenses ("Dépenses").
abstract class ExpenseRepository {
  /// Returns all expenses for [userId] within the calendar month containing [cycleDate].
  Future<List<Expense>> getExpensesForCycle({
    required String userId,
    required DateTime cycleDate,
  });

  /// Records a new expense in integer MGA.
  Future<Expense> addExpense({
    required String userId,
    required String categoryId,
    required String categoryName,
    required int amountMga,
    required DateTime date,
    String? note,
  });

  /// Updates an existing expense's category, amount, date, or note.
  Future<Expense> updateExpense({
    required String id,
    required String categoryId,
    required String categoryName,
    required int amountMga,
    required DateTime date,
    String? note,
  });

  /// Permanently deletes an expense by [id].
  Future<void> deleteExpense({required String id});
}
