import '../countries/country.dart';
import 'trip.dart';

/// What the form needs: an existing trip to edit, or a country to plan.
class TripFormArgs {
  const TripFormArgs.edit(Trip this.trip) : country = null;
  const TripFormArgs.create(Country this.country) : trip = null;

  final Trip? trip;
  final Country? country;
}
