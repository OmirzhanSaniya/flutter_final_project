import 'expense.dart';

// R7: the contract for the third feature — CRUD on /expenses, always
// inside one trip. TripBudgetModel only knows this.
abstract interface class ExpenseRepository {
  Future<List<Expense>> getForTrip(String tripId);
  Future<Expense> create(Expense draft);
  Future<Expense> update(Expense expense);
  Future<void> delete(String id);
}
