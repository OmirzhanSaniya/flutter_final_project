import 'package:flutter/foundation.dart';

import '../../core/api/api_exception.dart';
import 'trip.dart';
import 'trip_repository.dart';

// R17: the collection's state. No BuildContext, mounted, SnackBar or
// Navigator: create / update / delete throw ApiException up to the
// screen, which decides what to show.
class TripsModel extends ChangeNotifier {
  TripsModel(this._repo);

  final TripRepository _repo;

  List<Trip> _items = const [];
  ApiException? error;
  bool loading = false;

  /// R16: the order lives in the model — a sorted COPY by country name;
  /// the server's list is never sorted in place.
  List<Trip> get items =>
      [..._items]..sort((a, b) => a.countryName.compareTo(b.countryName));

  int get count => _items.length; // for the badge (select)

  Future<void> load() async {
    loading = true;
    error = null;
    notifyListeners();
    try {
      _items = await _repo.getAll();
    } on ApiException catch (e) {
      logIfBug(e); // F10
      error = e;
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  // R23: the list reflects the SERVER's answer, not a local guess.
  Future<Trip> create(Trip draft) async {
    final saved = await _repo.create(draft); // with the server's id
    _items = [..._items, saved];
    notifyListeners();
    return saved;
  }

  Future<Trip> update(Trip trip) async {
    final saved = await _repo.update(trip);
    _items = [for (final t in _items) t.id == saved.id ? saved : t];
    notifyListeners();
    return saved;
  }

  Future<void> delete(String id) async {
    await _repo.delete(id); // throws -> the item stays in the list
    _items = [
      for (final t in _items)
        if (t.id != id) t,
    ];
    notifyListeners();
  }
}
