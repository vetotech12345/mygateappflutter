import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/storage/storage_providers.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/layout.dart';
import '../../application/login_flow_controller.dart';
import '../widgets/auth_step_header.dart';

class MobileEntryScreen extends ConsumerStatefulWidget {
  const MobileEntryScreen({super.key, this.initialMobile});

  final String? initialMobile;

  @override
  ConsumerState<MobileEntryScreen> createState() => _MobileEntryScreenState();
}

class _MobileEntryScreenState extends ConsumerState<MobileEntryScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _mobile;
  bool _submitting = false;
  String? _serverError;

  @override
  void initState() {
    super.initState();
    _mobile = TextEditingController(text: widget.initialMobile ?? ref.read(appPreferencesProvider).lastMobile ?? '');
  }

  @override
  void dispose() {
    _mobile.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() => _serverError = null);
    if (!(_formKey.currentState?.validate() ?? false)) return;
    FocusScope.of(context).unfocus();
    setState(() => _submitting = true);
    try {
      await ref.read(loginFlowProvider.notifier).requestOtp(Validators.normalizeMobile(_mobile.text));
      if (mounted) unawaited(context.push(AppRoutes.loginOtp));
    } catch (error) {
      setState(() => _serverError = AppException.from(error).message);
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: FormScaffoldBody(
        bottom: AppButton(
          key: const ValueKey('send-otp'),
          label: 'Send verification code',
          isLoading: _submitting,
          onPressed: _submit,
        ),
        children: [
          const AuthStepHeader(
            icon: Icons.phone_iphone_rounded,
            title: 'Enter your mobile number',
            subtitle: "We'll send a 6-digit code to verify it's you.",
          ),
          Gaps.xxl,
          Form(
            key: _formKey,
            child: AppTextField(
              fieldKey: const ValueKey('mobile-field'),
              label: 'Mobile number',
              hint: '98765 43210',
              controller: _mobile,
              prefixText: '${AppConstants.countryCode}  ',
              keyboardType: TextInputType.phone,
              textInputAction: TextInputAction.done,
              autofocus: widget.initialMobile == null,
              autofillHints: const [AutofillHints.telephoneNumberNational],
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(AppConstants.mobileLength),
              ],
              validator: Validators.mobile,
              errorText: _serverError,
              onChanged: (_) {
                if (_serverError != null) setState(() => _serverError = null);
              },
              onSubmitted: (_) => _submit(),
            ),
          ),
          Gaps.md,
          Text(
            'Use the number your society office has on record. Standard SMS charges may apply.',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}
