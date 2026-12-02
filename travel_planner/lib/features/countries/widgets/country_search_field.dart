import 'package:flutter/material.dart';

// F4: every letter goes to onChanged (the model waits 400 ms before it
// asks the API); Done on the keyboard and the clear button search now.
class CountrySearchField extends StatefulWidget {
  const CountrySearchField({
    super.key,
    required this.initial,
    required this.onChanged,
    required this.onSubmit,
  });

  final String initial;
  final ValueChanged<String> onChanged; // every letter (debounced later)
  final ValueChanged<String> onSubmit; // Done / clear: at once

  @override
  State<CountrySearchField> createState() => _CountrySearchFieldState();
}

class _CountrySearchFieldState extends State<CountrySearchField> {
  late final _controller = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _clear() {
    _controller.clear();
    widget.onSubmit('');
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: TextField(
        controller: _controller,
        textInputAction: TextInputAction.search,
        onChanged: widget.onChanged,
        onSubmitted: widget.onSubmit,
        onTapOutside: (_) => FocusScope.of(context).unfocus(),
        decoration: InputDecoration(
          hintText: 'Search countries',
          prefixIcon: const Icon(Icons.search),
          suffixIcon: IconButton(
            icon: const Icon(Icons.clear),
            onPressed: _clear,
          ),
          border: const OutlineInputBorder(),
        ),
      ),
    );
  }
}
