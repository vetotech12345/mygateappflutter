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
  }) : isLarge = true;

  final IconData icon;
  final String label;
  final String? subtitle;
  final VoidCallback onTap;
  final StatusTone tone;
  final int badgeCount;
  final bool isLarge;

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
      label: badgeCount > 0 ? '$label, $badgeCount pending' : label,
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
