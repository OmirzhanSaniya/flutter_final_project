import 'package:flutter_test/flutter_test.dart';
import 'package:travel_planner/features/trips/trip_validators.dart';

void main() {
  test('budget must be a positive number', () {
    expect(TripValidators.budget(''), 'Enter a number');
    expect(TripValidators.budget('abc'), 'Enter a number');
    expect(TripValidators.budget('0'), 'Budget must be more than 0');
    expect(TripValidators.budget('12,5'), isNull); // a comma is fine
  });

  test('notes are at most 200 characters', () {
    expect(TripValidators.notes('a' * 201), isNotNull);
    expect(TripValidators.notes(null), isNull);
  });
}
