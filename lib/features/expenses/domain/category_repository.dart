import 'package:gestiondepense/features/expenses/domain/expense_category.dart';

/// Persistence boundary for predefined and user-defined expense categories.
abstract class CategoryRepository {
  /// Returns all categories visible to [userId] (predefined + user's own),
  /// ordered for quick-entry display.
  Future<List<ExpenseCategory>> getCategories({required String userId});

  /// Creates a new user-defined category.
  Future<ExpenseCategory> addCategory({
    required String userId,
    required String name,
  });

  /// Renames an existing user-defined category by [id].
  Future<ExpenseCategory> updateCategory({
    required String id,
    required String name,
  });

  /// Permanently deletes a user-defined category by [id].
  Future<void> deleteCategory({required String id});
}
