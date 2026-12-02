import 'package:flutter_test/flutter_test.dart';
import 'package:travel_planner/features/expenses/expense_validators.dart';

void main() {
  final start = DateTime(2027, 4, 1);
  final end = DateTime(2027, 4, 10);

  test('title: required, at most 40 characters', () {
    expect(ExpenseValidators.title('  '), 'Enter a title');
    expect(ExpenseValidators.title('x' * 41), 'At most 40 characters');
    expect(ExpenseValidators.title('Ramen'), isNull);
  });

  test('amount: a number above zero, comma allowed', () {
    expect(ExpenseValidators.amount('abc'), 'Enter a number');
    expect(ExpenseValidators.amount('0'), 'Amount must be more than 0');
    expect(ExpenseValidators.amount('12,5'), isNull);
  });

  test('date: inside the trip, both ends included', () {
    expect(ExpenseValidators.date(null, start, end), 'Pick a date');
    expect(ExpenseValidators.date(start, start, end), isNull);
    expect(ExpenseValidators.date(end, start, end), isNull);
    expect(
      ExpenseValidators.date(DateTime(2027, 4, 11), start, end),
      'The date must be inside the trip',
    );
  });
}
