/// Monthly spending ceiling ("Budget") defined by the student in integer MGA.
class Budget {
  const Budget({
    required this.id,
    required this.userId,
    required this.cycleMonth,
    required this.amountMga,
  });

  final String id;
  final String userId;

  /// Calendar month formatted as `YYYY-MM`.
  final String cycleMonth;

  /// Monthly budget ceiling in integer Ariary (MGA).
  final int amountMga;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Budget &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          userId == other.userId &&
          cycleMonth == other.cycleMonth &&
          amountMga == other.amountMga;

  @override
  int get hashCode => Object.hash(id, userId, cycleMonth, amountMga);
}

/// Domain exception for budget persistence failures.
class BudgetFailure implements Exception {
  const BudgetFailure(this.message);

  final String message;

  @override
  String toString() => message;
}
