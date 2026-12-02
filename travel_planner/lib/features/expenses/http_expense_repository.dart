import '../../core/api/api_client.dart';
import '../../core/api/api_exception.dart';
import 'expense.dart';
import 'expense_repository.dart';

// The real expenses: a second resource in the same MockAPI project as
// /trips. GET /expenses?tripId=7 asks the SERVER to filter.
class HttpExpenseRepository implements ExpenseRepository {
  HttpExpenseRepository(this._api);

  final ApiClient _api;

  Expense _parse(Object? json, String where) {
    try {
      return Expense.fromJson(json as Map<String, dynamic>);
    } on TypeError catch (e) {
      throw BadResponseException('$where: $e'); // R15: resource + field
    } on FormatException catch (e) {
      throw BadResponseException('$where: bad date: ${e.message}');
    }
  }

  @override
  Future<List<Expense>> getForTrip(String tripId) async {
    final Object? json;
    try {
      json = await _api.get(_api.uri('/expenses', {'tripId': tripId}));
    } on NotFoundException {
      // MockAPI answers 404 when a filter matches nothing: for a list
      // that means "no expenses yet", not an error.
      return const [];
    }
    if (json is! List) throw const BadResponseException('expenses: not a list');
    return [
      for (final item in json)
        // A filter may match "1" inside "12", so we check it once more.
        if (_parse(item, 'expenses') case final e when e.tripId == tripId) e,
    ];
  }

  @override
  Future<Expense> create(Expense draft) async => _parse(
    await _api.post(_api.uri('/expenses'), draft.toJson()),
    'expenses (POST)',
  );

  @override
  Future<Expense> update(Expense expense) async => _parse(
    await _api.put(_api.uri('/expenses/${expense.id}'), expense.toJson()),
    'expenses/${expense.id} (PUT)',
  );

  @override
  Future<void> delete(String id) => _api.delete(_api.uri('/expenses/$id'));
}
