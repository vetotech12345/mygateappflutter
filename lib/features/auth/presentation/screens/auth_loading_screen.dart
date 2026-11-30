import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../l10n/l10n.dart';
import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/gradient_header.dart';
import '../../../../core/widgets/layout.dart';
import '../../application/auth_providers.dart';
import '../../application/login_flow_controller.dart';

/// Shown after OTP verification while the profile and role are loaded from
/// the backend. The router moves on to the right dashboard automatically.
class AuthLoadingScreen extends ConsumerStatefulWidget {
  const AuthLoadingScreen({super.key});

  @override
  ConsumerState<AuthLoadingScreen> createState() => _AuthLoadingScreenState();
}

class _AuthLoadingScreenState extends ConsumerState<AuthLoadingScreen> {
  AppException? _error;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    Future.microtask(_signIn);
  }

  Future<void> _signIn() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      await ref.read(authControllerProvider.notifier).completeSignIn();
      ref.read(loginFlowProvider.notifier).reset();
    } catch (error) {
      if (mounted) setState(() => _error = AppException.from(error));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _backToLogin() async {
    await ref.read(authRepositoryProvider).clearLocalSession();
    ref.read(loginFlowProvider.notifier).reset();
    if (mounted) context.go(AppRoutes.login);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final semantic = context.semanticColors;
    final error = _error;
    final canRetry = error is NetworkException || error is RequestTimeoutException || error is ServerException;

    return Scaffold(
      body: DecoratedBox(
        decoration: BoxDecoration(gradient: semantic.heroGradient),
        child: SafeArea(
          child: ContentContainer(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.xxl),
              child: Column(
                children: [
                  const Spacer(),
                  const BrandMark(),
                  Gaps.xxl,
                  if (error == null) ...[
                    Text(context.l10n.settingUp, style: theme.textTheme.headlineSmall?.copyWith(color: semantic.onHero)),
                    Gaps.sm,
                    Text(
                      context.l10n.verifyingAccount,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyMedium?.copyWith(color: semantic.onHeroMuted),
                    ),
                    Gaps.xxl,
                    if (_loading)
                      SizedBox.square(
                        dimension: AppSizes.iconLg,
                        child: CircularProgressIndicator(strokeWidth: AppSizes.progressStroke, color: semantic.onHero),
                      ),
                  ] else ...[
                    Icon(Icons.error_outline_rounded, size: AppSizes.iconXl, color: semantic.onHero),
                    Gaps.md,
                    Text(context.l10n.couldNotSignIn, style: theme.textTheme.headlineSmall?.copyWith(color: semantic.onHero)),
                    Gaps.sm,
                    Text(
                      error.message,
                      key: const ValueKey('auth-loading-error'),
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyMedium?.copyWith(color: semantic.onHeroMuted),
                    ),
                  ],
                  const Spacer(),
                  if (error != null) ...[
                    if (canRetry) ...[
                      AppButton.tonal(label: context.l10n.tryAgain, onPressed: _signIn),
                      Gaps.md,
                    ],
                    AppButton.outlined(label: context.l10n.backToLogin, onPressed: _backToLogin),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
