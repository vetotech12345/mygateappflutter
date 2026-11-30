import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../l10n/l10n.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/config/app_config.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/utils/launchers.dart';
import '../../../../core/widgets/app_avatar.dart';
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
import '../../application/kid_pass_providers.dart';
import '../../domain/kid_exit_pass.dart';
import '../kid_pass_ui.dart';

/// One pass. Parents can cancel an unused pass; security records the exit
/// and the return. Re-fetched periodically while the pass is current.
class KidPassDetailScreen extends ConsumerStatefulWidget {
  const KidPassDetailScreen({super.key, required this.passId});

  final String passId;

  @override
  ConsumerState<KidPassDetailScreen> createState() => _KidPassDetailScreenState();
}

class _KidPassDetailScreenState extends ConsumerState<KidPassDetailScreen> {
  Timer? _poller;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _poller = Timer.periodic(ref.read(appConfigProvider).approvalPollInterval, (_) {
      if (!mounted) return;
      final pass = ref.read(kidPassDetailProvider(widget.passId)).value;
      if (pass?.isCurrent ?? true) ref.invalidate(kidPassDetailProvider(widget.passId));
      setState(() {}); // the phase depends on the time
    });
  }

  @override
  void dispose() {
    _poller?.cancel();
    super.dispose();
  }

  Future<void> _run(Future<KidExitPass> Function(KidPassActions actions) action, String Function(KidExitPass pass) done) async {
    setState(() => _busy = true);
    try {
      final pass = await action(ref.read(kidPassActionsProvider));
      if (mounted) context.showMessage(done(pass));
    } catch (error) {
      if (mounted) context.showError(error);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _cancel(KidExitPass pass) async {
    final confirmed = await showConfirmDialog(
      context,
      title: context.l10n.kidCancelQuestion,
      message: context.l10n.kidCancelMessage(pass.firstName),
      confirmLabel: context.l10n.cancelPass,
      cancelLabel: context.l10n.keepIt,
      destructive: true,
    );
    if (!confirmed || !mounted) return;
    await _run((a) => a.cancel(pass.id), (_) => context.l10n.passCancelled);
  }

  @override
  Widget build(BuildContext context) {
    final value = ref.watch(kidPassDetailProvider(widget.passId));
    final isGuard = ref.watch(currentUserProvider)?.role == UserRole.guard;
    final pass = value.value;
    final now = DateTime.now();

    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.kidExitPassTitle)),
      body: AsyncValueView<KidExitPass>(
        value: value,
        onRetry: () => ref.invalidate(kidPassDetailProvider(widget.passId)),
        data: (pass) => RefreshIndicator(
          onRefresh: () => ref.refresh(kidPassDetailProvider(widget.passId).future),
          child: ContentContainer(child: _PassBody(pass: pass, isGuard: isGuard, now: now)),
        ),
      ),
      bottomNavigationBar: pass == null ? null : _actions(pass, isGuard: isGuard, now: now),
    );
  }

  Widget? _actions(KidExitPass pass, {required bool isGuard, required DateTime now}) {
    final phase = pass.phaseAt(now);
    if (!isGuard) {
      if (pass.status != KidPassStatus.active) return null;
      return BottomActionBar(
        child: AppButton.outlined(
          key: const ValueKey('cancel-kid-pass'),
          label: context.l10n.cancelPass,
          isLoading: _busy,
          onPressed: () => _cancel(pass),
        ),
      );
    }
    final mobile = pass.createdByMobile;
    final Widget? primary = switch (phase) {
      KidPassPhase.validNow => AppButton(
          key: const ValueKey('kid-mark-exit'),
          label: context.l10n.markExit,
          icon: Icons.logout_rounded,
          isLoading: _busy,
          onPressed: () => _run((a) => a.markExit(pass.id), (p) => context.l10n.kidExitRecorded(p.firstName)),
        ),
      KidPassPhase.out || KidPassPhase.overdue => AppButton(
          key: const ValueKey('kid-mark-return'),
          label: context.l10n.markReturn,
          icon: Icons.login_rounded,
          isLoading: _busy,
          onPressed: () => _run((a) => a.markReturn(pass.id), (p) => context.l10n.kidReturnRecorded(p.firstName)),
        ),
      _ => null,
    };
    if (primary == null && mobile == null) return null;
    return BottomActionBar(
      child: Row(
        children: [
          if (mobile != null)
            Expanded(
              child: AppButton.outlined(
                label: context.l10n.callParent,
                icon: Icons.call_rounded,
                onPressed: () => callNumber(context, mobile),
              ),
            ),
          if (mobile != null && primary != null) Gaps.hMd,
          if (primary != null) Expanded(flex: 2, child: primary),
        ],
      ),
    );
  }
}

class _PassBody extends StatelessWidget {
  const _PassBody({required this.pass, required this.isGuard, required this.now});

  final KidExitPass pass;
  final bool isGuard;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final phase = pass.phaseAt(now);
    final name = pass.firstName;
    final banner = switch (phase) {
      KidPassPhase.validNow => InlineBanner(
          tone: StatusTone.success,
          icon: Icons.check_circle_outline_rounded,
          title: isGuard ? context.l10n.kidCanLeaveNow(name) : context.l10n.sectionValidNow,
          message: context.l10n.kidSecurityWillLetOut(name, Formatters.time(pass.validUntil)),
        ),
      KidPassPhase.upcoming => InlineBanner(
          tone: isGuard ? StatusTone.warning : StatusTone.info,
          icon: Icons.schedule_rounded,
          title: isGuard ? context.l10n.notValidYet : context.l10n.startsLater,
          message: '${context.l10n.validFrom(Formatters.smartDateTime(pass.validFrom))}${isGuard ? ' ${context.l10n.kidAskToWait(name)}' : ''}',
        ),
      KidPassPhase.out => InlineBanner(
          tone: StatusTone.warning,
          icon: Icons.directions_walk_rounded,
          title: context.l10n.kidIsOut(name),
          message: pass.exitGate == null
              ? context.l10n.kidLeftAt(Formatters.time(pass.exitAt ?? pass.validFrom), Formatters.time(pass.validUntil))
              : context.l10n.kidLeftAtThrough(
                  Formatters.time(pass.exitAt ?? pass.validFrom), pass.exitGate!.name, Formatters.time(pass.validUntil)),
        ),
      KidPassPhase.overdue => InlineBanner(
          tone: StatusTone.danger,
          icon: Icons.warning_amber_rounded,
          title: context.l10n.kidNotBackYet(name),
          message: isGuard
              ? context.l10n.kidOverdueGuard(Formatters.time(pass.validUntil))
              : context.l10n.kidOverdueParent(Formatters.time(pass.validUntil), name),
        ),
      KidPassPhase.cancelled || KidPassPhase.expired when isGuard => InlineBanner(
          tone: StatusTone.danger,
          icon: Icons.block_rounded,
          title: context.l10n.notValid,
          message: context.l10n.kidNotValidMessage,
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
                AppAvatar(name: pass.childName, size: AppSizes.avatarLg, tone: StatusTone.highlight),
                Gaps.hLg,
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(pass.childName, style: theme.textTheme.titleLarge),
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
        if (banner != null) ...[banner, Gaps.lg],
        SectionHeader(title: context.l10n.details),
        InfoGroup(
          children: [
            InfoRow(icon: Icons.schedule_rounded, label: context.l10n.valid, value: pass.windowLabel),
            InfoRow(
              icon: pass.companion == null ? Icons.person_outline_rounded : Icons.people_outline_rounded,
              label: context.l10n.going,
              value: pass.companionLabel,
            ),
            if (pass.note != null) InfoRow(icon: Icons.place_outlined, label: context.l10n.whereTo, value: pass.note!),
            InfoRow(
              icon: Icons.family_restroom_rounded,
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
            if (pass.exitAt != null)
              InfoRow(
                icon: Icons.logout_rounded,
                label: context.l10n.leftLabel,
                value: [
                  Formatters.smartDateTime(pass.exitAt!),
                  if (pass.exitGate != null) pass.exitGate!.name,
                  if (pass.exitRecordedBy != null) pass.exitRecordedBy!,
                ].join(' · '),
              ),
            if (pass.returnAt != null)
              InfoRow(
                icon: Icons.login_rounded,
                label: context.l10n.backLabel,
                value: [
                  Formatters.smartDateTime(pass.returnAt!),
                  if (pass.returnRecordedBy != null) pass.returnRecordedBy!,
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
