import 'package:flutter/material.dart';

import '../../app/theme/app_spacing.dart';

/// Centers content and caps its width on tablets / landscape.
class ContentContainer extends StatelessWidget {
  const ContentContainer({super.key, required this.child, this.maxWidth = AppSizes.maxContentWidth});

  final Widget child;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    // heightFactor keeps the box as tall as its child, so this also works in
    // slots with loose height constraints (e.g. Scaffold.bottomNavigationBar).
    return Align(
      alignment: Alignment.topCenter,
      heightFactor: 1,
      child: ConstrainedBox(constraints: BoxConstraints(maxWidth: maxWidth), child: child),
    );
  }
}

/// Scrollable form body with a pinned bottom action area.
class FormScaffoldBody extends StatelessWidget {
  const FormScaffoldBody({super.key, required this.children, required this.bottom});

  final List<Widget> children;
  final Widget bottom;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Column(
      children: [
        Expanded(
          child: ContentContainer(
            child: ListView(
              padding: AppSpacing.screenPadding,
              children: children,
            ),
          ),
        ),
        DecoratedBox(
          decoration: BoxDecoration(
            color: scheme.surfaceContainerLowest,
            border: Border(top: BorderSide(color: scheme.outlineVariant)),
          ),
          child: SafeArea(
            top: false,
            child: ContentContainer(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.lg, AppSpacing.md),
                child: bottom,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Vertical gap helpers to keep spacing consistent in forms.
abstract final class Gaps {
  static const xs = SizedBox(height: AppSpacing.xs);
  static const sm = SizedBox(height: AppSpacing.sm);
  static const md = SizedBox(height: AppSpacing.md);
  static const lg = SizedBox(height: AppSpacing.lg);
  static const xl = SizedBox(height: AppSpacing.xl);
  static const xxl = SizedBox(height: AppSpacing.xxl);
  static const xxxl = SizedBox(height: AppSpacing.xxxl);
  static const hSm = SizedBox(width: AppSpacing.sm);
  static const hMd = SizedBox(width: AppSpacing.md);
  static const hLg = SizedBox(width: AppSpacing.lg);
}
