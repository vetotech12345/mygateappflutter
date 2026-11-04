import 'package:flutter/material.dart';

import '../constants/app_constants.dart';
import '../utils/debouncer.dart';

/// Search input that reports changes after the user pauses typing.
class AppSearchField extends StatefulWidget {
  const AppSearchField({
    super.key,
    required this.onChanged,
    this.hint = 'Search',
    this.initialValue = '',
    this.debounce = AppConstants.searchDebounce,
    this.autofocus = false,
  });

  final ValueChanged<String> onChanged;
  final String hint;
  final String initialValue;
  final Duration debounce;
  final bool autofocus;

  @override
  State<AppSearchField> createState() => _AppSearchFieldState();
}

class _AppSearchFieldState extends State<AppSearchField> {
  late final TextEditingController _controller = TextEditingController(text: widget.initialValue);
  late final Debouncer _debouncer = Debouncer(widget.debounce);

  @override
  void dispose() {
    _debouncer.dispose();
    _controller.dispose();
    super.dispose();
  }

  void _onChanged(String value) {
    setState(() {});
    _debouncer.run(() => widget.onChanged(value.trim()));
  }

  void _clear() {
    _controller.clear();
    _debouncer.cancel();
    setState(() {});
    widget.onChanged('');
  }

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: _controller,
      onChanged: _onChanged,
      autofocus: widget.autofocus,
      textInputAction: TextInputAction.search,
      onSubmitted: (value) {
        _debouncer.cancel();
        widget.onChanged(value.trim());
      },
      decoration: InputDecoration(
        hintText: widget.hint,
        prefixIcon: const Icon(Icons.search_rounded),
        suffixIcon: _controller.text.isEmpty
            ? null
            : IconButton(
                tooltip: 'Clear search',
                icon: const Icon(Icons.close_rounded),
                onPressed: _clear,
              ),
      ),
    );
  }
}
