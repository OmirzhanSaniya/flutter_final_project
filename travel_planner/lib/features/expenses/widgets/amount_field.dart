import 'package:flutter/material.dart';

import '../expense_validators.dart';

// The amount of the expense form: a decimal keyboard, comma allowed.
class AmountField extends StatelessWidget {
  const AmountField({
    super.key,
    required this.controller,
    required this.onChanged,
  });

  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      decoration: const InputDecoration(labelText: 'Amount, USD'),
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      onChanged: onChanged,
      validator: ExpenseValidators.amount,
    );
  }
}
