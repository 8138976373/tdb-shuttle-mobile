import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:tdb_shuttle_mobile/core/theme/design_tokens.dart';

/// Shared text field enforcing App Form Standards:
/// - Live validation (`AutovalidateMode.onUserInteraction`)
/// - Enter moves to next field ONLY when current field is valid
/// - Password eye toggle wrapped in [ExcludeFocus] so Tab/Enter skips it
/// - Server 422 field error mapping via [serverErrorText]
class AppTextField extends StatefulWidget {
  const AppTextField({
    required this.label,
    super.key,
    this.fieldKey,
    this.focusNode,
    this.controller,
    this.initialValue,
    this.validator,
    this.serverErrorText,
    this.keyboardType,
    this.inputFormatters,
    this.autofillHints,
    this.obscureText = false,
    this.maxLines = 1,
    this.hintText,
    this.prefixIcon,
    this.suffixIcon,
    this.labelIcon,
    this.onChanged,
    this.onSubmitted,
    this.textInputAction,
    this.enabled = true,
    this.readOnly = false,
  });

  final String label;
  final GlobalKey<FormFieldState<String>>? fieldKey;
  final FocusNode? focusNode;
  final TextEditingController? controller;
  final String? initialValue;
  final String? Function(String?)? validator;
  final String? serverErrorText;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final Iterable<String>? autofillHints;
  final bool obscureText;
  final int maxLines;
  final String? hintText;
  final Widget? prefixIcon;
  final Widget? suffixIcon;
  final IconData? labelIcon;
  final ValueChanged<String>? onChanged;
  final VoidCallback? onSubmitted;
  final TextInputAction? textInputAction;
  final bool enabled;
  final bool readOnly;

  @override
  State<AppTextField> createState() => _AppTextFieldState();
}

class _AppTextFieldState extends State<AppTextField> {
  late GlobalKey<FormFieldState<String>> _internalFieldKey;
  FocusNode? _ownedFocusNode;
  late bool _obscured;

  GlobalKey<FormFieldState<String>> get _effectiveFieldKey =>
      widget.fieldKey ?? _internalFieldKey;

  FocusNode get _effectiveFocusNode =>
      widget.focusNode ?? (_ownedFocusNode ??= FocusNode());

  @override
  void initState() {
    super.initState();
    _internalFieldKey = GlobalKey<FormFieldState<String>>();
    _obscured = widget.obscureText;
  }

  @override
  void dispose() {
    _ownedFocusNode?.dispose();
    super.dispose();
  }

  List<TextInputFormatter>? _resolveFormatters() {
    if (widget.inputFormatters != null) {
      return widget.inputFormatters;
    }
    if (widget.keyboardType == TextInputType.phone) {
      return <TextInputFormatter>[
        FilteringTextInputFormatter.allow(
          RegExp(r'[0-9+\s\-\u0660-\u0669\u06F0-\u06F9\u0966-\u096F\u0D66-\u0D6F]'),
        ),
        LengthLimitingTextInputFormatter(16),
      ];
    }
    if (widget.keyboardType == TextInputType.number ||
        widget.keyboardType ==
            const TextInputType.numberWithOptions(decimal: true)) {
      return <TextInputFormatter>[
        FilteringTextInputFormatter.allow(
          RegExp(r'[0-9.\u0660-\u0669\u06F0-\u06F9\u0966-\u096F\u0D66-\u0D6F]'),
        ),
      ];
    }
    return null;
  }

  void _handleEditingComplete() {
    final isValid = _effectiveFieldKey.currentState?.validate() ?? true;
    final hasServerError =
        widget.serverErrorText != null && widget.serverErrorText!.isNotEmpty;

    if (!isValid || hasServerError) {
      _effectiveFocusNode.requestFocus();
      return;
    }

    final action =
        widget.textInputAction ??
        (widget.onSubmitted != null
            ? TextInputAction.done
            : TextInputAction.next);

    if (action == TextInputAction.done) {
      _effectiveFocusNode.unfocus();
      widget.onSubmitted?.call();
    } else if (action == TextInputAction.next) {
      FocusScope.of(context).nextFocus();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final colors = Theme.of(context).colorScheme;
    final effectiveAction =
        widget.textInputAction ??
        (widget.maxLines > 1 && !widget.obscureText
            ? TextInputAction.newline
            : (widget.onSubmitted != null
                  ? TextInputAction.done
                  : TextInputAction.next));

    var resolvedSuffix = widget.suffixIcon;
    if (widget.obscureText) {
      resolvedSuffix = ExcludeFocus(
        child: IconButton(
          focusNode: FocusNode(
            skipTraversal: true,
            canRequestFocus: false,
          ),
          constraints: const BoxConstraints(
            minWidth: DesignTokens.minTapTarget,
            minHeight: DesignTokens.minTapTarget,
          ),
          icon: Icon(
            _obscured
                ? Icons.visibility_outlined
                : Icons.visibility_off_outlined,
            color: colors.onSurfaceVariant,
          ),
          onPressed: () => setState(() => _obscured = !_obscured),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                if (widget.labelIcon != null) ...<Widget>[
                  Icon(
                    widget.labelIcon,
                    size: 14,
                    color: colors.onSurfaceVariant,
                  ),
                  const SizedBox(width: 5),
                ],
                Flexible(
                  child: Text(
                    widget.label,
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: colors.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
          TextFormField(
            key: _effectiveFieldKey,
            focusNode: _effectiveFocusNode,
            controller: widget.controller,
            initialValue: widget.controller == null ? widget.initialValue : null,
            validator: widget.validator,
            autovalidateMode: AutovalidateMode.onUserInteraction,
            style: const TextStyle(fontSize: 14),
            keyboardType: widget.keyboardType,
            inputFormatters: _resolveFormatters(),
            autofillHints: widget.autofillHints,
            obscureText: _obscured,
            enableSuggestions: !widget.obscureText,
            autocorrect: !widget.obscureText,
            maxLines: widget.obscureText ? 1 : widget.maxLines,
            onChanged: widget.onChanged,
            onEditingComplete: effectiveAction == TextInputAction.newline
                ? null
                : _handleEditingComplete,
            textInputAction: effectiveAction,
            enabled: widget.enabled,
            readOnly: widget.readOnly,
            textAlign: isRtl ? TextAlign.right : TextAlign.left,
            decoration: InputDecoration(
              hintText: widget.hintText ?? widget.label,
              errorText: widget.serverErrorText,
              hintStyle: TextStyle(
                color: colors.onSurfaceVariant.withValues(alpha: 0.55),
              ),
              prefixIcon: widget.prefixIcon,
              suffixIcon: resolvedSuffix,
            ),
          ),
        ],
      ),
    );
  }
}
