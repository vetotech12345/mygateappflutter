import 'package:flutter/material.dart';

import '../../app/theme/app_spacing.dart';
import '../../l10n/l10n.dart';
import 'status_tone.dart';

/// Pill showing an item status (visitor, delivery, complaint...).
class StatusChip extends StatelessWidget {
  const StatusChip({super.key, required this.label, required this.tone, this.icon, this.dense = false});

  final String label;
  final StatusTone tone;
  final IconData? icon;
  final bool dense;

  @override
  Widget build(BuildContext context) {
    final colors = tone.resolve(context);
    final textStyle = (dense ? Theme.of(context).textTheme.labelSmall : Theme.of(context).textTheme.labelMedium)
        ?.copyWith(color: colors.foreground);
    return Semantics(
      label: context.l10n.statusSemantics(label),
      excludeSemantics: true,
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: dense ? AppSpacing.sm : AppSpacing.md - 2,
          vertical: dense ? AppSpacing.xxs : AppSpacing.xs,
        ),
        decoration: BoxDecoration(color: colors.background, borderRadius: AppRadius.pillAll),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, size: dense ? AppSizes.iconXs - 2 : AppSizes.iconXs, color: colors.foreground),
              const SizedBox(width: AppSpacing.xs),
            ] else ...[
              Container(
                width: AppSizes.statusDot - 2,
                height: AppSizes.statusDot - 2,
                decoration: BoxDecoration(color: colors.solid, shape: BoxShape.circle),
              ),
              const SizedBox(width: AppSpacing.xs + 2),
            ],
            Flexible(child: Text(label, style: textStyle, maxLines: 1, overflow: TextOverflow.ellipsis)),
          ],
        ),
      ),
    );
  }
}

/// Circular tinted icon used in list items and headers.
class ToneIcon extends StatelessWidget {
  const ToneIcon({super.key, required this.icon, this.tone = StatusTone.primary, this.size = AppSizes.avatarMd});

  final IconData icon;
  final StatusTone tone;
  final double size;

  @override
  Widget build(BuildContext context) {
    final colors = tone.resolve(context);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: colors.background, borderRadius: BorderRadius.circular(size * 0.32)),
      alignment: Alignment.center,
      child: Icon(icon, size: size * 0.5, color: colors.foreground),
    );
  }
}
