import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/api/api_exception.dart';
import '../../core/widgets/busy_button.dart';
import 'trip.dart';
import 'trip_form_args.dart';
import 'trip_status.dart';
import 'trip_validators.dart';
import 'trips_model.dart';
import 'widgets/trip_dates_fields.dart';
import 'widgets/discard_dialog.dart';
import 'widgets/trip_choice_fields.dart';

// R24 / R25 / R26: one screen for create and edit.
class TripFormScreen extends StatefulWidget {
  const TripFormScreen(this.args, {super.key});

  final TripFormArgs args;

  @override
  State<TripFormScreen> createState() => _TripFormScreenState();
}

class _TripFormScreenState extends State<TripFormScreen> {
  final _formKey = GlobalKey<FormState>();
  // Controllers live in State, created once, disposed (R24).
  late final TextEditingController _budget;
  late final TextEditingController _notes;
  late final String _countryCode;
  late final String _countryName;
  DateTime? _start;
  DateTime? _end;
  late TripStatus _status;
  late int _rating;
  bool _dirty = false; // PopScope asks only when true
  bool _saving = false;

  Trip? get _editing => widget.args.trip;

  @override
  void initState() {
    super.initState();
    final t = _editing;
    final c = widget.args.country;
    _countryCode = t?.countryCode ?? c?.code ?? '';
    _countryName = t?.countryName ?? c?.name.common ?? '';
    _start = t?.startDate;
    _end = t?.endDate;
    _status = t?.status ?? TripStatus.planned;
    _rating = t?.rating ?? 3;
    _budget = TextEditingController(text: t == null ? '' : '${t.budget}');
    _notes = TextEditingController(text: t?.notes ?? '');
  }

  @override
  void dispose() {
    _budget.dispose();
    _notes.dispose();
    super.dispose();
  }

  void _change(VoidCallback f) => setState(() {
    f();
    _dirty = true;
  });

  Trip? _draft() {
    final start = _start;
    final end = _end;
    if (start == null || end == null) return null;
    return Trip(
      id: _editing?.id ?? '',
      countryCode: _countryCode,
      countryName: _countryName,
      startDate: start,
      endDate: end,
      budget: double.parse(_budget.text.trim().replaceAll(',', '.')),
      rating: _rating,
      status: _status,
      notes: _notes.text.trim().isEmpty ? null : _notes.text.trim(),
    );
  }

  Future<void> _save() async {
    // currentState! — the key is attached to the Form in build.
    if (!_formKey.currentState!.validate()) return;
    final draft = _draft();
    if (draft == null) return;
    setState(() => _saving = true);
    final model = context.read<TripsModel>();
    try {
      final saved = _editing == null
          ? await model.create(draft)
          : await model.update(draft);
      if (!mounted) return;
      _dirty = false; // Save never asks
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
    if (didPop) return; // a clean form, or our own pop after Save
    final leave = await confirmDiscard(context);
    if (leave && mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope<Object?>(
      canPop: !_dirty,
      onPopInvokedWithResult: _onPop,
      child: Scaffold(
        appBar: AppBar(
          title: Text(_editing == null ? 'New trip' : 'Edit trip'),
        ),
        body: Form(
          key: _formKey,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(_countryName, style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 12),
              TripDatesFields(
                start: _start,
                end: _end,
                onStart: (d) => _change(() => _start = d),
                onEnd: (d) => _change(() => _end = d),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _budget,
                decoration: const InputDecoration(labelText: 'Budget, USD'),
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                textInputAction: TextInputAction.next,
                onChanged: (_) => _change(() {}),
                onTapOutside: (_) => FocusScope.of(context).unfocus(),
                validator: TripValidators.budget,
              ),
              const SizedBox(height: 12),
              TripChoiceFields(
                status: _status,
                rating: _rating,
                onStatus: (s) => _change(() => _status = s),
                onRating: (r) => _change(() => _rating = r),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _notes,
                decoration: const InputDecoration(labelText: 'Notes'),
                maxLines: 3,
                textInputAction: TextInputAction.done,
                onChanged: (_) => _change(() {}),
                onTapOutside: (_) => FocusScope.of(context).unfocus(),
                validator: TripValidators.notes,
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
