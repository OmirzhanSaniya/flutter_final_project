import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:travel_planner/features/countries/fake_country_repository.dart';
import 'package:travel_planner/features/expenses/fake_expense_repository.dart';
import 'package:travel_planner/features/expenses/trip_budget_model.dart';
import 'package:travel_planner/features/expenses/trip_budget_screen.dart';
import 'package:travel_planner/features/trips/fake_trip_repository.dart';

Future<TripBudgetModel> loaded(
  WidgetTester tester, {
  FakeExpenseRepository? expenses,
}) async {
  late TripBudgetModel m;
  await tester.runAsync(() async {
    final trip = await FakeTripRepository().getById('1');
    m = TripBudgetModel(
      trip,
      FakeCountryRepository(),
      expenses ?? FakeExpenseRepository(),
    );
    await m.load();
  });
  return m;
}

Future<void> pump(WidgetTester tester, TripBudgetModel m, double width) {
  tester.view.physicalSize = Size(width, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  return tester.pumpWidget(
    ChangeNotifierProvider.value(
      value: m,
      child: const MaterialApp(home: TripBudgetScreen()),
    ),
  );
}

void main() {
  testWidgets('phone: summary on top of the expenses', (tester) async {
    final m = await loaded(tester);
    await pump(tester, m, 400);
    expect(find.text(r'Spent $2,025.00 of $2,500.00'), findsOneWidget);
    expect(find.text('Hotel in Shinjuku'), findsOneWidget);
    expect(find.byType(VerticalDivider), findsNothing); // one column
  });

  testWidgets('F6: from 600 px the summary and the list are side by side', (
    tester,
  ) async {
    final m = await loaded(tester);
    await pump(tester, m, 900);
    expect(find.byType(VerticalDivider), findsOneWidget); // two columns
    expect(find.text('Hotel in Shinjuku'), findsOneWidget);
  });

  testWidgets('empty: the action is "Add expense"', (tester) async {
    final m = await loaded(tester, expenses: FakeExpenseRepository(seed: []));
    await pump(tester, m, 400);
    expect(find.text('No expenses yet'), findsOneWidget);
    expect(find.text('Add expense'), findsWidgets); // the view + the FAB
  });

  testWidgets('error: No connection with Retry', (tester) async {
    final m = await loaded(tester, expenses: FakeExpenseRepository(fail: true));
    await pump(tester, m, 400);
    expect(find.text('No connection'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);
  });
}
