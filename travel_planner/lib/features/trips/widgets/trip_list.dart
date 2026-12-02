import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/api/api_exception.dart';
import '../../../core/routes.dart';
import '../trip.dart';
import '../trips_model.dart';
import 'confirm_delete_dialog.dart';
import 'trip_tile.dart';

// Swipe to delete (asks first), tap to open the trip's budget.
class TripList extends StatelessWidget {
  const TripList(this.trips, {super.key});

  final List<Trip> trips;

  Future<bool> _delete(BuildContext context, Trip trip) async {
    if (!await confirmDelete(context, trip.countryName)) return false;
    if (!context.mounted) return false;
    try {
      await context.read<TripsModel>().delete(trip.id); // read in a callback
      return true;
    } on ApiException {
      if (!context.mounted) return false;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not delete. Try again.')),
      );
      return false; // the server said no -> the row comes back
    }
  }

  // Tap opens the trip's budget (country + expenses); editing the trip
  // itself is the pencil on that screen.
  void _open(BuildContext context, Trip trip) =>
      Navigator.of(context).pushNamed(Routes.tripBudget, arguments: trip);

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      physics: const AlwaysScrollableScrollPhysics(),
      itemCount: trips.length,
      separatorBuilder: (_, _) => const Divider(height: 1),
      itemBuilder: (context, i) {
        final trip = trips[i];
        return Dismissible(
          key: ValueKey(trip.id),
          direction: DismissDirection.endToStart,
          background: ColoredBox(
            color: Theme.of(context).colorScheme.errorContainer,
            child: const Align(
              alignment: Alignment.centerRight,
              child: Padding(
                padding: EdgeInsets.only(right: 16),
                child: Icon(Icons.delete),
              ),
            ),
          ),
          confirmDismiss: (_) => _delete(context, trip),
          child: TripTile(trip, onTap: () => _open(context, trip)),
        );
      },
    );
  }
}
