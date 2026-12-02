import 'package:flutter/material.dart';

// R24: a readOnly field that opens showDatePicker. Shared by the trip
// form and the expense form, so it lives in core/widgets.
class DateField extends StatelessWidget {
  const DateField({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.validator,
    this.firstDate,
    this.lastDate,
  });

  final String label;
  final DateTime? value;
  final ValueChanged<DateTime> onChanged;

  /// Extra rule; by default the field only has to be filled.
  final String? Function(DateTime?)? validator;
  final DateTime? firstDate; // default: five years back
  final DateTime? lastDate; // default: five years ahead

  static String format(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}.${d.month.toString().padLeft(2, '0')}.${d.year}';

  Future<void> _pick(BuildContext context) async {
    final now = DateTime.now();
    final first = firstDate ?? DateTime(now.year - 5);
    final last = lastDate ?? DateTime(now.year + 5);
    final initial =
        value ?? (now.isBefore(first) || now.isAfter(last) ? first : now);
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: first,
      lastDate: last,
    );
    if (picked == null) return; // Cancel
    onChanged(picked);
  }

  @override
  Widget build(BuildContext context) {
    final v = value;
    final rule = validator;
    return TextFormField(
      // the key makes the field show a new value after a pick
      key: ValueKey(v),
      initialValue: v == null ? '' : format(v),
      readOnly: true,
      decoration: InputDecoration(
        labelText: label,
        suffixIcon: const Icon(Icons.calendar_today),
      ),
      validator: (_) =>
          rule != null ? rule(v) : (v == null ? 'Pick a date' : null),
      onTap: () => _pick(context),
    );
  }
}
