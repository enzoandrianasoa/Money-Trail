import 'package:gestiondepense/features/fixed_charges/domain/fixed_charge.dart';

/// Persistence boundary for monthly student fixed charges ("Charges fixes").
abstract class FixedChargeRepository {
  /// Returns all fixed charges belonging to [userId].
  Future<List<FixedCharge>> getFixedCharges({required String userId});

  /// Creates a new active fixed charge in integer MGA.
  Future<FixedCharge> addFixedCharge({
    required String userId,
    required String label,
    required int amountMga,
  });

  /// Updates the label, amount, or active status of an existing fixed charge.
  Future<FixedCharge> updateFixedCharge({
    required String id,
    required String label,
    required int amountMga,
    required bool isActive,
  });

  /// Permanently deletes a fixed charge by [id].
  Future<void> deleteFixedCharge({required String id});
}
