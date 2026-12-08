import 'package:supabase_flutter/supabase_flutter.dart' as sb;

import 'package:gestiondepense/features/fixed_charges/domain/fixed_charge.dart';
import 'package:gestiondepense/features/fixed_charges/domain/fixed_charge_repository.dart';

/// Supabase-backed [FixedChargeRepository] relying on PostgreSQL RLS (`user_id = auth.uid()`).
class SupabaseFixedChargeRepository implements FixedChargeRepository {
  SupabaseFixedChargeRepository(this._client);

  final sb.SupabaseClient _client;

  @override
  Future<List<FixedCharge>> getFixedCharges({required String userId}) async {
    try {
      final rows = await _client
          .from('fixed_charges')
          .select('id, user_id, label, amount_mga, is_active')
          .eq('user_id', userId)
          .order('created_at', ascending: true);

      return rows.map(_fromRow).toList();
    } on sb.PostgrestException catch (e) {
      throw FixedChargeFailure(
        'Impossible de charger les charges fixes (${e.message}).',
      );
    } catch (_) {
      throw const FixedChargeFailure(
        'Impossible de charger les charges fixes. Vérifie ta connexion.',
      );
    }
  }

  @override
  Future<FixedCharge> addFixedCharge({
    required String userId,
    required String label,
    required int amountMga,
  }) async {
    try {
      final row = await _client
          .from('fixed_charges')
          .insert({
            'user_id': userId,
            'label': label.trim(),
            'amount_mga': amountMga,
            'is_active': true,
          })
          .select('id, user_id, label, amount_mga, is_active')
          .single();

      return _fromRow(row);
    } on sb.PostgrestException catch (e) {
      throw FixedChargeFailure(
        'Impossible d\'ajouter la charge fixe (${e.message}).',
      );
    } catch (_) {
      throw const FixedChargeFailure(
        'Impossible d\'ajouter la charge fixe. Vérifie ta connexion.',
      );
    }
  }

  @override
  Future<FixedCharge> updateFixedCharge({
    required String id,
    required String label,
    required int amountMga,
    required bool isActive,
  }) async {
    try {
      final row = await _client
          .from('fixed_charges')
          .update({
            'label': label.trim(),
            'amount_mga': amountMga,
            'is_active': isActive,
            'updated_at': DateTime.now().toUtc().toIso8601String(),
          })
          .eq('id', id)
          .select('id, user_id, label, amount_mga, is_active')
          .single();

      return _fromRow(row);
    } on sb.PostgrestException catch (e) {
      throw FixedChargeFailure(
        'Impossible de modifier la charge fixe (${e.message}).',
      );
    } catch (_) {
      throw const FixedChargeFailure(
        'Impossible de modifier la charge fixe. Vérifie ta connexion.',
      );
    }
  }

  @override
  Future<void> deleteFixedCharge({required String id}) async {
    try {
      await _client.from('fixed_charges').delete().eq('id', id);
    } on sb.PostgrestException catch (e) {
      throw FixedChargeFailure(
        'Impossible de supprimer la charge fixe (${e.message}).',
      );
    } catch (_) {
      throw const FixedChargeFailure(
        'Impossible de supprimer la charge fixe. Vérifie ta connexion.',
      );
    }
  }

  FixedCharge _fromRow(Map<String, dynamic> row) {
    return FixedCharge(
      id: row['id'] as String,
      userId: row['user_id'] as String,
      label: row['label'] as String,
      amountMga: (row['amount_mga'] as num).toInt(),
      isActive: row['is_active'] as bool,
    );
  }
}
