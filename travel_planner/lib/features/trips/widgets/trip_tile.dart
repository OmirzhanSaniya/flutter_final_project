import 'package:flutter/material.dart';

import '../trip.dart';
import '../trip_timing.dart';

class TripTile extends StatelessWidget {
  const TripTile(this.trip, {super.key, required this.onTap});

  final Trip trip;
  final VoidCallback onTap;

  static String _d(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}.${d.month.toString().padLeft(2, '0')}.${d.year}';

  @override
  Widget build(BuildContext context) {
    // The derived value comes from the model (R16), build only shows it.
    final when = switch (trip.timingAt(DateTime.now())) {
      Upcoming(:final daysLeft) => 'in $daysLeft days',
      Ongoing() => 'now',
      Past() => 'past',
    };
    return ListTile(
      title: Text(trip.countryName),
      subtitle: Text(
        '${_d(trip.startDate)} – ${_d(trip.endDate)} · ${trip.nights} nights · $when',
      ),
      trailing: Text(
        '${trip.status.label}\n${'★' * trip.rating}',
        textAlign: TextAlign.end,
      ),
      isThreeLine: false,
      onTap: onTap,
    );
  }
}
