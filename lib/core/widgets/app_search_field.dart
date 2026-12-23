import 'package:flutter/material.dart';
import 'package:tdb_shuttle_mobile/core/theme/design_tokens.dart';
import 'package:tdb_shuttle_mobile/core/utils/debouncer.dart';

/// Debounced search input with clear button.
class AppSearchField extends StatefulWidget {
  const AppSearchField({
    required this.hintText,
    required this.onChanged,
    super.key,
    this.controller,
    this.debounce = true,
  });

  final String hintText;
  final ValueChanged<String> onChanged;
  final TextEditingController? controller;
  final bool debounce;

  @override
  State<AppSearchField> createState() => _AppSearchFieldState();
}

class _AppSearchFieldState extends State<AppSearchField> {
  TextEditingController? _ownedController;
  final Debouncer _debouncer = Debouncer();

  TextEditingController get _effectiveController =>
      widget.controller ?? (_ownedController ??= TextEditingController());

  @override
  void dispose() {
    _debouncer.dispose();
    _ownedController?.dispose();
    super.dispose();
  }

  void _emit(String value) {
    setState(() {});
    if (widget.debounce) {
      _debouncer.run(() => widget.onChanged(value));
    } else {
      widget.onChanged(value);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final hasText = _effectiveController.text.isNotEmpty;

    return Padding(
      padding: const EdgeInsets.only(bottom: DesignTokens.spaceMd),
      child: TextField(
        controller: _effectiveController,
        onChanged: _emit,
        decoration: InputDecoration(
          hintText: widget.hintText,
          prefixIcon: Icon(
            Icons.search_rounded,
            color: colors.onSurfaceVariant,
          ),
          suffixIcon: hasText
              ? ExcludeFocus(
                  child: IconButton(
                    icon: const Icon(Icons.close_rounded, size: 18),
                    onPressed: () {
                      _effectiveController.clear();
                      _debouncer.cancel();
                      setState(() {});
                      widget.onChanged('');
                    },
                  ),
                )
              : null,
        ),
      ),
    );
  }
}
