import 'package:gestiondepense/features/expenses/domain/expense_category.dart';

/// Persistence boundary for predefined and user-defined expense categories.
abstract class CategoryRepository {
  /// Returns all categories visible to [userId] (predefined + user's own),
  /// ordered for quick-entry display.
  Future<List<ExpenseCategory>> getCategories({required String userId});
}
