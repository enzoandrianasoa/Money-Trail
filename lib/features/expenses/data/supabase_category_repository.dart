import 'package:supabase_flutter/supabase_flutter.dart' as sb;

import 'package:gestiondepense/features/expenses/domain/category_repository.dart';
import 'package:gestiondepense/features/expenses/domain/expense.dart';
import 'package:gestiondepense/features/expenses/domain/expense_category.dart';

/// Supabase-backed [CategoryRepository] relying on PostgreSQL RLS.
class SupabaseCategoryRepository implements CategoryRepository {
  SupabaseCategoryRepository(this._client);

  final sb.SupabaseClient _client;

  @override
  Future<List<ExpenseCategory>> getCategories({required String userId}) async {
    try {
      final rows = await _client
          .from('categories')
          .select('id, user_id, name, is_predefined, sort_order')
          .or('user_id.is.null,user_id.eq.$userId')
          .order('sort_order', ascending: true)
          .order('name', ascending: true);

      return rows
          .map(
            (row) => ExpenseCategory(
              id: row['id'] as String,
              userId: row['user_id'] as String?,
              name: row['name'] as String,
              isPredefined: row['is_predefined'] as bool,
              sortOrder: (row['sort_order'] as num).toInt(),
            ),
          )
          .toList();
    } on sb.PostgrestException catch (e) {
      throw ExpenseFailure('Impossible de charger les catégories (${e.message}).');
    } catch (_) {
      throw const ExpenseFailure(
        'Impossible de charger les catégories. Vérifie ta connexion.',
      );
    }
  }
}
