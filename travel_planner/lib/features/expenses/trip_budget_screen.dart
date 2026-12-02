import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/routes.dart';
import '../../core/widgets/api_error_view.dart';
import '../../core/widgets/loading_view.dart';
import '../trips/trip.dart';
import '../trips/trip_form_args.dart';
import 'expense.dart';
import 'expense_form_args.dart';
import 'trip_budget_model.dart';
import 'widgets/budget_summary.dart';
import 'widgets/expense_list.dart';

// One trip: country + budget + expenses (F5). Four states (F7).
// F6: a phone shows one column; from 600 px the summary and the list
// stand side by side.
class TripBudgetScreen extends StatelessWidget {
  const TripBudgetScreen({super.key});

  Future<void> _openForm(BuildContext context, [Expense? expense]) async {
    final m = context.read<TripBudgetModel>();
    final saved = await Navigator.of(context).pushNamed<Expense>(
      Routes.expenseForm,
      arguments: ExpenseFormArgs(m, expense),
    );
    if (saved == null || !context.mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text('${saved.title} saved')));
  }

  Future<void> _editTrip(BuildContext context) async {
    final m = context.read<TripBudgetModel>();
    final saved = await Navigator.of(context)
        .pushNamed<Trip>(Routes.tripForm, arguments: TripFormArgs.edit(m.trip));
    if (saved == null) return;
    m.replaceTrip(saved); // the new budget / dates, at once
  }

  @override
  Widget build(BuildContext context) {
    final m = context.watch<TripBudgetModel>();
    final error = m.error;
    final Widget body;
    if (m.loading) {
      body = const LoadingView();
    } else if (error != null) {
      body = ApiErrorView(error, onRetry: m.load);
    } else {
      body = LayoutBuilder(
        builder: (context, box) {
          final list = ExpenseList(
            m,
            header: box.maxWidth >= 600 ? null : BudgetSummary(m),
            onAdd: () => _openForm(context),
            onEdit: (e) => _openForm(context, e),
          );
          if (box.maxWidth < 600) return list;
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 340,
                child: SingleChildScrollView(child: BudgetSummary(m)),
              ),
              const VerticalDivider(width: 1),
              Expanded(child: list),
            ],
          );
        },
      );
    }
    return Scaffold(
      appBar: AppBar(
        title: Text(m.trip.countryName),
        actions: [
          IconButton(
            tooltip: 'Edit trip',
            icon: const Icon(Icons.edit),
            onPressed: () => _editTrip(context),
          ),
        ],
      ),
      body: RefreshIndicator(onRefresh: m.load, child: body),
      floatingActionButton: m.loading || error != null
          ? null
          : FloatingActionButton.extended(
              onPressed: () => _openForm(context),
              icon: const Icon(Icons.add),
              label: const Text('Add expense'),
            ),
    );
  }
}
