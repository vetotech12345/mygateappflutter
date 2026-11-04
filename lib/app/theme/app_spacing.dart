import 'package:flutter/widgets.dart';

/// Spacing scale (4pt grid). Use these instead of literal numbers.
abstract final class AppSpacing {
  static const double xxs = 2;
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 20;
  static const double xxl = 24;
  static const double xxxl = 32;
  static const double huge = 48;

  /// Horizontal gutter used by every screen.
  static const double screen = lg;

  static const EdgeInsets screenPadding = EdgeInsets.all(screen);
  static const EdgeInsets screenHorizontal = EdgeInsets.symmetric(horizontal: screen);
  static const EdgeInsets cardPadding = EdgeInsets.all(lg);
  static const EdgeInsets cardPaddingCompact = EdgeInsets.all(md);

  /// Bottom padding for scrollable content that sits above a FAB.
  static const double fabClearance = 96;
}

/// Corner radius scale.
abstract final class AppRadius {
  static const double xs = 6;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 20;
  static const double xxl = 28;
  static const double pill = 999;

  static const BorderRadius smAll = BorderRadius.all(Radius.circular(sm));
  static const BorderRadius mdAll = BorderRadius.all(Radius.circular(md));
  static const BorderRadius lgAll = BorderRadius.all(Radius.circular(lg));
  static const BorderRadius xlAll = BorderRadius.all(Radius.circular(xl));
  static const BorderRadius xxlAll = BorderRadius.all(Radius.circular(xxl));
  static const BorderRadius pillAll = BorderRadius.all(Radius.circular(pill));
}

/// Component sizes and touch targets.
abstract final class AppSizes {
  static const double minTouchTarget = 48;
  static const double buttonHeight = 52;
  static const double buttonHeightLarge = 60;
  static const double inputHeight = 52;

  static const double iconXs = 14;
  static const double iconSm = 18;
  static const double iconMd = 22;
  static const double iconLg = 28;
  static const double iconXl = 36;
  static const double iconHero = 56;

  static const double avatarSm = 36;
  static const double avatarMd = 44;
  static const double avatarLg = 64;
  static const double avatarXl = 88;

  static const double quickActionIcon = 48;
  static const double statTileMinWidth = 150;
  static const double statTileMinWidthCompact = 105;
  static const double guardActionHeight = 116;
  static const double statusDot = 8;
  static const double timelineDot = 12;
  static const double otpBox = 52;
  static const double divider = 1;
  static const double hairline = 0.8;
  static const double progressStroke = 2.5;
  static const double borderEmphasis = 1.5;
  static const double imagePreview = 96;

  static const double illustrationHeight = 260;
  static const double illustrationHalo = 220;
  static const double illustrationTile = 128;
  static const double illustrationInset = 24;

  /// Content is centered and capped on tablets / landscape.
  static const double maxContentWidth = 640;
}

/// Durations for motion.
abstract final class AppDurations {
  static const Duration fast = Duration(milliseconds: 150);
  static const Duration medium = Duration(milliseconds: 250);
  static const Duration slow = Duration(milliseconds: 400);
}
