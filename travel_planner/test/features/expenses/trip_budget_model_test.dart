import 'package:flutter_test/flutter_test.dart';
import 'package:travel_planner/core/api/api_exception.dart';
import 'package:travel_planner/features/countries/fake_country_repository.dart';
import 'package:travel_planner/features/expenses/expense_category.dart';
import 'package:travel_planner/features/expenses/fake_expense_repository.dart';
import 'package:travel_planner/features/expenses/trip_budget_model.dart';
import 'package:travel_planner/features/trips/fake_trip_repository.dart';
import 'package:travel_planner/features/trips/trip.dart';

Future<Trip> japan() async => FakeTripRepository().getById('1');

void main() {
  test('F5: load joins the trip, its country and its expenses', () async {
    final m = TripBudgetModel(
      await japan(),
      FakeCountryRepository(),
      FakeExpenseRepository(),
    );
    await m.load();
    expect(m.country?.name.common, 'Japan'); // from the catalogue
    expect(m.items, hasLength(3)); // only trip 1's expenses
    expect(m.spent, 2025); // 900 + 1100 + 25
    expect(m.left, 475); // budget 2500 - 2025
    expect(m.overBudget, isFalse);
    expect(m.localCurrency, 'Japanese yen (¥)');
  });

  test('byCategory: totals per category, biggest first', () async {
    final m = TripBudgetModel(
      await japan(),
      FakeCountryRepository(),
      FakeExpenseRepository(),
    );
    await m.load();
    expect(m.byCategory.first, (ExpenseCategory.stay, 1100.0));
    expect(m.byCategory.map((r) => r.$1), [
      ExpenseCategory.stay,
      ExpenseCategory.transport,
      ExpenseCategory.food,
    ]);
  });

  test('the catalogue fails -> expenses still load, no country', () async {
    final m = TripBudgetModel(
      await japan(),
      FakeCountryRepository(fail: true),
      FakeExpenseRepository(),
    );
    await m.load();
    expect(m.error, isNull);
    expect(m.country, isNull);
    expect(m.items, hasLength(3));
  });

  test('expenses fail -> error for the screen', () async {
    final m = TripBudgetModel(
      await japan(),
      FakeCountryRepository(),
      FakeExpenseRepository(fail: true),
    );
    await m.load();
    expect(m.error, isA<NoConnectionException>());
    expect(m.loading, isFalse);
  });

  test('add uses the server id and changes the total', () async {
    final m = TripBudgetModel(
      await japan(),
      FakeCountryRepository(),
      FakeExpenseRepository(),
    );
    await m.load();
    final saved = await m.add(m.items.first.copyWith(id: '', amount: 600));
    expect(saved.id, '100');
    expect(m.spent, 2625);
    expect(m.overBudget, isTrue); // 2625 > 2500
  });

  test('a failed delete keeps the row (the server said no)', () async {
    final repo = FakeExpenseRepository();
    final m = TripBudgetModel(await japan(), FakeCountryRepository(), repo);
    await m.load();
    repo.fail = true;
    await expectLater(m.delete('3'), throwsA(isA<NoConnectionException>()));
    expect(m.items, hasLength(3));
  });

  test('pool 9: leaving the screen mid-load throws nothing', () async {
    final m = TripBudgetModel(
      await japan(),
      FakeCountryRepository(delay: const Duration(milliseconds: 50)),
      FakeExpenseRepository(delay: const Duration(milliseconds: 50)),
    );
    final loading = m.load();
    m.dispose(); // the user pressed Back
    await loading; // the late answer must not call notifyListeners
  });
}
