import 'package:flutter/material.dart';

import '../../app/theme/app_spacing.dart';
import 'status_tone.dart';

/// Dashboard shortcut. [QuickActionTile.large] is used on the guard app where
/// actions must be fast and easy to hit.
class QuickActionTile extends StatelessWidget {
  const QuickActionTile({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.tone = StatusTone.primary,
    this.badgeCount = 0,
    this.tag,
  })  : isLarge = false,
        subtitle = null;

  const QuickActionTile.large({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.subtitle,
    this.tone = StatusTone.primary,
    this.badgeCount = 0,
  })  : isLarge = true,
        tag = null;

  final IconData icon;
  final String label;
  final String? subtitle;
  final VoidCallback onTap;
  final StatusTone tone;
  final int badgeCount;
  final bool isLarge;

  /// Short label pinned to the icon, e.g. "Soon" or "New". Ignored when
  /// [badgeCount] is shown.
  final String? tag;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = tone.resolve(context);

    Widget iconBox = Container(
      width: isLarge ? AppSizes.quickActionIcon + 4 : AppSizes.quickActionIcon,
      height: isLarge ? AppSizes.quickActionIcon + 4 : AppSizes.quickActionIcon,
      decoration: BoxDecoration(color: colors.background, borderRadius: AppRadius.mdAll),
      alignment: Alignment.center,
      child: Icon(icon, color: colors.foreground, size: isLarge ? AppSizes.iconLg : AppSizes.iconMd + 2),
    );
    if (badgeCount > 0) {
      iconBox = Badge.count(count: badgeCount, child: iconBox);
    } else if (tag != null) {
      // Centred on the icon's top edge so it never spills out of narrow tiles.
      final tagColors = StatusTone.highlight.resolve(context);
      iconBox = Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.topCenter,
        children: [
          iconBox,
          Positioned(
            top: -AppSpacing.sm,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs + 2, vertical: AppSpacing.xxs),
              decoration: BoxDecoration(
                color: tagColors.background,
                borderRadius: AppRadius.pillAll,
                border: Border.all(color: theme.colorScheme.surfaceContainerLowest, width: AppSizes.borderEmphasis),
              ),
              child: Text(tag!, style: theme.textTheme.labelSmall?.copyWith(color: tagColors.foreground)),
            ),
          ),
        ],
      );
    }

    if (isLarge) {
      return Semantics(
        button: true,
        label: badgeCount > 0 ? '$label, $badgeCount pending' : label,
        excludeSemantics: true,
        child: Card(
          child: InkWell(
            onTap: onTap,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: AppSizes.guardActionHeight),
              child: Padding(
                padding: AppSpacing.cardPadding,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    iconBox,
                    const SizedBox(height: AppSpacing.md),
                    Text(label, style: theme.textTheme.titleMedium, maxLines: 2, overflow: TextOverflow.ellipsis),
                    if (subtitle != null)
                      Text(subtitle!, style: theme.textTheme.bodySmall, maxLines: 1, overflow: TextOverflow.ellipsis),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Semantics(
      button: true,
      label: badgeCount > 0 ? '$label, $badgeCount pending' : (tag != null ? '$label, $tag' : label),
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.lgAll,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm, horizontal: AppSpacing.xxs),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              iconBox,
              const SizedBox(height: AppSpacing.sm),
              Text(
                label,
                style: theme.textTheme.labelMedium?.copyWith(color: theme.colorScheme.onSurface),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
