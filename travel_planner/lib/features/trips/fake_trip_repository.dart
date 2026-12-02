import '../../core/api/api_exception.dart';
import 'trip.dart';
import 'trip_repository.dart';
import 'trip_status.dart';

// R7 / R19: an in-memory server. Deterministic ids, fails on demand.
class FakeTripRepository implements TripRepository {
  FakeTripRepository({
    this.fail = false,
    this.delay = Duration.zero,
    List<Trip>? seed,
  }) : _trips = [...(seed ?? _defaultSeed)];

  bool fail; // true -> NoConnectionException
  final Duration delay;
  final List<Trip> _trips;
  int _nextId = 100;

  static final _defaultSeed = [
    Trip(
      id: '1',
      countryCode: 'JPN',
      countryName: 'Japan',
      startDate: DateTime(2027, 4, 1),
      endDate: DateTime(2027, 4, 10),
      budget: 2500,
      rating: 5,
      status: TripStatus.booked,
      notes: 'Cherry blossoms',
    ),
    Trip(
      id: '2',
      countryCode: 'ITA',
      countryName: 'Italy',
      startDate: DateTime(2026, 7, 5),
      endDate: DateTime(2026, 7, 15),
      budget: 1800,
      rating: 4,
      status: TripStatus.done,
    ),
  ];

  Future<void> _wait() async {
    await Future<void>.delayed(delay);
    if (fail) throw const NoConnectionException();
  }

  int _indexOf(String id) {
    final i = _trips.indexWhere((t) => t.id == id);
    if (i < 0) throw const NotFoundException();
    return i;
  }

  @override
  Future<List<Trip>> getAll() async {
    await _wait();
    return List.unmodifiable(_trips);
  }

  @override
  Future<Trip> getById(String id) async {
    await _wait();
    return _trips[_indexOf(id)];
  }

  @override
  Future<Trip> create(Trip draft) async {
    await _wait();
    final saved = draft.copyWith(id: '${_nextId++}');
    _trips.add(saved);
    return saved;
  }

  @override
  Future<Trip> update(Trip trip) async {
    await _wait();
    _trips[_indexOf(trip.id)] = trip;
    return trip;
  }

  @override
  Future<void> delete(String id) async {
    await _wait();
    _trips.removeAt(_indexOf(id));
  }
}
