import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../trips/trips_model.dart';

// R18: select, not watch — this small widget rebuilds only when the
// COUNT changes, not when loading / error / an edited trip changes.
class TripsBadge extends StatelessWidget {
  const TripsBadge({super.key});

  @override
  Widget build(BuildContext context) {
    final count = context.select<TripsModel, int>((m) => m.count);
    debugPrint('TripsBadge build ($count)'); // proves how often it rebuilds
    return Badge(
      isLabelVisible: count > 0,
      label: Text('$count'),
      child: const Icon(Icons.luggage),
    );
  }
}
