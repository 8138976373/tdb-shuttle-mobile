import 'package:flutter/material.dart';
import 'package:tdb_shuttle_mobile/core/theme/design_tokens.dart';

abstract final class AppBottomSheet {
  static Future<T?> show<T>(
    BuildContext context, {
    required Widget child,
    String? title,
    bool isScrollControlled = true,
  }) {
    final colors = Theme.of(context).colorScheme;
    return showModalBottomSheet<T>(
      context: context,
      isScrollControlled: isScrollControlled,
      backgroundColor: colors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(DesignTokens.radiusXl),
        ),
      ),
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: EdgeInsets.only(
            left: DesignTokens.spaceLg,
            right: DesignTokens.spaceLg,
            top: DesignTokens.spaceMd,
            bottom:
                MediaQuery.viewInsetsOf(sheetContext).bottom +
                DesignTokens.spaceLg,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: DesignTokens.spaceMd),
                  decoration: BoxDecoration(
                    color: colors.outline,
                    borderRadius: BorderRadius.circular(DesignTokens.radiusPill),
                  ),
                ),
              ),
              if (title != null) ...<Widget>[
                Text(
                  title,
                  style: Theme.of(sheetContext).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: DesignTokens.spaceMd),
              ],
              Flexible(child: child),
            ],
          ),
        ),
      ),
    );
  }
}
