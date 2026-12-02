import 'package:flutter_test/flutter_test.dart';
import 'package:travel_planner/core/api/api_exception.dart';
import 'package:travel_planner/features/trips/fake_trip_repository.dart';
import 'package:travel_planner/features/trips/trips_model.dart';

void main() {
  test('load -> items sorted by country name', () async {
    final m = TripsModel(FakeTripRepository());
    await m.load();
    expect(m.items.map((t) => t.countryName), ['Italy', 'Japan']);
    expect(m.error, isNull);
  });

  test('load -> NoConnection sets error', () async {
    final m = TripsModel(FakeTripRepository(fail: true));
    await m.load();
    expect(m.error, isA<NoConnectionException>());
    expect(m.loading, isFalse);
  });

  test('create inserts the item the server returned (with its id)', () async {
    final m = TripsModel(FakeTripRepository());
    await m.load();
    final draft = m.items.first.copyWith(id: '');
    final saved = await m.create(draft);
    expect(saved.id, '100');
    expect(m.count, 3);
  });

  test('a failed delete keeps the item (the server said no)', () async {
    final repo = FakeTripRepository();
    final m = TripsModel(repo);
    await m.load();
    repo.fail = true;
    await expectLater(m.delete('1'), throwsA(isA<NoConnectionException>()));
    expect(m.count, 2);
  });

  test('a delete that succeeds removes the item', () async {
    final m = TripsModel(FakeTripRepository());
    await m.load();
    await m.delete('1');
    expect(m.items.map((t) => t.id), ['2']);
  });
}
