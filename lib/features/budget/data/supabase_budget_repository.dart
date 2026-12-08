import 'package:supabase_flutter/supabase_flutter.dart' as sb;

import 'package:gestiondepense/core/money/mga_formatter.dart';
import 'package:gestiondepense/features/budget/domain/budget.dart';
import 'package:gestiondepense/features/budget/domain/budget_repository.dart';

/// Supabase-backed [BudgetRepository] relying on PostgreSQL RLS (`user_id = auth.uid()`).
class SupabaseBudgetRepository implements BudgetRepository {
  SupabaseBudgetRepository(this._client);

  final sb.SupabaseClient _client;

  @override
  Future<Budget?> getBudgetForCycle({
    required String userId,
    required DateTime cycleDate,
  }) async {
    final cycleMonth = formatCycleMonth(cycleDate);
    try {
      final row = await _client
          .from('budgets')
          .select('id, user_id, cycle_month, amount_mga')
          .eq('user_id', userId)
          .eq('cycle_month', cycleMonth)
          .maybeSingle();
      if (row == null) return null;
      return _fromRow(row);
    } on sb.PostgrestException catch (e) {
      throw BudgetFailure('Impossible de charger le budget (${e.message}).');
    } catch (_) {
      throw const BudgetFailure('Impossible de charger le budget. Vérifie ta connexion.');
    }
  }

  @override
  Future<Budget> upsertBudget({
    required String userId,
    required DateTime cycleDate,
    required int amountMga,
  }) async {
    final cycleMonth = formatCycleMonth(cycleDate);
    try {
      final row = await _client
          .from('budgets')
          .upsert(
            {
              'user_id': userId,
              'cycle_month': cycleMonth,
              'amount_mga': amountMga,
            },
            onConflict: 'user_id,cycle_month',
          )
          .select('id, user_id, cycle_month, amount_mga')
          .single();
      return _fromRow(row);
    } on sb.PostgrestException catch (e) {
      throw BudgetFailure('Impossible d\'enregistrer le budget (${e.message}).');
    } catch (_) {
      throw const BudgetFailure(
        'Impossible d\'enregistrer le budget. Vérifie ta connexion.',
      );
    }
  }

  Budget _fromRow(Map<String, dynamic> row) {
    return Budget(
      id: row['id'] as String,
      userId: row['user_id'] as String,
      cycleMonth: row['cycle_month'] as String,
      amountMga: (row['amount_mga'] as num).toInt(),
    );
  }
}
