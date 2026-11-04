import 'package:flutter/material.dart';

import '../../app/theme/app_spacing.dart';
import 'status_tone.dart';

/// Rounded surface card. Styling comes from `cardTheme`.
class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.onTap,
    this.padding = AppSpacing.cardPadding,
    this.accentTone,
    this.color,
  });

  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;

  /// Draws a colored border to highlight important items.
  final StatusTone? accentTone;

  /// Override the card surface (e.g. tinted callouts).
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final cardTheme = Theme.of(context).cardTheme;
    ShapeBorder? shape;
    if (accentTone != null) {
      shape = RoundedRectangleBorder(
        borderRadius: AppRadius.lgAll,
        side: BorderSide(color: accentTone!.resolve(context).solid, width: AppSizes.borderEmphasis),
      );
    }
    final content = Padding(padding: padding, child: child);
    return Card(
      shape: shape ?? cardTheme.shape,
      color: color,
      child: onTap == null ? content : InkWell(onTap: onTap, child: content),
    );
  }
}
