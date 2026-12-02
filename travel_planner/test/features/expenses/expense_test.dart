import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:travel_planner/features/expenses/expense.dart';
import 'package:travel_planner/features/expenses/expense_category.dart';

import '../../helpers/fixtures.dart';

Map<String, dynamic> json() => jsonDecode(expenseJson) as Map<String, dynamic>;

void main() {
  test('fromJson reads every field', () {
    final e = Expense.fromJson(json());
    expect(e.id, '11');
    expect(e.tripId, '7');
    expect(e.amount, 35.5);
    expect(e.category, ExpenseCategory.transport);
    expect(e.date, DateTime(2027, 6, 1));
    expect(e.note, isNull);
  });

  test('toJson -> fromJson gives the same expense back', () {
    final e = Expense.fromJson(json());
    final back = Expense.fromJson(jsonDecode(jsonEncode(e.toJson())));
    expect(back.title, e.title);
    expect(back.amount, e.amount);
    expect(back.date, e.date);
  });

  test('a number tripId and an unknown category still parse', () {
    final e = Expense.fromJson(
      json()
        ..['tripId'] = 7
        ..['category'] = 'souvenirs',
    );
    expect(e.tripId, '7');
    expect(e.category, ExpenseCategory.other);
  });

  test('a new expense is sent without an id', () {
    final e = Expense.fromJson(json()).copyWith(id: '');
    expect(e.toJson().containsKey('id'), isFalse);
  });
}
