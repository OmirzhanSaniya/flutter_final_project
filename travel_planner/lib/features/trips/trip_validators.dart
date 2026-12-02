// The form's rules as plain functions: a unit test needs no widget.
abstract final class TripValidators {
  static String? budget(String? value) {
    final v = double.tryParse((value ?? '').trim().replaceAll(',', '.'));
    if (v == null) return 'Enter a number';
    if (v <= 0) return 'Budget must be more than 0';
    return null;
  }

  static String? notes(String? value) =>
      (value ?? '').length > 200 ? 'At most 200 characters' : null;
}
