import 'package:gestiondepense/features/fixed_charges/domain/fixed_charge.dart';
import 'package:gestiondepense/features/fixed_charges/domain/fixed_charge_repository.dart';

/// In-memory [FixedChargeRepository] fake for end-to-end widget tests.
class InMemoryFixedChargeRepository implements FixedChargeRepository {
  InMemoryFixedChargeRepository({List<FixedCharge> initialCharges = const []})
      : _charges = List.of(initialCharges);

  final List<FixedCharge> _charges;
  int _nextId = 1;
  FixedChargeFailure? nextError;

  List<FixedCharge> get allCharges => List.unmodifiable(_charges);

  void _throwIfError() {
    final error = nextError;
    if (error != null) {
      nextError = null;
      throw error;
    }
  }

  @override
  Future<List<FixedCharge>> getFixedCharges({required String userId}) async {
    _throwIfError();
    return _charges.where((c) => c.userId == userId).toList();
  }

  @override
  Future<FixedCharge> addFixedCharge({
    required String userId,
    required String label,
    required int amountMga,
  }) async {
    _throwIfError();
    final created = FixedCharge(
      id: 'fc-${_nextId++}',
      userId: userId,
      label: label.trim(),
      amountMga: amountMga,
      isActive: true,
    );
    _charges.add(created);
    return created;
  }

  @override
  Future<FixedCharge> updateFixedCharge({
    required String id,
    required String label,
    required int amountMga,
    required bool isActive,
  }) async {
    _throwIfError();
    final index = _charges.indexWhere((c) => c.id == id);
    if (index == -1) {
      throw const FixedChargeFailure('Charge fixe introuvable');
    }
    final existing = _charges[index];
    final updated = FixedCharge(
      id: existing.id,
      userId: existing.userId,
      label: label.trim(),
      amountMga: amountMga,
      isActive: isActive,
    );
    _charges[index] = updated;
    return updated;
  }

  @override
  Future<void> deleteFixedCharge({required String id}) async {
    _throwIfError();
    _charges.removeWhere((c) => c.id == id);
  }
}
