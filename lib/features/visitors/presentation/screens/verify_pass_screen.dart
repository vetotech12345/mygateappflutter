import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../l10n/l10n.dart';
import '../../../../app/router/app_routes.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/code_input.dart';
import '../../../../core/widgets/inline_banner.dart';
import '../../../../core/widgets/layout.dart';
import '../../../../core/widgets/status_tone.dart';
import '../../application/visitor_providers.dart';
import '../../domain/visitor.dart';
import '../widgets/visitor_card.dart';
import '../widgets/visitor_decision_buttons.dart';

/// Guard checks a pre-approved visitor's invite code and records entry.
class VerifyPassScreen extends ConsumerStatefulWidget {
  const VerifyPassScreen({super.key});

  @override
  ConsumerState<VerifyPassScreen> createState() => _VerifyPassScreenState();
}

class _VerifyPassScreenState extends ConsumerState<VerifyPassScreen> {
  final _code = TextEditingController();
  bool _checking = false;
  String? _error;
  Visitor? _visitor;

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  Future<void> _verify([String? value]) async {
    final code = value ?? _code.text;
    if (code.length != 6) {
      setState(() => _error = context.l10n.verifyCodeError);
      return;
    }
    setState(() {
      _checking = true;
      _error = null;
      _visitor = null;
    });
    try {
      final visitor = await ref.read(visitorActionsProvider).verifyPassCode(code);
      if (mounted) setState(() => _visitor = visitor);
    } catch (error) {
      if (mounted) setState(() => _error = AppException.from(error).message);
    } finally {
      if (mounted) setState(() => _checking = false);
    }
  }

  void _reset() {
    _code.clear();
    setState(() {
      _visitor = null;
      _error = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final visitor = _visitor;
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.verifyInviteCode)),
      body: FormScaffoldBody(
        bottom: visitor == null
            ? AppButton(label: context.l10n.verifyCodeButton, size: AppButtonSize.large, isLoading: _checking, onPressed: _verify)
            : AppButton.outlined(label: context.l10n.verifyAnotherCode, size: AppButtonSize.large, onPressed: _reset),
        children: [
          Text(context.l10n.verifyCodeInstructions, style: Theme.of(context).textTheme.bodyLarge),
          Gaps.xl,
          CodeInput(
            controller: _code,
            semanticLabel: context.l10n.inviteCodeLabel,
            hasError: _error != null,
            enabled: !_checking,
            onCompleted: _verify,
            onChanged: (_) {
              if (_error != null || _visitor != null) {
                setState(() {
                  _error = null;
                  _visitor = null;
                });
              }
            },
          ),
          Gaps.lg,
          if (_error != null)
            InlineBanner(message: _error!, tone: StatusTone.danger, icon: Icons.error_outline_rounded, title: context.l10n.notValid),
          if (visitor != null) ...[
            InlineBanner(
              title: context.l10n.validInvite,
              message: context.l10n.validInviteMessage,
              tone: StatusTone.success,
              icon: Icons.verified_rounded,
            ),
            Gaps.lg,
            VisitorCard(
              visitor: visitor,
              onTap: () => context.push(AppRoutes.guardVisitor(visitor.id)),
              actions: MarkEntryButton(
                visitor: visitor,
                large: true,
                onDone: (updated) => setState(() => _visitor = updated.status == VisitorStatus.checkedIn ? null : updated),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
