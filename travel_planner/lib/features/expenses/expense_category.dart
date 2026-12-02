// What the money went on. The dropdown in the form and the totals
// per category on the budget screen.
enum ExpenseCategory {
  stay('Stay'),
  transport('Transport'),
  food('Food'),
  fun('Fun'),
  other('Other');

  const ExpenseCategory(this.label);
  final String label;

  /// Unknown text from the server -> other (a safe default).
  static ExpenseCategory fromName(String? name) => ExpenseCategory.values
      .firstWhere((c) => c.name == name, orElse: () => ExpenseCategory.other);
}
