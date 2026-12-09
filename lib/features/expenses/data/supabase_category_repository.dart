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

      return rows.map(_fromRow).toList();
    } on sb.PostgrestException catch (e) {
      throw ExpenseFailure('Impossible de charger les catégories (${e.message}).');
    } catch (_) {
      throw const ExpenseFailure(
        'Impossible de charger les catégories. Vérifie ta connexion.',
      );
    }
  }

  @override
  Future<ExpenseCategory> addCategory({
    required String userId,
    required String name,
  }) async {
    try {
      final row = await _client
          .from('categories')
          .insert({
            'user_id': userId,
            'name': name.trim(),
            'is_predefined': false,
          })
          .select('id, user_id, name, is_predefined, sort_order')
          .single();

      return _fromRow(row);
    } on sb.PostgrestException catch (e) {
      throw ExpenseFailure('Impossible d\'ajouter la catégorie (${e.message}).');
    } catch (_) {
      throw const ExpenseFailure(
        'Impossible d\'ajouter la catégorie. Vérifie ta connexion.',
      );
    }
  }

  @override
  Future<ExpenseCategory> updateCategory({
    required String id,
    required String name,
  }) async {
    try {
      final row = await _client
          .from('categories')
          .update({'name': name.trim()})
          .eq('id', id)
          .select('id, user_id, name, is_predefined, sort_order')
          .single();

      return _fromRow(row);
    } on sb.PostgrestException catch (e) {
      throw ExpenseFailure('Impossible de renommer la catégorie (${e.message}).');
    } catch (_) {
      throw const ExpenseFailure(
        'Impossible de renommer la catégorie. Vérifie ta connexion.',
      );
    }
  }

  @override
  Future<void> deleteCategory({required String id}) async {
    try {
      await _client.from('categories').delete().eq('id', id);
    } on sb.PostgrestException catch (e) {
      throw ExpenseFailure('Impossible de supprimer la catégorie (${e.message}).');
    } catch (_) {
      throw const ExpenseFailure(
        'Impossible de supprimer la catégorie. Vérifie ta connexion.',
      );
    }
  }

  ExpenseCategory _fromRow(Map<String, dynamic> row) {
    return ExpenseCategory(
      id: row['id'] as String,
      userId: row['user_id'] as String?,
      name: row['name'] as String,
      isPredefined: row['is_predefined'] as bool,
      sortOrder: (row['sort_order'] as num).toInt(),
    );
  }
}
