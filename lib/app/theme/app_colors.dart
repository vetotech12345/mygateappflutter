import 'package:flutter/material.dart';

/// Raw brand and neutral palette. Screens and widgets must not read these
/// directly: use `Theme.of(context).colorScheme` or [AppSemanticColors]
/// instead so light and dark themes both render correctly.
abstract final class AppColors {
  // Brand
  static const primary = Color(0xFF2563EB);
  static const primaryDark = Color(0xFF1D4ED8);
  static const primaryLight = Color(0xFF60A5FA);
  static const navy = Color(0xFF0F172A);
  static const accent = Color(0xFF06B6D4);
  static const accentLight = Color(0xFF22D3EE);
  static const background = Color(0xFFF8FAFC);

  // Semantic
  static const success = Color(0xFF16A34A);
  static const successLight = Color(0xFF4ADE80);
  static const warning = Color(0xFFF59E0B);
  static const warningLight = Color(0xFFFBBF24);
  static const error = Color(0xFFDC2626);
  static const errorLight = Color(0xFFF87171);
  static const info = Color(0xFF0891B2);

  // Slate neutrals
  static const white = Color(0xFFFFFFFF);
  static const slate50 = Color(0xFFF8FAFC);
  static const slate100 = Color(0xFFF1F5F9);
  static const slate150 = Color(0xFFEAEFF5);
  static const slate200 = Color(0xFFE2E8F0);
  static const slate300 = Color(0xFFCBD5E1);
  static const slate400 = Color(0xFF94A3B8);
  static const slate500 = Color(0xFF64748B);
  static const slate600 = Color(0xFF475569);
  static const slate700 = Color(0xFF334155);
  static const slate800 = Color(0xFF1E293B);
  static const slate900 = Color(0xFF0F172A);

  // Dark surfaces
  static const darkBackground = Color(0xFF0B1120);
  static const darkSurface = Color(0xFF111A2E);
  static const darkSurfaceLow = Color(0xFF131D33);
  static const darkSurfaceMid = Color(0xFF18233B);
  static const darkSurfaceHigh = Color(0xFF1E2A44);
  static const darkSurfaceHighest = Color(0xFF26334F);
  static const darkOutline = Color(0xFF334155);
  static const darkOutlineVariant = Color(0xFF1F2A40);

  // Tinted containers
  static const blue50 = Color(0xFFEFF6FF);
  static const blue100 = Color(0xFFDBEAFE);
  static const blue900 = Color(0xFF1E3A8A);
  static const cyan100 = Color(0xFFCFFAFE);
  static const cyan900 = Color(0xFF164E63);
  static const green100 = Color(0xFFDCFCE7);
  static const green900 = Color(0xFF14532D);
  static const amber100 = Color(0xFFFEF3C7);
  static const amber900 = Color(0xFF78350F);
  static const red100 = Color(0xFFFEE2E2);
  static const red900 = Color(0xFF7F1D1D);
  static const violet = Color(0xFF7C3AED);
  static const violetLight = Color(0xFFA78BFA);
  static const violet100 = Color(0xFFEDE9FE);
  static const violet900 = Color(0xFF4C1D95);
}

/// Colors that Material's [ColorScheme] has no slot for (success, warning,
/// info, neutral tones and the dashboard hero gradient).
@immutable
class AppSemanticColors extends ThemeExtension<AppSemanticColors> {
  const AppSemanticColors({
    required this.success,
    required this.onSuccess,
    required this.successContainer,
    required this.onSuccessContainer,
    required this.warning,
    required this.onWarning,
    required this.warningContainer,
    required this.onWarningContainer,
    required this.info,
    required this.infoContainer,
    required this.onInfoContainer,
    required this.neutral,
    required this.neutralContainer,
    required this.onNeutralContainer,
    required this.highlight,
    required this.highlightContainer,
    required this.onHighlightContainer,
    required this.heroGradient,
    required this.onHero,
    required this.onHeroMuted,
    required this.shadow,
  });

  final Color success;
  final Color onSuccess;
  final Color successContainer;
  final Color onSuccessContainer;
  final Color warning;
  final Color onWarning;
  final Color warningContainer;
  final Color onWarningContainer;
  final Color info;
  final Color infoContainer;
  final Color onInfoContainer;
  final Color neutral;
  final Color neutralContainer;
  final Color onNeutralContainer;
  final Color highlight;
  final Color highlightContainer;
  final Color onHighlightContainer;
  final Gradient heroGradient;
  final Color onHero;
  final Color onHeroMuted;
  final Color shadow;

  static const light = AppSemanticColors(
    success: AppColors.success,
    onSuccess: AppColors.white,
    successContainer: AppColors.green100,
    onSuccessContainer: AppColors.green900,
    warning: AppColors.warning,
    onWarning: AppColors.navy,
    warningContainer: AppColors.amber100,
    onWarningContainer: AppColors.amber900,
    info: AppColors.info,
    infoContainer: AppColors.cyan100,
    onInfoContainer: AppColors.cyan900,
    neutral: AppColors.slate500,
    neutralContainer: AppColors.slate100,
    onNeutralContainer: AppColors.slate700,
    highlight: AppColors.violet,
    highlightContainer: AppColors.violet100,
    onHighlightContainer: AppColors.violet900,
    heroGradient: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xFF1E40AF), AppColors.primary, Color(0xFF0891B2)],
      stops: [0, 0.55, 1],
    ),
    onHero: AppColors.white,
    onHeroMuted: Color(0xCCFFFFFF),
    shadow: Color(0x140F172A),
  );

  static const dark = AppSemanticColors(
    success: AppColors.successLight,
    onSuccess: AppColors.green900,
    successContainer: Color(0xFF123524),
    onSuccessContainer: AppColors.green100,
    warning: AppColors.warningLight,
    onWarning: AppColors.amber900,
    warningContainer: Color(0xFF3B2A0B),
    onWarningContainer: AppColors.amber100,
    info: AppColors.accentLight,
    infoContainer: Color(0xFF0E3440),
    onInfoContainer: AppColors.cyan100,
    neutral: AppColors.slate400,
    neutralContainer: AppColors.darkSurfaceHigh,
    onNeutralContainer: AppColors.slate300,
    highlight: AppColors.violetLight,
    highlightContainer: Color(0xFF2E1B5C),
    onHighlightContainer: AppColors.violet100,
    heroGradient: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xFF172554), Color(0xFF1E3A8A), Color(0xFF155E75)],
      stops: [0, 0.6, 1],
    ),
    onHero: AppColors.white,
    onHeroMuted: Color(0xB3FFFFFF),
    shadow: Color(0x66000000),
  );

  @override
  AppSemanticColors copyWith({
    Color? success,
    Color? onSuccess,
    Color? successContainer,
    Color? onSuccessContainer,
    Color? warning,
    Color? onWarning,
    Color? warningContainer,
    Color? onWarningContainer,
    Color? info,
    Color? infoContainer,
    Color? onInfoContainer,
    Color? neutral,
    Color? neutralContainer,
    Color? onNeutralContainer,
    Color? highlight,
    Color? highlightContainer,
    Color? onHighlightContainer,
    Gradient? heroGradient,
    Color? onHero,
    Color? onHeroMuted,
    Color? shadow,
  }) {
    return AppSemanticColors(
      success: success ?? this.success,
      onSuccess: onSuccess ?? this.onSuccess,
      successContainer: successContainer ?? this.successContainer,
      onSuccessContainer: onSuccessContainer ?? this.onSuccessContainer,
      warning: warning ?? this.warning,
      onWarning: onWarning ?? this.onWarning,
      warningContainer: warningContainer ?? this.warningContainer,
      onWarningContainer: onWarningContainer ?? this.onWarningContainer,
      info: info ?? this.info,
      infoContainer: infoContainer ?? this.infoContainer,
      onInfoContainer: onInfoContainer ?? this.onInfoContainer,
      neutral: neutral ?? this.neutral,
      neutralContainer: neutralContainer ?? this.neutralContainer,
      onNeutralContainer: onNeutralContainer ?? this.onNeutralContainer,
      highlight: highlight ?? this.highlight,
      highlightContainer: highlightContainer ?? this.highlightContainer,
      onHighlightContainer: onHighlightContainer ?? this.onHighlightContainer,
      heroGradient: heroGradient ?? this.heroGradient,
      onHero: onHero ?? this.onHero,
      onHeroMuted: onHeroMuted ?? this.onHeroMuted,
      shadow: shadow ?? this.shadow,
    );
  }

  @override
  AppSemanticColors lerp(ThemeExtension<AppSemanticColors>? other, double t) {
    if (other is! AppSemanticColors) return this;
    return AppSemanticColors(
      success: Color.lerp(success, other.success, t)!,
      onSuccess: Color.lerp(onSuccess, other.onSuccess, t)!,
      successContainer: Color.lerp(successContainer, other.successContainer, t)!,
      onSuccessContainer: Color.lerp(onSuccessContainer, other.onSuccessContainer, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      onWarning: Color.lerp(onWarning, other.onWarning, t)!,
      warningContainer: Color.lerp(warningContainer, other.warningContainer, t)!,
      onWarningContainer: Color.lerp(onWarningContainer, other.onWarningContainer, t)!,
      info: Color.lerp(info, other.info, t)!,
      infoContainer: Color.lerp(infoContainer, other.infoContainer, t)!,
      onInfoContainer: Color.lerp(onInfoContainer, other.onInfoContainer, t)!,
      neutral: Color.lerp(neutral, other.neutral, t)!,
      neutralContainer: Color.lerp(neutralContainer, other.neutralContainer, t)!,
      onNeutralContainer: Color.lerp(onNeutralContainer, other.onNeutralContainer, t)!,
      highlight: Color.lerp(highlight, other.highlight, t)!,
      highlightContainer: Color.lerp(highlightContainer, other.highlightContainer, t)!,
      onHighlightContainer: Color.lerp(onHighlightContainer, other.onHighlightContainer, t)!,
      heroGradient: Gradient.lerp(heroGradient, other.heroGradient, t)!,
      onHero: Color.lerp(onHero, other.onHero, t)!,
      onHeroMuted: Color.lerp(onHeroMuted, other.onHeroMuted, t)!,
      shadow: Color.lerp(shadow, other.shadow, t)!,
    );
  }
}

extension AppThemeContext on BuildContext {
  ThemeData get theme => Theme.of(this);
  ColorScheme get colors => Theme.of(this).colorScheme;
  TextTheme get textStyles => Theme.of(this).textTheme;
  AppSemanticColors get semanticColors =>
      Theme.of(this).extension<AppSemanticColors>() ?? AppSemanticColors.light;
}
