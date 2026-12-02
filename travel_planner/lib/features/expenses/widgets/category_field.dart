import 'package:flutter/material.dart';

import '../expense_category.dart';

// The category dropdown of the expense form.
class CategoryField extends StatelessWidget {
  const CategoryField({
    super.key,
    required this.value,
    required this.onChanged,
  });

  final ExpenseCategory value;
  final ValueChanged<ExpenseCategory> onChanged;

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<ExpenseCategory>(
      initialValue: value,
      decoration: const InputDecoration(labelText: 'Category'),
      items: [
        for (final c in ExpenseCategory.values)
          DropdownMenuItem(value: c, child: Text(c.label)),
      ],
      onChanged: (c) {
        if (c != null) onChanged(c);
      },
    );
  }
}
