import 'package:flutter/material.dart';

/// Type scale. Uses the platform font (Roboto / SF Pro) with tuned weights,
/// sizes and letter spacing so no font assets need to be bundled.
abstract final class AppTypography {
  static TextTheme textTheme(ColorScheme scheme) {
    final primaryText = scheme.onSurface;
    final secondaryText = scheme.onSurfaceVariant;

    TextStyle style(
      double size,
      FontWeight weight, {
      double height = 1.35,
      double letterSpacing = 0,
      Color? color,
    }) {
      return TextStyle(
        fontSize: size,
        fontWeight: weight,
        height: height,
        letterSpacing: letterSpacing,
        color: color ?? primaryText,
      );
    }

    return TextTheme(
      displayLarge: style(48, FontWeight.w700, height: 1.12, letterSpacing: -1),
      displayMedium: style(40, FontWeight.w700, height: 1.15, letterSpacing: -0.8),
      displaySmall: style(32, FontWeight.w700, height: 1.2, letterSpacing: -0.6),
      headlineLarge: style(28, FontWeight.w700, height: 1.25, letterSpacing: -0.5),
      headlineMedium: style(24, FontWeight.w700, height: 1.28, letterSpacing: -0.4),
      headlineSmall: style(21, FontWeight.w700, height: 1.3, letterSpacing: -0.3),
      titleLarge: style(19, FontWeight.w600, height: 1.32, letterSpacing: -0.2),
      titleMedium: style(16, FontWeight.w600, height: 1.38, letterSpacing: -0.1),
      titleSmall: style(14, FontWeight.w600, height: 1.4),
      bodyLarge: style(16, FontWeight.w400, height: 1.5),
      bodyMedium: style(14, FontWeight.w400, height: 1.48),
      bodySmall: style(12.5, FontWeight.w400, height: 1.42, color: secondaryText),
      labelLarge: style(14.5, FontWeight.w600, height: 1.3, letterSpacing: 0.1),
      labelMedium: style(12.5, FontWeight.w600, height: 1.3, letterSpacing: 0.2),
      labelSmall: style(11, FontWeight.w600, height: 1.3, letterSpacing: 0.4),
    );
  }
}
