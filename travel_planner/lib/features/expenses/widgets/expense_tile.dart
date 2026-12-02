import 'package:flutter/material.dart';

import '../../../core/widgets/date_field.dart';
import '../expense.dart';
import '../expense_category.dart';
import '../money.dart';

class ExpenseTile extends StatelessWidget {
  const ExpenseTile(this.expense, {super.key, required this.onTap});

  final Expense expense;
  final VoidCallback onTap;

  // The model has no icons (no Material there) — the widget picks them.
  static IconData icon(ExpenseCategory c) => switch (c) {
    ExpenseCategory.stay => Icons.hotel,
    ExpenseCategory.transport => Icons.flight,
    ExpenseCategory.food => Icons.restaurant,
    ExpenseCategory.fun => Icons.local_activity,
    ExpenseCategory.other => Icons.receipt,
  };

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon(expense.category)),
      title: Text(expense.title),
      subtitle: Text(
        '${expense.category.label} · ${DateField.format(expense.date)}',
      ),
      trailing: Text(money(expense.amount)),
      onTap: onTap,
    );
  }
}
