import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/config/app_config.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/widgets/gradient_header.dart';
import '../../application/auth_providers.dart';

/// Brand splash shown while the stored session is checked. Navigation away
/// happens through the router redirect once the auth state is known.
class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  @override
  void initState() {
    super.initState();
    final minimum = ref.read(appConfigProvider).splashMinDuration;
    Future.microtask(() => ref.read(authControllerProvider.notifier).restoreSession(minimumDuration: minimum));
  }

  @override
  Widget build(BuildContext context) {
    final semantic = context.semanticColors;
    final textTheme = Theme.of(context).textTheme;
    return Scaffold(
      body: DecoratedBox(
        decoration: BoxDecoration(gradient: semantic.heroGradient),
        child: SafeArea(
          child: Column(
            children: [
              const Spacer(flex: 3),
              const BrandMark(size: AppSizes.avatarXl + 16),
              const SizedBox(height: AppSpacing.xl),
              Text(AppConstants.appName, style: textTheme.displaySmall?.copyWith(color: semantic.onHero)),
              const SizedBox(height: AppSpacing.sm),
              Text(AppConstants.appTagline, style: textTheme.bodyLarge?.copyWith(color: semantic.onHeroMuted)),
              const Spacer(flex: 3),
              SizedBox.square(
                dimension: AppSizes.iconMd,
                child: CircularProgressIndicator(strokeWidth: AppSizes.progressStroke, color: semantic.onHero),
              ),
              const SizedBox(height: AppSpacing.huge),
            ],
          ),
        ),
      ),
    );
  }
}
