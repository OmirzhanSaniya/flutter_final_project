import 'expense.dart';
import 'trip_budget_model.dart';

/// What the expense form needs: the opened trip's model (to save
/// through) and, when editing, the expense itself.
class ExpenseFormArgs {
  const ExpenseFormArgs(this.model, [this.expense]);

  final TripBudgetModel model;
  final Expense? expense; // null = a new expense
}
