// The dropdown in the form.
enum TripStatus {
  planned('Planned'),
  booked('Booked'),
  done('Done');

  const TripStatus(this.label);
  final String label;

  /// Unknown text from the server -> planned (a safe default).
  static TripStatus fromName(String? name) => TripStatus.values.firstWhere(
    (s) => s.name == name,
    orElse: () => TripStatus.planned,
  );
}
