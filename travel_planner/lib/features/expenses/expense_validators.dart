// The expense form's rules as plain functions: a unit test needs no widget.
abstract final class ExpenseValidators {
  static String? title(String? value) {
    final v = (value ?? '').trim();
    if (v.isEmpty) return 'Enter a title';
    if (v.length > 40) return 'At most 40 characters';
    return null;
  }

  static String? amount(String? value) {
    final v = double.tryParse((value ?? '').trim().replaceAll(',', '.'));
    if (v == null) return 'Enter a number';
    if (v <= 0) return 'Amount must be more than 0';
    return null;
  }

  /// The date must fall inside the trip (both ends included).
  static String? date(DateTime? value, DateTime tripStart, DateTime tripEnd) {
    if (value == null) return 'Pick a date';
    final d = DateTime(value.year, value.month, value.day);
    if (d.isBefore(tripStart) || d.isAfter(tripEnd)) {
      return 'The date must be inside the trip';
    }
    return null;
  }
}
