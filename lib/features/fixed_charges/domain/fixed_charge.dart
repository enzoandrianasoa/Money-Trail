/// Monthly recurring fixed expense ("Charge fixe") in integer MGA.
class FixedCharge {
  const FixedCharge({
    required this.id,
    required this.userId,
    required this.label,
    required this.amountMga,
    required this.isActive,
  });

  final String id;
  final String userId;
  final String label;
  final int amountMga;
  final bool isActive;
}

/// Domain failure thrown by fixed-charge persistence operations.
class FixedChargeFailure implements Exception {
  const FixedChargeFailure(this.message);

  final String message;

  @override
  String toString() => message;
}
