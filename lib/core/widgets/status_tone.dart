import 'package:flutter/material.dart';

import '../../app/theme/app_colors.dart';

/// Semantic color role for statuses, badges and icons.
enum StatusTone { success, warning, danger, info, neutral, primary, highlight }

@immutable
class ToneColors {
  const ToneColors({required this.foreground, required this.background, required this.solid});

  /// Text / icon color on top of [background].
  final Color foreground;

  /// Soft tinted container.
  final Color background;

  /// Strong color for dots, borders and icons on neutral surfaces.
  final Color solid;
}

extension StatusToneColors on StatusTone {
  ToneColors resolve(BuildContext context) {
    final scheme = context.colors;
    final semantic = context.semanticColors;
    return switch (this) {
      StatusTone.success => ToneColors(
          foreground: semantic.onSuccessContainer,
          background: semantic.successContainer,
          solid: semantic.success,
        ),
      StatusTone.warning => ToneColors(
          foreground: semantic.onWarningContainer,
          background: semantic.warningContainer,
          solid: semantic.warning,
        ),
      StatusTone.danger => ToneColors(
          foreground: scheme.onErrorContainer,
          background: scheme.errorContainer,
          solid: scheme.error,
        ),
      StatusTone.info => ToneColors(
          foreground: semantic.onInfoContainer,
          background: semantic.infoContainer,
          solid: semantic.info,
        ),
      StatusTone.neutral => ToneColors(
          foreground: semantic.onNeutralContainer,
          background: semantic.neutralContainer,
          solid: semantic.neutral,
        ),
      StatusTone.primary => ToneColors(
          foreground: scheme.onPrimaryContainer,
          background: scheme.primaryContainer,
          solid: scheme.primary,
        ),
      StatusTone.highlight => ToneColors(
          foreground: semantic.onHighlightContainer,
          background: semantic.highlightContainer,
          solid: semantic.highlight,
        ),
    };
  }
}
