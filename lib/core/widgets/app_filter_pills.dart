import 'package:flutter/material.dart';
import 'package:tdb_shuttle_mobile/core/theme/design_tokens.dart';

/// Horizontal row of pill filter chips.
class AppFilterPills extends StatelessWidget {
  const AppFilterPills({
    required this.options,
    required this.selected,
    required this.onSelected,
    super.key,
    this.allLabel = 'All',
  });

  final List<String> options;
  final String selected;
  final ValueChanged<String> onSelected;
  final String allLabel;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.only(bottom: DesignTokens.spaceMd),
      child: Row(
        children: options.map((opt) {
          final isSelected = opt == selected;
          final label = opt.isEmpty ? allLabel : opt;
          return Padding(
            padding: const EdgeInsetsDirectional.only(end: DesignTokens.spaceSm),
            child: InkWell(
              borderRadius: BorderRadius.circular(DesignTokens.radiusPill),
              onTap: () => onSelected(opt),
              child: AnimatedContainer(
                duration: DesignTokens.animFast,
                constraints: const BoxConstraints(minHeight: 40),
                alignment: Alignment.center,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: isSelected ? colors.primary : colors.surface,
                  borderRadius: BorderRadius.circular(DesignTokens.radiusPill),
                  border: Border.all(
                    color: isSelected ? colors.primary : colors.outline,
                  ),
                ),
                child: Text(
                  label,
                  style: TextStyle(
                    color: isSelected ? colors.onPrimary : colors.onSurface,
                    fontSize: 13,
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
