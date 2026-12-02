import '../../core/api/api_exception.dart';
import 'expense.dart';
import 'expense_category.dart';
import 'expense_repository.dart';

// R7 / F11: an in-memory server for expenses. Deterministic, fails on
// demand, and its trip ids match FakeTripRepository ('1' Japan,
// '2' Italy), so USE_FAKES=true shows a full budget screen.
class FakeExpenseRepository implements ExpenseRepository {
  FakeExpenseRepository({
    this.fail = false,
    this.delay = Duration.zero,
    List<Expense>? seed,
  }) : _items = [...(seed ?? _defaultSeed)];

  bool fail; // true -> NoConnectionException
  final Duration delay;
  final List<Expense> _items;
  int _nextId = 100;

  static final _defaultSeed = [
    Expense(
      id: '1',
      tripId: '1',
      title: 'Flight Almaty – Tokyo',
      amount: 900,
      category: ExpenseCategory.transport,
      date: DateTime(2027, 4, 1),
    ),
    Expense(
      id: '2',
      tripId: '1',
      title: 'Hotel in Shinjuku',
      amount: 1100,
      category: ExpenseCategory.stay,
      date: DateTime(2027, 4, 1),
      note: '9 nights',
    ),
    Expense(
      id: '3',
      tripId: '1',
      title: 'Ramen',
      amount: 25,
      category: ExpenseCategory.food,
      date: DateTime(2027, 4, 2),
    ),
    Expense(
      id: '4',
      tripId: '2',
      title: 'Colosseum tickets',
      amount: 40,
      category: ExpenseCategory.fun,
      date: DateTime(2026, 7, 6),
    ),
  ];

  Future<void> _wait() async {
    await Future<void>.delayed(delay);
    if (fail) throw const NoConnectionException();
  }

  int _indexOf(String id) {
    final i = _items.indexWhere((e) => e.id == id);
    if (i < 0) throw const NotFoundException();
    return i;
  }

  @override
  Future<List<Expense>> getForTrip(String tripId) async {
    await _wait();
    return [
      for (final e in _items)
        if (e.tripId == tripId) e,
    ];
  }

  @override
  Future<Expense> create(Expense draft) async {
    await _wait();
    final saved = draft.copyWith(id: '${_nextId++}');
    _items.add(saved);
    return saved;
  }

  @override
  Future<Expense> update(Expense expense) async {
    await _wait();
    _items[_indexOf(expense.id)] = expense;
    return expense;
  }

  @override
  Future<void> delete(String id) async {
    await _wait();
    _items.removeAt(_indexOf(id));
  }
}
