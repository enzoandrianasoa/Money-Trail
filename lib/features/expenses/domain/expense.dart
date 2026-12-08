/// A single recorded expense ("Dépense") in integer MGA.
class Expense {
  const Expense({
    required this.id,
    required this.userId,
    required this.categoryId,
    required this.categoryName,
    required this.amountMga,
    required this.date,
    this.note,
  });

  final String id;
  final String userId;
  final String? categoryId;
  final String categoryName;
  final int amountMga;
  final DateTime date;
  final String? note;
}

/// Domain failure thrown by expense or category persistence operations.
class ExpenseFailure implements Exception {
  const ExpenseFailure(this.message);

  final String message;

  @override
  String toString() => message;
}
