import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../core/api/api_exception.dart';
import 'country.dart';
import 'country_repository.dart';

// R17: one ChangeNotifier per feature. No BuildContext, no mounted,
// no SnackBar, no Navigator.
class CountriesModel extends ChangeNotifier {
  CountriesModel(this._repo, {this.region});

  final CountryRepository _repo;

  List<Country> items = const [];
  ApiException? error;
  bool loading = false;
  bool fromCache = false;

  String _query = '';
  String get query => _query;
  String? region; // the default filter from settings; null = all

  int _request = 0; // R12: a newer search makes older answers stale

  // F4: search as you type. Every letter restarts the timer; only when
  // the user stops typing for [debounce] does ONE request go out.
  static const debounce = Duration(milliseconds: 400);
  Timer? _timer;

  /// From the search field's onChanged — every letter.
  void onQueryChanged(String text) {
    _timer?.cancel(); // the previous letter's request never happens
    _timer = Timer(debounce, () {
      if (text.trim() != _query) search(text);
    });
  }

  /// Done on the keyboard, the clear button, "Show all": right now.
  Future<void> search(String query) {
    _timer?.cancel();
    _query = query.trim();
    return load();
  }

  @override
  void dispose() {
    _timer?.cancel(); // no search after the model is gone
    super.dispose();
  }

  Future<void> setRegion(String? value) {
    region = value;
    return load();
  }

  Future<void> load() async {
    final mine = ++_request;
    loading = true;
    error = null;
    notifyListeners();
    try {
      final result = await _repo.search(query: _query, region: region);
      if (mine != _request) return; // an older answer arrived late: ignore
      items = result.items;
      fromCache = result.fromCache;
    } on ApiException catch (e) {
      if (mine != _request) return;
      logIfBug(e); // F10
      error = e;
    } finally {
      if (mine == _request) {
        loading = false;
        notifyListeners();
      }
    }
  }
}
