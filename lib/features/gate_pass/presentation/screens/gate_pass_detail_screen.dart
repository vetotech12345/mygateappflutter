import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../l10n/l10n.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/config/app_config.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/utils/launchers.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../core/widgets/async_value_view.dart';
import '../../../../core/widgets/bottom_action_bar.dart';
import '../../../../core/widgets/dialogs.dart';
import '../../../../core/widgets/info_row.dart';
import '../../../../core/widgets/inline_banner.dart';
import '../../../../core/widgets/layout.dart';
import '../../../../core/widgets/section_header.dart';
import '../../../../core/widgets/status_chip.dart';
import '../../../../core/widgets/status_tone.dart';
import '../../../../core/widgets/timeline_list.dart';
import '../../../auth/application/auth_providers.dart';
import '../../../auth/domain/app_user.dart';
import '../../application/gate_pass_providers.dart';
import '../../domain/gate_pass.dart';
import '../gate_pass_ui.dart';

/// One gate pass. Residents see the code to share and can cancel an unused
/// pass; security checks the items and lets them out or stops them.
class GatePassDetailScreen extends ConsumerStatefulWidget {
  const GatePassDetailScreen({super.key, required this.passId});

  final String passId;

  @override
  ConsumerState<GatePassDetailScreen> createState() => _GatePassDetailScreenState();
}

class _GatePassDetailScreenState extends ConsumerState<GatePassDetailScreen> {
  Timer? _poller;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _poller = Timer.periodic(ref.read(appConfigProvider).approvalPollInterval, (_) {
      if (!mounted) return;
      final pass = ref.read(gatePassDetailProvider(widget.passId)).value;
      if (pass?.isCurrent ?? true) ref.invalidate(gatePassDetailProvider(widget.passId));
      setState(() {}); // the phase depends on the time
    });
  }

  @override
  void dispose() {
    _poller?.cancel();
    super.dispose();
  }

  Future<void> _run(Future<GatePass> Function(GatePassActions actions) action, String done) async {
    setState(() => _busy = true);
    try {
      await action(ref.read(gatePassActionsProvider));
      if (mounted) context.showMessage(done);
    } catch (error) {
      if (mounted) context.showError(error);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _cancel(GatePass pass) async {
    final confirmed = await showConfirmDialog(
      context,
      title: context.l10n.gpCancelQuestion,
      message: context.l10n.gpCancelMessage(pass.code),
      confirmLabel: context.l10n.cancelPass,
      cancelLabel: context.l10n.keepIt,
      destructive: true,
    );
    if (!confirmed || !mounted) return;
    await _run((a) => a.cancel(pass.id), context.l10n.gpCancelled);
  }

  Future<void> _reject(GatePass pass) async {
    final reason = await showReasonSheet(
      context,
      title: context.l10n.gpStopQuestion,
      confirmLabel: context.l10n.stopAtGate,
      hint: context.l10n.gpStopHint,
      suggestions: [context.l10n.gpReasonMismatch, context.l10n.gpReasonWrongPerson, context.l10n.gpReasonMoreItems],
    );
    if (reason == null || !mounted) return;
    if (reason.trim().isEmpty) {
      context.showMessage(context.l10n.gpAddReason);
      return;
    }
    await _run((a) => a.reject(pass.id, reason: reason), context.l10n.gpItemsStopped);
  }

  @override
  Widget build(BuildContext context) {
    final value = ref.watch(gatePassDetailProvider(widget.passId));
    final user = ref.watch(currentUserProvider);
    final isGuard = user?.role == UserRole.guard;
    final pass = value.value;
    final now = DateTime.now();

    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.gatePassTitle)),
      body: AsyncValueView<GatePass>(
        value: value,
        onRetry: () => ref.invalidate(gatePassDetailProvider(widget.passId)),
        data: (pass) => RefreshIndicator(
          onRefresh: () => ref.refresh(gatePassDetailProvider(widget.passId).future),
          child: ContentContainer(
            child: _PassBody(pass: pass, isGuard: isGuard, now: now, societyName: user?.society?.name),
          ),
        ),
      ),
      bottomNavigationBar: pass == null ? null : _actions(pass, isGuard: isGuard, now: now),
    );
  }

  Widget? _actions(GatePass pass, {required bool isGuard, required DateTime now}) {
    if (!isGuard) {
      if (!pass.isCurrent) return null;
      return BottomActionBar(
        child: AppButton.outlined(
          key: const ValueKey('cancel-gate-pass'),
          label: context.l10n.cancelPass,
          isLoading: _busy,
          onPressed: () => _cancel(pass),
        ),
      );
    }
    if (!pass.isCurrent) return null;
    final canExit = pass.canExitAt(now);
    return BottomActionBar(
      child: Row(
        children: [
          Expanded(
            child: AppButton.outlined(
              key: const ValueKey('reject-gate-pass'),
              label: context.l10n.stop,
              icon: Icons.block_rounded,
              onPressed: _busy ? null : () => _reject(pass),
            ),
          ),
          if (canExit) ...[
            Gaps.hMd,
            Expanded(
              flex: 2,
              child: AppButton(
                key: const ValueKey('allow-gate-pass'),
                label: context.l10n.allowExit,
                icon: Icons.check_rounded,
                isLoading: _busy,
                onPressed: () => _run((a) => a.allowExit(pass.id), context.l10n.gpItemsLetOut),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _PassBody extends StatelessWidget {
  const _PassBody({required this.pass, required this.isGuard, required this.now, this.societyName});

  final GatePass pass;
  final bool isGuard;
  final DateTime now;
  final String? societyName;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final phase = pass.phaseAt(now);
    final banner = switch (phase) {
      GatePassPhase.validNow when isGuard => InlineBanner(
          tone: StatusTone.success,
          icon: Icons.fact_check_outlined,
          title: context.l10n.sectionValidNow,
          message: context.l10n.gpCheckItemsMatch,
        ),
      GatePassPhase.upcoming => InlineBanner(
          tone: isGuard ? StatusTone.warning : StatusTone.info,
          icon: Icons.schedule_rounded,
          title: isGuard ? context.l10n.notValidYet : context.l10n.startsLater,
          message: context.l10n.validFrom(Formatters.smartDateTime(pass.validFrom)),
        ),
      GatePassPhase.rejected => InlineBanner(
          tone: StatusTone.danger,
          icon: Icons.block_rounded,
          title: context.l10n.stoppedAtGate,
          message: '${pass.rejectionReason ?? context.l10n.noReasonGiven}.${isGuard ? '' : ' ${context.l10n.gpCreateNewPass}'}',
        ),
      GatePassPhase.cancelled || GatePassPhase.expired when isGuard => InlineBanner(
          tone: StatusTone.danger,
          icon: Icons.block_rounded,
          title: context.l10n.notValid,
          message: context.l10n.gpNotValidMessage,
        ),
      _ => null,
    };

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: AppSpacing.screenPadding,
      children: [
        Card(
          child: Padding(
            padding: AppSpacing.cardPadding,
            child: Row(
              children: [
                ToneIcon(icon: pass.purpose.icon, tone: StatusTone.info, size: AppSizes.avatarLg),
                Gaps.hLg,
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(pass.purpose.displayLabel, style: theme.textTheme.titleLarge),
                      Gaps.xs,
                      Text(pass.flat.towerAndNumber, style: theme.textTheme.bodyMedium),
                      Gaps.sm,
                      StatusChip(label: phase.label, tone: phase.tone, icon: phase.icon),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        Gaps.lg,
        if (!isGuard && pass.isCurrent) ...[GatePassCodeCard(pass: pass, societyName: societyName), Gaps.lg],
        if (banner != null) ...[banner, Gaps.lg],
        SectionHeader(title: context.l10n.items, subtitle: context.l10n.itemsCount(pass.totalQuantity)),
        Card(
          child: Column(
            children: [
              for (var i = 0; i < pass.items.length; i++) ...[
                if (i > 0) const Divider(height: AppSpacing.xs),
                ListTile(
                  leading: CircleAvatar(
                    radius: AppSizes.iconMd / 1.4,
                    backgroundColor: theme.colorScheme.primaryContainer,
                    child: Text('${pass.items[i].quantity}', style: theme.textTheme.labelLarge),
                  ),
                  title: Text(pass.items[i].name),
                ),
              ],
            ],
          ),
        ),
        Gaps.xl,
        SectionHeader(title: context.l10n.details),
        InfoGroup(
          children: [
            InfoRow(icon: Icons.schedule_rounded, label: context.l10n.valid, value: pass.windowLabel),
            InfoRow(
              icon: Icons.person_outline_rounded,
              label: context.l10n.carriedBy,
              value: [pass.carrierName, if (pass.carrierMobile != null) Formatters.mobile(pass.carrierMobile!)].join(' · '),
              trailing: pass.carrierMobile == null
                  ? null
                  : IconButton(
                      tooltip: context.l10n.callName(pass.carrierName),
                      icon: const Icon(Icons.call_outlined),
                      onPressed: () => callNumber(context, pass.carrierMobile!),
                    ),
            ),
            if (pass.vehicleNumber != null)
              InfoRow(icon: Icons.local_shipping_outlined, label: context.l10n.vehicle, value: pass.vehicleNumber!),
            InfoRow(
              icon: Icons.home_outlined,
              label: context.l10n.createdBy,
              value: '${pass.createdByName} · ${Formatters.smartDateTime(pass.createdAt)}',
              trailing: isGuard && pass.createdByMobile != null
                  ? IconButton(
                      tooltip: context.l10n.callName(pass.createdByName),
                      icon: const Icon(Icons.call_outlined),
                      onPressed: () => callNumber(context, pass.createdByMobile!),
                    )
                  : null,
            ),
            if (pass.checkedAt != null)
              InfoRow(
                icon: pass.status == GatePassStatus.rejected ? Icons.block_rounded : Icons.logout_rounded,
                label: pass.status == GatePassStatus.rejected ? context.l10n.stopped : context.l10n.letOut,
                value: [
                  Formatters.smartDateTime(pass.checkedAt!),
                  if (pass.gate != null) pass.gate!.name,
                  if (pass.checkedBy != null) pass.checkedBy!,
                ].join(' · '),
              ),
          ],
        ),
        if (pass.history.isNotEmpty) ...[
          Gaps.xl,
          SectionHeader(title: context.l10n.activity),
          Card(child: Padding(padding: AppSpacing.cardPadding, child: TimelineList(events: pass.history))),
        ],
        Gaps.xl,
      ],
    );
  }
}
