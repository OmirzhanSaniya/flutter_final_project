import 'package:flutter/foundation.dart';

import '../../core/api/api_exception.dart';
import '../countries/country.dart';
import '../countries/country_repository.dart';
import '../trips/trip.dart';
import 'expense.dart';
import 'expense_category.dart';
import 'expense_repository.dart';

// F5: the screen that composes BOTH resources. One trip (collection)
// + its country (catalogue) + its expenses (third resource) are joined
// HERE, in the model, so the join is tested without a widget.
// One model per opened trip: created by the route, disposed with it.
class TripBudgetModel extends ChangeNotifier {
  TripBudgetModel(this.trip, this._countries, this._expenses);

  Trip trip; // replaced after "Edit trip" (see replaceTrip)
  final CountryRepository _countries;
  final ExpenseRepository _expenses;

  List<Expense> _items = const [];
  Country? country; // null while loading, or if the catalogue failed
  ApiException? error;
  bool loading = false;
  bool _disposed = false;

  /// Newest first — a sorted COPY; the server's list is never touched.
  List<Expense> get items =>
      [..._items]..sort((a, b) => b.date.compareTo(a.date));

  // ---- the join: derived values, computed from the data, never stored.

  double get spent => _items.fold(0, (sum, e) => sum + e.amount);

  double get left => trip.budget - spent;

  bool get overBudget => spent > trip.budget;

  /// 0.0 .. 1.0+ for the progress bar.
  double get usedShare => trip.budget == 0 ? 0 : spent / trip.budget;

  /// Totals per category, biggest first; categories with 0 are left out.
  List<(ExpenseCategory, double)> get byCategory {
    final totals = <ExpenseCategory, double>{};
    for (final e in _items) {
      totals[e.category] = (totals[e.category] ?? 0) + e.amount;
    }
    return [for (final MapEntry(:key, :value) in totals.entries) (key, value)]
      ..sort((a, b) => b.$2.compareTo(a.$2));
  }

  /// From the catalogue: "Japanese yen (¥)". null = unknown.
  String? get localCurrency {
    final c = country;
    if (c == null || c.currencies.isEmpty) return null;
    final cur = c.currencies.first;
    final symbol = cur.symbol;
    return symbol == null ? cur.name : '${cur.name} ($symbol)';
  }

  // ---- loading

  Future<void> load() async {
    loading = true;
    error = null;
    _notify();
    // The two requests go out together; neither waits for the other.
    final countryFuture = _loadCountry();
    try {
      _items = await _expenses.getForTrip(trip.id);
    } on ApiException catch (e) {
      logIfBug(e); // F10
      error = e;
    }
    await countryFuture;
    loading = false;
    _notify();
  }

  // The catalogue is extra information: if it fails, the budget still
  // works, the screen just shows the country code without a flag.
  Future<void> _loadCountry() async {
    try {
      country = await _countries.getByCode(trip.countryCode);
    } on ApiException catch (e) {
      logIfBug(e);
      country = null;
    }
  }

  // ---- CRUD: the list follows the SERVER's answer (R23).

  Future<Expense> add(Expense draft) async {
    final saved = await _expenses.create(draft);
    _items = [..._items, saved];
    _notify();
    return saved;
  }

  Future<Expense> update(Expense expense) async {
    final saved = await _expenses.update(expense);
    _items = [for (final e in _items) e.id == saved.id ? saved : e];
    _notify();
    return saved;
  }

  Future<void> delete(String id) async {
    await _expenses.delete(id); // throws -> the row stays
    _items = [
      for (final e in _items)
        if (e.id != id) e,
    ];
    _notify();
  }

  /// After "Edit trip" saved a new budget or dates.
  void replaceTrip(Trip saved) {
    trip = saved;
    _notify();
  }

  // Pool task 9: the user may leave the screen while a request is in
  // flight. The route disposes this model; the late answer must not
  // call notifyListeners on a disposed ChangeNotifier (that throws).
  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
