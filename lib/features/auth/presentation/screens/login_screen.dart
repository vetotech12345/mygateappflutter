import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/gradient_header.dart';
import '../../../../core/widgets/inline_banner.dart';
import '../../../../core/widgets/layout.dart';
import '../../../../core/widgets/status_tone.dart';
import '../../application/auth_controller.dart';
import '../../application/auth_providers.dart';
import '../widgets/demo_accounts_card.dart';

/// Landing screen for signed-out users.
class LoginScreen extends ConsumerWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final semantic = context.semanticColors;
    final auth = ref.watch(authControllerProvider);
    final message = auth is AuthUnauthenticated ? auth.message : null;

    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            GradientHeader(
              padding: const EdgeInsets.fromLTRB(AppSpacing.xl, AppSpacing.xxxl, AppSpacing.xl, AppSpacing.xxxl),
              child: ContentContainer(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const BrandMark(size: AppSizes.avatarLg),
                    const SizedBox(height: AppSpacing.xl),
                    Text(AppConstants.appName, style: theme.textTheme.displaySmall?.copyWith(color: semantic.onHero)),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      'Gate approvals, deliveries, daily help and society updates — all in one app.',
                      style: theme.textTheme.bodyLarge?.copyWith(color: semantic.onHeroMuted),
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    const Wrap(
                      spacing: AppSpacing.sm,
                      runSpacing: AppSpacing.sm,
                      children: [
                        HeroPill(label: 'Residents', icon: Icons.home_outlined),
                        HeroPill(label: 'Security staff', icon: Icons.shield_outlined),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            ContentContainer(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.xl),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (message != null) ...[
                      InlineBanner(message: message, tone: StatusTone.warning, icon: Icons.info_outline_rounded),
                      Gaps.xl,
                    ],
                    Text('Welcome', style: theme.textTheme.headlineSmall),
                    Gaps.xs,
                    Text(
                      'Sign in with the mobile number registered with your society.',
                      style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                    ),
                    Gaps.xl,
                    AppButton(
                      key: const ValueKey('continue-with-mobile'),
                      label: 'Continue with mobile number',
                      icon: Icons.phone_iphone_rounded,
                      onPressed: () => context.push(AppRoutes.loginMobile),
                    ),
                    Gaps.lg,
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(Icons.verified_user_outlined, size: AppSizes.iconSm, color: theme.colorScheme.onSurfaceVariant),
                        Gaps.hSm,
                        Expanded(
                          child: Text(
                            'Residents and security staff use the same app. Your access and role are set up by your society office.',
                            style: theme.textTheme.bodySmall,
                          ),
                        ),
                      ],
                    ),
                    Gaps.xxl,
                    DemoAccountsCard(
                      onSelected: (mobile) => context.push(
                        Uri(path: AppRoutes.loginMobile, queryParameters: {'mobile': mobile}).toString(),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
