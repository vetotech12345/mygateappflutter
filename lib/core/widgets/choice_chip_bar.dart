import 'package:flutter/material.dart';

import '../../app/theme/app_spacing.dart';

@immutable
class ChipOption<T> {
  const ChipOption({required this.value, required this.label, this.icon, this.count});

  final T value;
  final String label;
  final IconData? icon;
  final int? count;
}

/// Single-select chips. Scrolls horizontally by default (filters) or wraps
/// (form fields).
class ChoiceChipBar<T> extends StatelessWidget {
  const ChoiceChipBar({
    super.key,
    required this.options,
    required this.selected,
    required this.onSelected,
    this.wrap = false,
    this.padding = EdgeInsets.zero,
    this.large = false,
  });

  final List<ChipOption<T>> options;
  final T? selected;
  final ValueChanged<T> onSelected;
  final bool wrap;
  final EdgeInsetsGeometry padding;

  /// Bigger chips for quick selection on the guard app.
  final bool large;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final chips = [
      for (final option in options)
        ChoiceChip(
          key: ValueKey('chip-${option.value}'),
          selected: option.value == selected,
          onSelected: (_) => onSelected(option.value),
          avatar: option.icon == null ? null : Icon(option.icon, size: AppSizes.iconSm),
          labelPadding: large
              ? const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.xs)
              : null,
          label: Text(option.count == null ? option.label : '${option.label} (${option.count})'),
          labelStyle: option.value == selected
              ? theme.chipTheme.secondaryLabelStyle
              : theme.chipTheme.labelStyle,
        ),
    ];

    if (wrap) {
      return Padding(
        padding: padding,
        child: Wrap(spacing: AppSpacing.sm, runSpacing: AppSpacing.sm, children: chips),
      );
    }
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: padding,
      child: Row(
        children: [
          for (var i = 0; i < chips.length; i++) ...[
            if (i > 0) const SizedBox(width: AppSpacing.sm),
            chips[i],
          ],
        ],
      ),
    );
  }
}
