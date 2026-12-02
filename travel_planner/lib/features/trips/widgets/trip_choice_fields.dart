import 'package:flutter/material.dart';

import '../trip_status.dart';

// R24: the dropdowns of the form, side by side.
class TripChoiceFields extends StatelessWidget {
  const TripChoiceFields({
    super.key,
    required this.status,
    required this.rating,
    required this.onStatus,
    required this.onRating,
  });

  final TripStatus status;
  final int rating;
  final ValueChanged<TripStatus> onStatus;
  final ValueChanged<int> onRating;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: DropdownButtonFormField<TripStatus>(
            initialValue: status,
            decoration: const InputDecoration(labelText: 'Status'),
            items: [
              for (final s in TripStatus.values)
                DropdownMenuItem(value: s, child: Text(s.label)),
            ],
            onChanged: (s) {
              if (s != null) onStatus(s);
            },
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: DropdownButtonFormField<int>(
            initialValue: rating,
            decoration: const InputDecoration(labelText: 'Rating'),
            items: [
              for (var r = 1; r <= 5; r++)
                DropdownMenuItem(value: r, child: Text('★' * r)),
            ],
            onChanged: (r) {
              if (r != null) onRating(r);
            },
          ),
        ),
      ],
    );
  }
}
