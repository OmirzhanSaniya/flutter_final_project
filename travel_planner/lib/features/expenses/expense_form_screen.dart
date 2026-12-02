import 'package:flutter/material.dart';

import '../../core/api/api_exception.dart';
import '../../core/widgets/busy_button.dart';
import '../../core/widgets/date_field.dart';
import '../trips/widgets/discard_dialog.dart';
import 'expense.dart';
import 'expense_category.dart';
import 'expense_form_args.dart';
import 'expense_validators.dart';
import 'widgets/amount_field.dart';
import 'widgets/category_field.dart';

// One screen for a new expense and for editing one (like the trip form).
// F7: validates beside each field, Save is disabled while it saves,
// leaving with changes asks first, the keyboard never hides the button.
class ExpenseFormScreen extends StatefulWidget {
  const ExpenseFormScreen(this.args, {super.key});

  final ExpenseFormArgs args;

  @override
  State<ExpenseFormScreen> createState() => _ExpenseFormScreenState();
}

class _ExpenseFormScreenState extends State<ExpenseFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _title;
  late final TextEditingController _amount;
  late final TextEditingController _note;
  late ExpenseCategory _category;
  DateTime? _date;
  bool _dirty = false;
  bool _saving = false;

  Expense? get _editing => widget.args.expense;

  @override
  void initState() {
    super.initState();
    final e = _editing;
    _title = TextEditingController(text: e?.title ?? '');
    _amount = TextEditingController(text: e == null ? '' : '${e.amount}');
    _note = TextEditingController(text: e?.note ?? '');
    _category = e?.category ?? ExpenseCategory.food;
    _date = e?.date ?? widget.args.model.trip.startDate;
  }

  @override
  void dispose() {
    _title.dispose();
    _amount.dispose();
    _note.dispose();
    super.dispose();
  }

  void _change(VoidCallback f) => setState(() {
    f();
    _dirty = true;
  });

  Expense _draft(DateTime date) => Expense(
    id: _editing?.id ?? '',
    tripId: widget.args.model.trip.id,
    title: _title.text.trim(),
    amount: double.parse(_amount.text.trim().replaceAll(',', '.')),
    category: _category,
    date: date,
    note: _note.text.trim().isEmpty ? null : _note.text.trim(),
  );

  Future<void> _save() async {
    // currentState! — the key is attached to the Form in build.
    if (!_formKey.currentState!.validate()) return;
    final date = _date;
    if (date == null) return; // the validator already said so
    setState(() => _saving = true);
    final model = widget.args.model;
    try {
      final draft = _draft(date);
      final saved = _editing == null
          ? await model.add(draft)
          : await model.update(draft);
      if (!mounted) return;
      _dirty = false;
      Navigator.of(context).pop(saved); // R25: return the saved item
    } on ApiException {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not save. Try again.')),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _onPop(bool didPop, Object? result) async {
    if (didPop) return;
    final leave = await confirmDiscard(context);
    if (leave && mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final trip = widget.args.model.trip;
    return PopScope<Object?>(
      canPop: !_dirty,
      onPopInvokedWithResult: _onPop,
      child: Scaffold(
        appBar: AppBar(
          title: Text(_editing == null ? 'New expense' : 'Edit expense'),
        ),
        body: Form(
          key: _formKey,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              TextFormField(
                controller: _title,
                decoration: const InputDecoration(labelText: 'Title'),
                textInputAction: TextInputAction.next,
                onChanged: (_) => _change(() {}),
                validator: ExpenseValidators.title,
              ),
              const SizedBox(height: 12),
              AmountField(
                controller: _amount,
                onChanged: (_) => _change(() {}),
              ),
              const SizedBox(height: 12),
              CategoryField(
                value: _category,
                onChanged: (c) => _change(() => _category = c),
              ),
              const SizedBox(height: 12),
              DateField(
                label: 'Date',
                value: _date,
                firstDate: trip.startDate,
                lastDate: trip.endDate,
                validator: (d) =>
                    ExpenseValidators.date(d, trip.startDate, trip.endDate),
                onChanged: (d) => _change(() => _date = d),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _note,
                decoration: const InputDecoration(labelText: 'Note'),
                maxLines: 2,
                onChanged: (_) => _change(() {}),
              ),
              const SizedBox(height: 24),
              BusyButton(busy: _saving, label: 'Save', onPressed: _save),
            ],
          ),
        ),
      ),
    );
  }
}
