import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:travel_planner/features/trips/trip.dart';
import 'package:travel_planner/features/trips/trip_status.dart';
import 'package:travel_planner/features/trips/trip_timing.dart';

import '../../helpers/fixtures.dart';

void main() {
  Map<String, dynamic> json() => jsonDecode(tripJson) as Map<String, dynamic>;

  test('fromJson reads a trip', () {
    final t = Trip.fromJson(json());
    expect(t.id, '7');
    expect(t.budget, 900.0); // an int in JSON, a double in Dart
    expect(t.status, TripStatus.booked);
    expect(t.startDate, DateTime(2027, 6, 1));
    expect(t.nights, 7);
  });

  test('toJson round-trips', () {
    final t = Trip.fromJson(json());
    final again = Trip.fromJson(t.toJson());
    expect(again, t);
    expect(again.endDate, t.endDate);
    expect(again.notes, t.notes);
  });

  test('id as a number throws at the cast', () {
    final bad = json()..['id'] = 7;
    expect(() => Trip.fromJson(bad), throwsA(isA<TypeError>()));
  });

  test('a new trip is sent without an id', () {
    final draft = Trip.fromJson(json()).copyWith(id: '');
    expect(draft.toJson().containsKey('id'), isFalse);
  });

  group('timing (a rule in the model)', () {
    final t = Trip.fromJson(jsonDecode(tripJson) as Map<String, dynamic>);
    test('before the start: upcoming with days left', () {
      final timing = t.timingAt(DateTime(2027, 5, 29, 18));
      expect(timing, isA<Upcoming>().having((u) => u.daysLeft, 'days', 3));
    });
    test('during: ongoing', () {
      expect(t.timingAt(DateTime(2027, 6, 3)), isA<Ongoing>());
    });
    test('after the end: past', () {
      expect(t.timingAt(DateTime(2027, 6, 9)), isA<Past>());
    });
  });
}
