import 'package:gestiondepense/features/expenses/domain/expense.dart';
import 'package:gestiondepense/features/expenses/domain/expense_repository.dart';

/// In-memory [ExpenseRepository] fake for end-to-end widget tests.
class InMemoryExpenseRepository implements ExpenseRepository {
  InMemoryExpenseRepository({List<Expense> initialExpenses = const []})
      : _expenses = List.of(initialExpenses);

  final List<Expense> _expenses;
  int _nextId = 1;
  ExpenseFailure? nextError;
  ExpenseFailure? nextReadError;

  List<Expense> get allExpenses => List.unmodifiable(_expenses);

  @override
  Future<List<Expense>> getExpensesForCycle({
    required String userId,
    required DateTime cycleDate,
  }) async {
    final error = nextReadError;
    if (error != null) {
      nextReadError = null;
      throw error;
    }

    return _expenses
        .where(
          (e) =>
              e.userId == userId &&
              e.date.year == cycleDate.year &&
              e.date.month == cycleDate.month,
        )
        .toList()
      ..sort((a, b) => b.date.compareTo(a.date));
  }

  @override
  Future<Expense> addExpense({
    required String userId,
    required String categoryId,
    required String categoryName,
    required int amountMga,
    required DateTime date,
    String? note,
  }) async {
    final error = nextError;
    if (error != null) {
      nextError = null;
      throw error;
    }

    final trimmedNote = note?.trim();
    final saved = Expense(
      id: 'expense-${_nextId++}',
      userId: userId,
      categoryId: categoryId,
      categoryName: categoryName,
      amountMga: amountMga,
      date: DateTime(date.year, date.month, date.day),
      note: (trimmedNote == null || trimmedNote.isEmpty) ? null : trimmedNote,
    );
    _expenses.add(saved);
    return saved;
  }

  @override
  Future<Expense> updateExpense({
    required String id,
    required String categoryId,
    required String categoryName,
    required int amountMga,
    required DateTime date,
    String? note,
  }) async {
    final error = nextError;
    if (error != null) {
      nextError = null;
      throw error;
    }

    final index = _expenses.indexWhere((e) => e.id == id);
    if (index == -1) {
      throw const ExpenseFailure('Dépense introuvable.');
    }

    final existing = _expenses[index];
    final trimmedNote = note?.trim();
    final updated = Expense(
      id: existing.id,
      userId: existing.userId,
      categoryId: categoryId,
      categoryName: categoryName,
      amountMga: amountMga,
      date: DateTime(date.year, date.month, date.day),
      note: (trimmedNote == null || trimmedNote.isEmpty) ? null : trimmedNote,
    );
    _expenses[index] = updated;
    return updated;
  }

  @override
  Future<void> deleteExpense({required String id}) async {
    final error = nextError;
    if (error != null) {
      nextError = null;
      throw error;
    }

    _expenses.removeWhere((e) => e.id == id);
  }
}
