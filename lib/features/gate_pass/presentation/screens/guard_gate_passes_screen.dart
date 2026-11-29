import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../l10n/l10n.dart';
import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/config/app_config.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/code_input.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/layout.dart';
import '../../../../core/widgets/section_header.dart';
import '../../application/gate_pass_providers.dart';
import '../../domain/gate_pass.dart';
import '../gate_pass_ui.dart';

/// Security checks items leaving the society: by the code the carrier shows,
/// or from today's list. Refreshes itself while open.
class GuardGatePassesScreen extends ConsumerStatefulWidget {
  const GuardGatePassesScreen({super.key});

  @override
  ConsumerState<GuardGatePassesScreen> createState() => _GuardGatePassesScreenState();
}

class _GuardGatePassesScreenState extends ConsumerState<GuardGatePassesScreen> {
  final _code = TextEditingController();
  Timer? _poller;
  bool _checking = false;
  String? _codeError;

  @override
  void initState() {
    super.initState();
    _poller = Timer.periodic(ref.read(appConfigProvider).approvalPollInterval * 2, (_) {
      if (!mounted) return;
      ref.invalidate(currentGatePassesProvider);
      setState(() {});
    });
  }

  @override
  void dispose() {
    _poller?.cancel();
    _code.dispose();
    super.dispose();
  }

  Future<void> _check([String? value]) async {
    final code = (value ?? _code.text).trim();
    if (code.length != 6) {
      setState(() => _codeError = context.l10n.gatePassCodeError);
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() {
      _checking = true;
      _codeError = null;
    });
    try {
      final pass = await ref.read(gatePassActionsProvider).findByCode(code);
      if (!mounted) return;
      _code.clear();
      await context.push(AppRoutes.guardGatePass(pass.id));
    } catch (error) {
      if (mounted) setState(() => _codeError = AppException.from(error).message);
    } finally {
      if (mounted) setState(() => _checking = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final passes = ref.watch(currentGatePassesProvider).value ?? const <GatePass>[];
    final now = DateTime.now();
    final validNow = passes.where((p) => p.canExitAt(now)).toList();
    final later = passes.where((p) => p.startsLaterThan(now)).toList();

    Widget section(String title, List<GatePass> items) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SectionHeader(title: title, subtitle: '${items.length}'),
            for (final pass in items) ...[
              GatePassCard(
                pass: pass,
                now: now,
                showFlat: true,
                onTap: () => context.push(AppRoutes.guardGatePass(pass.id)),
              ),
              Gaps.md,
            ],
            Gaps.md,
          ],
        );

    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.gatePassTitle)),
      body: RefreshIndicator(
        onRefresh: () => ref.refresh(currentGatePassesProvider.future),
        child: ContentContainer(
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: AppSpacing.screenPadding,
            children: [
              Text(context.l10n.gatePassInstructions, style: theme.textTheme.bodyLarge),
              Gaps.lg,
              CodeInput(
                controller: _code,
                autofocus: false,
                hasError: _codeError != null,
                semanticLabel: context.l10n.gatePassCodeLabel,
                onChanged: (_) {
                  if (_codeError != null) setState(() => _codeError = null);
                },
                onCompleted: _check,
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (_codeError != null) ...[
                    Gaps.sm,
                    Text(_codeError!, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.error)),
                  ],
                  Gaps.md,
                  AppButton(
                    key: const ValueKey('check-gate-code'),
                    label: context.l10n.checkCode,
                    icon: Icons.search_rounded,
                    isLoading: _checking,
                    onPressed: _check,
                  ),
                ],
              ),
              Gaps.xl,
              if (validNow.isEmpty && later.isEmpty)
                EmptyState(
                  compact: true,
                  icon: Icons.inventory_2_outlined,
                  title: context.l10n.noGatePassesToday,
                  message: context.l10n.noGatePassWarning,
                )
              else ...[
                if (validNow.isNotEmpty) section(context.l10n.sectionValidNow, validNow),
                if (later.isNotEmpty) section(context.l10n.sectionLater, later),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
