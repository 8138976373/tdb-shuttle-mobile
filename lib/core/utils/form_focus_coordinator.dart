import 'package:flutter/material.dart';

/// Coordinates validation and focus scrolling across multi-field forms.
abstract final class FormFocusCoordinator {
  /// Validates [formKey]; when invalid, scrolls to the first field carrying an error.
  static bool validateAndFocusFirstInvalid(
    GlobalKey<FormState> formKey, {
    List<GlobalKey<FormFieldState<dynamic>>> fieldKeys =
        const <GlobalKey<FormFieldState<dynamic>>>[],
  }) {
    final state = formKey.currentState;
    if (state == null) {
      return false;
    }
    final isValid = state.validate();
    if (isValid) {
      return true;
    }

    for (final key in fieldKeys) {
      final fieldState = key.currentState;
      final fieldContext = key.currentContext;
      if (fieldState != null && fieldState.hasError && fieldContext != null) {
        Scrollable.ensureVisible(
          fieldContext,
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOut,
        );
        break;
      }
    }
    return false;
  }
}
