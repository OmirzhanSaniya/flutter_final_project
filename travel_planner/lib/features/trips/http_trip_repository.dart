import '../../core/api/api_client.dart';
import '../../core/api/api_exception.dart';
import 'trip.dart';
import 'trip_repository.dart';

// R8: the real collection on MockAPI: GET / POST (201) / PUT (200) /
// DELETE (200 or 204) on /trips.
class HttpTripRepository implements TripRepository {
  HttpTripRepository(this._api);

  final ApiClient _api;

  Trip _parse(Object? json, String where) {
    try {
      return Trip.fromJson(json as Map<String, dynamic>);
    } on TypeError catch (e) {
      throw BadResponseException('$where: $e'); // R15
    } on FormatException catch (e) {
      throw BadResponseException('$where: bad date: ${e.message}');
    }
  }

  @override
  Future<List<Trip>> getAll() async {
    final json = await _api.get(_api.uri('/trips'));
    if (json is! List) throw const BadResponseException('trips: not a list');
    return [for (final item in json) _parse(item, 'trips')];
  }

  @override
  Future<Trip> getById(String id) async =>
      _parse(await _api.get(_api.uri('/trips/$id')), 'trips/$id');

  @override
  Future<Trip> create(Trip draft) async => _parse(
    await _api.post(_api.uri('/trips'), draft.toJson()),
    'trips (POST)',
  );

  @override
  Future<Trip> update(Trip trip) async => _parse(
    await _api.put(_api.uri('/trips/${trip.id}'), trip.toJson()),
    'trips/${trip.id} (PUT)',
  );

  @override
  Future<void> delete(String id) => _api.delete(_api.uri('/trips/$id'));
}
