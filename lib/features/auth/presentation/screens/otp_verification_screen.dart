import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../l10n/l10n.dart';
import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/config/app_config.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/inline_banner.dart';
import '../../../../core/widgets/layout.dart';
import '../../../../core/widgets/status_tone.dart';
import '../../../../mock/mock_backend.dart';
import '../../application/login_flow_controller.dart';
import '../../../../core/widgets/code_input.dart';
import '../widgets/auth_step_header.dart';

class OtpVerificationScreen extends ConsumerStatefulWidget {
  const OtpVerificationScreen({super.key});

  @override
  ConsumerState<OtpVerificationScreen> createState() => _OtpVerificationScreenState();
}

class _OtpVerificationScreenState extends ConsumerState<OtpVerificationScreen> {
  final _otp = TextEditingController();
  Timer? _ticker;
  bool _verifying = false;
  bool _resending = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _otp.dispose();
    super.dispose();
  }

  Duration get _resendIn {
    final at = ref.read(loginFlowProvider).resendAvailableAt;
    if (at == null) return Duration.zero;
    final left = at.difference(DateTime.now());
    return left.isNegative ? Duration.zero : left;
  }

  Future<void> _verify([String? value]) async {
    final code = value ?? _otp.text;
    final validation = Validators.otp(code);
    if (validation != null) {
      setState(() => _error = validation);
      return;
    }
    if (_verifying) return;
    setState(() {
      _verifying = true;
      _error = null;
    });
    try {
      await ref.read(loginFlowProvider.notifier).verifyOtp(code);
      if (mounted) context.go(AppRoutes.authLoading);
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error = AppException.from(error).message;
        _otp.clear();
      });
    } finally {
      if (mounted) setState(() => _verifying = false);
    }
  }

  Future<void> _resend(String mobile) async {
    setState(() {
      _resending = true;
      _error = null;
    });
    try {
      await ref.read(loginFlowProvider.notifier).requestOtp(mobile);
      _otp.clear();
      if (mounted) context.showMessage(context.l10n.codeResentTo(Formatters.maskedMobile(mobile)));
    } catch (error) {
      if (mounted) setState(() => _error = AppException.from(error).message);
    } finally {
      if (mounted) setState(() => _resending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final challenge = ref.watch(loginFlowProvider).challenge;
    final isMock = ref.watch(appConfigProvider).useMockData;

    if (challenge == null) {
      return Scaffold(
        appBar: AppBar(),
        body: EmptyState(
          icon: Icons.timer_off_outlined,
          title: context.l10n.codeExpired,
          message: context.l10n.codeExpiredMessage,
          actionLabel: context.l10n.enterMobileNumber,
          onAction: () => context.go(AppRoutes.loginMobile),
        ),
      );
    }

    final resendIn = _resendIn;
    final seconds = resendIn.inSeconds.toString().padLeft(2, '0');

    return Scaffold(
      appBar: AppBar(),
      body: FormScaffoldBody(
        bottom: AppButton(
          key: const ValueKey('verify-otp'),
          label: context.l10n.verifyAndContinue,
          isLoading: _verifying,
          onPressed: () => _verify(),
        ),
        children: [
          AuthStepHeader(
            icon: Icons.sms_outlined,
            title: context.l10n.verifyYourNumber,
            subtitle: context.l10n.otpSentTo(AppConstants.otpLength, Formatters.maskedMobile(challenge.mobile)),
            trailing: Padding(
              padding: const EdgeInsets.only(top: AppSpacing.xs),
              child: AppButton.text(label: context.l10n.changeNumber, onPressed: () => context.pop()),
            ),
          ),
          Gaps.xl,
          CodeInput(
            controller: _otp,
            hasError: _error != null,
            enabled: !_verifying,
            onChanged: (_) {
              if (_error != null) setState(() => _error = null);
            },
            onCompleted: _verify,
          ),
          if (_error != null) ...[
            Gaps.md,
            Text(_error!, key: const ValueKey('otp-error'), style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.error)),
          ],
          Gaps.lg,
          Wrap(
            spacing: AppSpacing.sm,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(context.l10n.didntGetCode, style: theme.textTheme.bodyMedium),
              if (resendIn > Duration.zero)
                Text(context.l10n.resendIn(seconds), style: theme.textTheme.labelLarge?.copyWith(color: theme.colorScheme.onSurfaceVariant))
              else
                AppButton.text(
                  label: context.l10n.resendCode,
                  isLoading: _resending,
                  onPressed: () => _resend(challenge.mobile),
                ),
            ],
          ),
          if (isMock) ...[
            Gaps.xl,
            const InlineBanner(
              title: 'Development mode',
              message: 'Mock authentication is active. Use ${MockBackend.demoOtp} for every demo account.',
              tone: StatusTone.highlight,
              icon: Icons.science_outlined,
            ),
          ],
        ],
      ),
    );
  }
}
