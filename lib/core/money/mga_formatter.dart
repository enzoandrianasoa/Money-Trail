/// Formats integer Malagasy Ariary (MGA) amounts without decimals (e.g. `150 000 Ar`).
String formatMga(int amountMga) {
  final isNegative = amountMga < 0;
  final digits = amountMga.abs().toString();
  final buffer = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) {
      buffer.write(' ');
    }
    buffer.write(digits[i]);
  }
  return '${isNegative ? '-' : ''}$buffer Ar';
}

/// Formats a calendar month key (`YYYY-MM`) for a [DateTime] cycle.
String formatCycleMonth(DateTime date) {
  final month = date.month.toString().padLeft(2, '0');
  return '${date.year}-$month';
}

/// Validates that a form input represents a strictly positive integer MGA amount.
String? validatePositiveMga(String? value) {
  final parsed = int.tryParse((value ?? '').trim());
  if (parsed == null || parsed <= 0) {
    return 'Entre un montant entier supérieur à 0';
  }
  return null;
}
