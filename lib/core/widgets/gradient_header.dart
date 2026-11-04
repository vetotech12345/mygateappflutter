import 'package:flutter/material.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_spacing.dart';

/// Brand gradient panel used at the top of dashboards and auth screens.
class GradientHeader extends StatelessWidget {
  const GradientHeader({super.key, required this.child, this.padding, this.bottomRadius = AppRadius.xxl});

  final Widget child;
  final EdgeInsetsGeometry? padding;
  final double bottomRadius;

  @override
  Widget build(BuildContext context) {
    final semantic = context.semanticColors;
    return Container(
      decoration: BoxDecoration(
        gradient: semantic.heroGradient,
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(bottomRadius)),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: padding ?? const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.lg, AppSpacing.xxl),
          child: DefaultTextStyle.merge(
            style: TextStyle(color: semantic.onHero),
            child: IconTheme.merge(data: IconThemeData(color: semantic.onHero), child: child),
          ),
        ),
      ),
    );
  }
}

/// Translucent pill shown on top of the gradient (flat number, gate...).
class HeroPill extends StatelessWidget {
  const HeroPill({super.key, required this.label, this.icon});

  final String label;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final semantic = context.semanticColors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.xs + 2),
      decoration: BoxDecoration(
        color: semantic.onHero.withValues(alpha: 0.16),
        borderRadius: AppRadius.pillAll,
        border: Border.all(color: semantic.onHero.withValues(alpha: 0.22)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: AppSizes.iconXs + 1, color: semantic.onHero),
            const SizedBox(width: AppSpacing.xs + 2),
          ],
          Flexible(
            child: Text(
              label,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(color: semantic.onHero),
            ),
          ),
        ],
      ),
    );
  }
}

/// App mark used on splash / auth screens.
class BrandMark extends StatelessWidget {
  const BrandMark({super.key, this.size = AppSizes.avatarXl, this.onGradient = true});

  final double size;
  final bool onGradient;

  @override
  Widget build(BuildContext context) {
    final semantic = context.semanticColors;
    final scheme = context.colors;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: onGradient ? semantic.onHero.withValues(alpha: 0.14) : scheme.primaryContainer,
        borderRadius: BorderRadius.circular(size * 0.3),
        border: onGradient ? Border.all(color: semantic.onHero.withValues(alpha: 0.28)) : null,
      ),
      child: Icon(
        Icons.shield_moon_rounded,
        size: size * 0.52,
        color: onGradient ? semantic.onHero : scheme.primary,
      ),
    );
  }
}
