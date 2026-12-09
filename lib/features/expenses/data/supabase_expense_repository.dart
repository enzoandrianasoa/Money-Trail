import 'package:supabase_flutter/supabase_flutter.dart' as sb;

import 'package:gestiondepense/features/expenses/domain/expense.dart';
import 'package:gestiondepense/features/expenses/domain/expense_repository.dart';

/// Supabase-backed [ExpenseRepository] relying on PostgreSQL RLS (`user_id = auth.uid()`).
class SupabaseExpenseRepository implements ExpenseRepository {
  SupabaseExpenseRepository(this._client);

  final sb.SupabaseClient _client;

  String _formatDate(DateTime date) {
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '${date.year}-$month-$day';
  }

  @override
  Future<List<Expense>> getExpensesForCycle({
    required String userId,
    required DateTime cycleDate,
  }) async {
    final start = DateTime(cycleDate.year, cycleDate.month, 1);
    final end = DateTime(cycleDate.year, cycleDate.month + 1, 0);

    try {
      final rows = await _client
          .from('expenses')
          .select('id, user_id, category_id, category_name, amount_mga, expense_date, note')
          .eq('user_id', userId)
          .gte('expense_date', _formatDate(start))
          .lte('expense_date', _formatDate(end))
          .order('expense_date', ascending: false)
          .order('created_at', ascending: false);

      return rows.map(_fromRow).toList();
    } on sb.PostgrestException catch (e) {
      throw ExpenseFailure('Impossible de charger les dépenses (${e.message}).');
    } catch (_) {
      throw const ExpenseFailure(
        'Impossible de charger les dépenses. Vérifie ta connexion.',
      );
    }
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
    final trimmedNote = note?.trim();
    try {
      final row = await _client
          .from('expenses')
          .insert({
            'user_id': userId,
            'category_id': categoryId,
            'category_name': categoryName,
            'amount_mga': amountMga,
            'expense_date': _formatDate(date),
            'note': (trimmedNote == null || trimmedNote.isEmpty) ? null : trimmedNote,
          })
          .select('id, user_id, category_id, category_name, amount_mga, expense_date, note')
          .single();

      return _fromRow(row);
    } on sb.PostgrestException catch (e) {
      throw ExpenseFailure('Impossible d\'enregistrer la dépense (${e.message}).');
    } catch (_) {
      throw const ExpenseFailure(
        'Impossible d\'enregistrer la dépense. Vérifie ta connexion.',
      );
    }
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
    final trimmedNote = note?.trim();
    try {
      final row = await _client
          .from('expenses')
          .update({
            'category_id': categoryId,
            'category_name': categoryName,
            'amount_mga': amountMga,
            'expense_date': _formatDate(date),
            'note': (trimmedNote == null || trimmedNote.isEmpty) ? null : trimmedNote,
          })
          .eq('id', id)
          .select('id, user_id, category_id, category_name, amount_mga, expense_date, note')
          .single();

      return _fromRow(row);
    } on sb.PostgrestException catch (e) {
      throw ExpenseFailure('Impossible de modifier la dépense (${e.message}).');
    } catch (_) {
      throw const ExpenseFailure(
        'Impossible de modifier la dépense. Vérifie ta connexion.',
      );
    }
  }

  @override
  Future<void> deleteExpense({required String id}) async {
    try {
      await _client.from('expenses').delete().eq('id', id);
    } on sb.PostgrestException catch (e) {
      throw ExpenseFailure('Impossible de supprimer la dépense (${e.message}).');
    } catch (_) {
      throw const ExpenseFailure(
        'Impossible de supprimer la dépense. Vérifie ta connexion.',
      );
    }
  }

  Expense _fromRow(Map<String, dynamic> row) {
    return Expense(
      id: row['id'] as String,
      userId: row['user_id'] as String,
      categoryId: row['category_id'] as String?,
      categoryName: row['category_name'] as String,
      amountMga: (row['amount_mga'] as num).toInt(),
      date: DateTime.parse(row['expense_date'] as String),
      note: row['note'] as String?,
    );
  }
}
