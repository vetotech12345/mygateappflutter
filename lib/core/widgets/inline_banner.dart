import 'package:flutter/material.dart';

import '../../app/theme/app_spacing.dart';
import 'status_tone.dart';

/// Tinted message box for contextual info, warnings and waiting states.
class InlineBanner extends StatelessWidget {
  const InlineBanner({
    super.key,
    required this.message,
    this.title,
    this.icon,
    this.tone = StatusTone.info,
    this.action,
    this.showProgress = false,
  });

  final String message;
  final String? title;
  final IconData? icon;
  final StatusTone tone;
  final Widget? action;
  final bool showProgress;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = tone.resolve(context);
    final leading = showProgress
        ? SizedBox.square(
            dimension: AppSizes.iconMd,
            child: CircularProgressIndicator(strokeWidth: AppSizes.progressStroke, color: colors.foreground),
          )
        : Icon(icon ?? Icons.info_outline_rounded, color: colors.foreground, size: AppSizes.iconMd);

    return Semantics(
      liveRegion: true,
      child: Container(
        padding: AppSpacing.cardPaddingCompact,
        decoration: BoxDecoration(color: colors.background, borderRadius: AppRadius.mdAll),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(padding: const EdgeInsets.only(top: AppSpacing.xxs), child: leading),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (title != null) ...[
                    Text(title!, style: theme.textTheme.titleSmall?.copyWith(color: colors.foreground)),
                    const SizedBox(height: AppSpacing.xxs),
                  ],
                  Text(message, style: theme.textTheme.bodyMedium?.copyWith(color: colors.foreground)),
                  if (action != null) ...[
                    const SizedBox(height: AppSpacing.sm),
                    action!,
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
