import 'package:gestiondepense/features/expenses/domain/category_repository.dart';
import 'package:gestiondepense/features/expenses/domain/expense.dart';
import 'package:gestiondepense/features/expenses/domain/expense_category.dart';

/// In-memory [CategoryRepository] fake for end-to-end widget tests.
class InMemoryCategoryRepository implements CategoryRepository {
  InMemoryCategoryRepository({List<ExpenseCategory>? initialCategories})
      : _categories = List.of(initialCategories ?? ExpenseCategory.predefined);

  final List<ExpenseCategory> _categories;
  ExpenseFailure? nextError;

  @override
  Future<List<ExpenseCategory>> getCategories({required String userId}) async {
    final error = nextError;
    if (error != null) {
      nextError = null;
      throw error;
    }
    return _categories
        .where((c) => c.userId == null || c.userId == userId)
        .toList()
      ..sort((a, b) {
        final orderCmp = a.sortOrder.compareTo(b.sortOrder);
        return orderCmp != 0 ? orderCmp : a.name.compareTo(b.name);
      });
  }
}
