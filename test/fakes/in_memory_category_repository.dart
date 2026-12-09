import 'package:gestiondepense/features/expenses/domain/category_repository.dart';
import 'package:gestiondepense/features/expenses/domain/expense.dart';
import 'package:gestiondepense/features/expenses/domain/expense_category.dart';

/// In-memory [CategoryRepository] fake for end-to-end widget tests.
class InMemoryCategoryRepository implements CategoryRepository {
  InMemoryCategoryRepository({List<ExpenseCategory>? initialCategories})
      : _categories = List.of(initialCategories ?? ExpenseCategory.predefined);

  final List<ExpenseCategory> _categories;
  int _nextId = 1;
  ExpenseFailure? nextError;

  void _consumeNextError() {
    final error = nextError;
    if (error != null) {
      nextError = null;
      throw error;
    }
  }

  @override
  Future<List<ExpenseCategory>> getCategories({required String userId}) async {
    _consumeNextError();
    return _categories
        .where((c) => c.userId == null || c.userId == userId)
        .toList()
      ..sort((a, b) {
        final orderCmp = a.sortOrder.compareTo(b.sortOrder);
        return orderCmp != 0 ? orderCmp : a.name.compareTo(b.name);
      });
  }

  @override
  Future<ExpenseCategory> addCategory({
    required String userId,
    required String name,
  }) async {
    _consumeNextError();
    final created = ExpenseCategory(
      id: 'cat-custom-${_nextId++}',
      userId: userId,
      name: name.trim(),
      isPredefined: false,
      sortOrder: 100,
    );
    _categories.add(created);
    return created;
  }

  @override
  Future<ExpenseCategory> updateCategory({
    required String id,
    required String name,
  }) async {
    _consumeNextError();
    final index = _categories.indexWhere((c) => c.id == id);
    if (index == -1) {
      throw const ExpenseFailure('Catégorie introuvable.');
    }
    final existing = _categories[index];
    if (existing.isPredefined) {
      throw const ExpenseFailure('Impossible de modifier une catégorie prédéfinie.');
    }
    final updated = ExpenseCategory(
      id: existing.id,
      userId: existing.userId,
      name: name.trim(),
      isPredefined: false,
      sortOrder: existing.sortOrder,
    );
    _categories[index] = updated;
    return updated;
  }

  @override
  Future<void> deleteCategory({required String id}) async {
    _consumeNextError();
    _categories.removeWhere((c) => c.id == id && !c.isPredefined);
  }
}
