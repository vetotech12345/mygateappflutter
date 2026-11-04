import 'package:flutter/material.dart';

import '../../app/theme/app_spacing.dart';

enum AppButtonVariant { primary, tonal, outlined, text, destructive }

enum AppButtonSize { regular, large }

/// The only button used by screens. Supports loading and disabled states.
class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.size = AppButtonSize.regular,
    this.icon,
    this.isLoading = false,
    this.expand = true,
  });

  const AppButton.outlined({
    super.key,
    required this.label,
    required this.onPressed,
    this.size = AppButtonSize.regular,
    this.icon,
    this.isLoading = false,
    this.expand = true,
  }) : variant = AppButtonVariant.outlined;

  const AppButton.tonal({
    super.key,
    required this.label,
    required this.onPressed,
    this.size = AppButtonSize.regular,
    this.icon,
    this.isLoading = false,
    this.expand = true,
  }) : variant = AppButtonVariant.tonal;

  const AppButton.destructive({
    super.key,
    required this.label,
    required this.onPressed,
    this.size = AppButtonSize.regular,
    this.icon,
    this.isLoading = false,
    this.expand = true,
  }) : variant = AppButtonVariant.destructive;

  const AppButton.text({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.isLoading = false,
    this.expand = false,
  })  : variant = AppButtonVariant.text,
        size = AppButtonSize.regular;

  final String label;

  /// `null` disables the button.
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final AppButtonSize size;
  final IconData? icon;
  final bool isLoading;

  /// Stretch to the available width.
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final callback = isLoading ? null : onPressed;
    final height = size == AppButtonSize.large ? AppSizes.buttonHeightLarge : AppSizes.buttonHeight;

    ButtonStyle? style = ButtonStyle(
      minimumSize: WidgetStatePropertyAll(Size(expand ? double.infinity : 64, variant == AppButtonVariant.text ? AppSizes.minTouchTarget : height)),
    );
    if (variant == AppButtonVariant.destructive) {
      style = style.merge(FilledButton.styleFrom(
        backgroundColor: scheme.error,
        foregroundColor: scheme.onError,
      ));
    }

    final indicatorColor = switch (variant) {
      AppButtonVariant.primary => scheme.onPrimary,
      AppButtonVariant.destructive => scheme.onError,
      AppButtonVariant.tonal => scheme.onSecondaryContainer,
      _ => scheme.primary,
    };

    final child = AnimatedSwitcher(
      duration: AppDurations.fast,
      child: isLoading
          ? SizedBox.square(
              key: const ValueKey('loading'),
              dimension: AppSizes.iconSm,
              child: CircularProgressIndicator(strokeWidth: AppSizes.progressStroke, color: indicatorColor),
            )
          : Row(
              key: const ValueKey('label'),
              mainAxisSize: MainAxisSize.min,
              children: [
                if (icon != null) ...[
                  Icon(icon, size: AppSizes.iconSm),
                  const SizedBox(width: AppSpacing.sm),
                ],
                Flexible(child: Text(label, overflow: TextOverflow.ellipsis, textAlign: TextAlign.center)),
              ],
            ),
    );

    final button = switch (variant) {
      AppButtonVariant.primary || AppButtonVariant.destructive =>
        FilledButton(onPressed: callback, style: style, child: child),
      AppButtonVariant.tonal => FilledButton.tonal(onPressed: callback, style: style, child: child),
      AppButtonVariant.outlined => OutlinedButton(onPressed: callback, style: style, child: child),
      AppButtonVariant.text => TextButton(onPressed: callback, style: style, child: child),
    };

    return Semantics(button: true, enabled: callback != null, label: isLoading ? '$label, loading' : null, child: button);
  }
}
