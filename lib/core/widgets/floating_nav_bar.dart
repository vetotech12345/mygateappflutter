import 'package:flutter/material.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_spacing.dart';
import 'layout.dart';

/// One tab in a [FloatingNavBar].
class FloatingNavItem {
  const FloatingNavItem({
    required this.icon,
    required this.selectedIcon,
    required this.label,
    this.badgeCount = 0,
  });

  final IconData icon;
  final IconData selectedIcon;
  final String label;
  final int badgeCount;
}

/// Pill-shaped bottom navigation that floats just above the screen edge.
/// The selected tab gets a tinted pill behind both its icon and its label.
class FloatingNavBar extends StatelessWidget {
  const FloatingNavBar({
    super.key,
    required this.items,
    required this.selectedIndex,
    required this.onSelected,
  });

  final List<FloatingNavItem> items;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  static const double _innerPadding = AppSpacing.xs + 2;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return SafeArea(
      top: false,
      // Sit right above the gesture bar, but never flush with the screen edge.
      minimum: const EdgeInsets.only(bottom: AppSpacing.md),
      child: ContentContainer(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.xs, AppSpacing.lg, 0),
          child: DecoratedBox(
            decoration: ShapeDecoration(
              color: scheme.surfaceContainerLowest,
              shape: StadiumBorder(side: BorderSide(color: scheme.outlineVariant, width: AppSizes.hairline)),
              shadows: [
                BoxShadow(color: context.semanticColors.shadow, blurRadius: 24, offset: const Offset(0, 8)),
                BoxShadow(color: context.semanticColors.shadow, blurRadius: 4, offset: const Offset(0, 1)),
              ],
            ),
            child: Padding(
              padding: const EdgeInsets.all(_innerPadding),
              child: Row(
                children: [
                  for (var i = 0; i < items.length; i++)
                    Expanded(
                      child: _NavButton(
                        item: items[i],
                        selected: i == selectedIndex,
                        onTap: () => onSelected(i),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NavButton extends StatelessWidget {
  const _NavButton({required this.item, required this.selected, required this.onTap});

  final FloatingNavItem item;
  final bool selected;
  final VoidCallback onTap;

  static const double _minHeight = 56;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final color = selected ? scheme.primary : scheme.onSurface;

    Widget icon = Icon(selected ? item.selectedIcon : item.icon, color: color, size: AppSizes.iconMd + 2);
    if (item.badgeCount > 0) {
      icon = Badge.count(count: item.badgeCount, child: icon);
    }

    return Semantics(
      button: true,
      selected: selected,
      label: item.badgeCount > 0 ? '${item.label}, ${item.badgeCount} pending' : item.label,
      excludeSemantics: true,
      // The tinted pill sits below a transparent Material so the ripple still
      // shows on top of it.
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        constraints: const BoxConstraints(minHeight: _minHeight),
        decoration: ShapeDecoration(
          shape: const StadiumBorder(),
          color: selected ? scheme.primaryContainer : scheme.primaryContainer.withValues(alpha: 0),
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: onTap,
            customBorder: const StadiumBorder(),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: _minHeight),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs, vertical: AppSpacing.xs + 2),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    icon,
                    const SizedBox(height: AppSpacing.xxs),
                    Text(
                      item.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: color,
                        fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
