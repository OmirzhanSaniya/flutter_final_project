import 'package:flutter/material.dart';

import '../../../core/widgets/date_field.dart';

// Start and end, one under the other.
class TripDatesFields extends StatelessWidget {
  const TripDatesFields({
    super.key,
    required this.start,
    required this.end,
    required this.onStart,
    required this.onEnd,
  });

  final DateTime? start;
  final DateTime? end;
  final ValueChanged<DateTime> onStart;
  final ValueChanged<DateTime> onEnd;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        DateField(label: 'Start date', value: start, onChanged: onStart),
        const SizedBox(height: 12),
        // Pool task 6 adds a second validator here: end after start.
        DateField(label: 'End date', value: end, onChanged: onEnd),
      ],
    );
  }
}
