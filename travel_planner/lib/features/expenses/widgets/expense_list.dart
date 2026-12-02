import 'package:flutter/material.dart';

import '../../../core/api/api_exception.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../../../core/widgets/message_view.dart';
import '../expense.dart';
import '../trip_budget_model.dart';
import 'expense_tile.dart';

// The expenses of one trip. Swipe deletes (after a question), tap
// edits. [header] scrolls together with the list on a phone.
class ExpenseList extends StatelessWidget {
  const ExpenseList(
    this.m, {
    super.key,
    this.header,
    required this.onAdd,
    required this.onEdit,
  });

  final TripBudgetModel m;
  final Widget? header;
  final VoidCallback onAdd;
  final ValueChanged<Expense> onEdit;

  Future<bool> _delete(BuildContext context, Expense e) async {
    final yes = await confirmDestructive(
      context,
      title: 'Delete this expense?',
      message: '"${e.title}" will be removed from the server.',
    );
    if (!yes || !context.mounted) return false;
    try {
      await m.delete(e.id);
      return true;
    } on ApiException {
      if (!context.mounted) return false;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not delete. Try again.')),
      );
      return false; // the server said no -> the row comes back
    }
  }

  @override
  Widget build(BuildContext context) {
    final items = m.items;
    final header = this.header;
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.only(bottom: 88), // room for the FAB
      children: [
        ?header,
        if (items.isEmpty)
          // The empty state offers the one action that fixes it.
          SizedBox(
            height: 280,
            child: MessageView(
              icon: Icons.receipt_long,
              title: 'No expenses yet',
              detail: 'Add the first thing you paid for.',
              actionLabel: 'Add expense',
              onAction: onAdd,
            ),
          ),
        for (final e in items)
          Dismissible(
            key: ValueKey(e.id),
            direction: DismissDirection.endToStart,
            background: ColoredBox(
              color: Theme.of(context).colorScheme.errorContainer,
              child: const Align(
                alignment: Alignment.centerRight,
                child: Padding(
                  padding: EdgeInsets.only(right: 16),
                  child: Icon(Icons.delete),
                ),
              ),
            ),
            confirmDismiss: (_) => _delete(context, e),
            child: ExpenseTile(e, onTap: () => onEdit(e)),
          ),
      ],
    );
  }
}
