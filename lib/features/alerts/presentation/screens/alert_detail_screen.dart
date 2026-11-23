import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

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
import '../../../society/application/society_providers.dart';
import '../../application/emergency_alert_providers.dart';
import '../../domain/emergency_alert.dart';
import '../alert_ui.dart';

/// One alert, for residents (live status) and security (take action).
///
/// A new alert opened by security fills the screen in red until someone
/// acknowledges it. While the alert is open its status is re-fetched
/// periodically, so it stays current without push notifications.
class AlertDetailScreen extends ConsumerStatefulWidget {
  const AlertDetailScreen({super.key, required this.alertId});

  final String alertId;

  @override
  ConsumerState<AlertDetailScreen> createState() => _AlertDetailScreenState();
}

class _AlertDetailScreenState extends ConsumerState<AlertDetailScreen> {
  Timer? _poller;
  bool _busy = false;
  bool _alarmed = false;

  @override
  void initState() {
    super.initState();
    final interval = ref.read(appConfigProvider).approvalPollInterval;
    _poller = Timer.periodic(interval, (_) {
      if (!mounted) return;
      final alert = ref.read(alertDetailProvider(widget.alertId)).value;
      if (alert?.isOpen ?? true) ref.invalidate(alertDetailProvider(widget.alertId));
      setState(() {}); // refreshes elapsed-time labels
    });
  }

  @override
  void dispose() {
    _poller?.cancel();
    super.dispose();
  }

  Future<void> _run(Future<EmergencyAlert> Function(AlertActions actions) action, String done) async {
    setState(() => _busy = true);
    try {
      await action(ref.read(alertActionsProvider));
      if (mounted) context.showMessage(done);
    } catch (error) {
      if (mounted) context.showError(error);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _cancel(EmergencyAlert alert) async {
    final reason = await showReasonSheet(
      context,
      title: 'Cancel this alert?',
      confirmLabel: 'Cancel alert',
      hint: 'Reason (optional)',
      suggestions: const ['False alarm', 'Help is no longer needed', 'Sent by mistake'],
    );
    if (reason == null || !mounted) return;
    await _run((a) => a.cancel(alert.id, reason: reason), 'Alert cancelled. Security has been told to stand down.');
  }

  Future<void> _resolve(EmergencyAlert alert) async {
    final note = await showReasonSheet(
      context,
      title: 'Close this alert',
      confirmLabel: 'Mark resolved',
      hint: 'What was done? (optional)',
      suggestions: const ['Situation under control', 'Ambulance called', 'Lift technician called', 'Fire brigade called'],
    );
    if (note == null || !mounted) return;
    await _run((a) => a.resolve(alert.id, note: note), 'Alert resolved. The family has been informed.');
  }

  /// Plays the alarm cue once, the first time a guard sees a new alert.
  void _alarmOnce(EmergencyAlert alert, bool isGuard) {
    if (_alarmed || !isGuard || alert.status != AlertStatus.raised) return;
    _alarmed = true;
    unawaited(HapticFeedback.heavyImpact());
    unawaited(SystemSound.play(SystemSoundType.alert));
  }

  @override
  Widget build(BuildContext context) {
    final value = ref.watch(alertDetailProvider(widget.alertId));
    final isGuard = ref.watch(currentUserProvider)?.role == UserRole.guard;
    final alert = value.value;

    if (alert != null && isGuard && alert.status == AlertStatus.raised) {
      _alarmOnce(alert, isGuard);
      return _GuardTakeover(
        alert: alert,
        busy: _busy,
        onAcknowledge: () => _run((a) => a.acknowledge(alert.id), 'Acknowledged. The family can see you are on it.'),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Emergency alert')),
      body: AsyncValueView<EmergencyAlert>(
        value: value,
        onRetry: () => ref.invalidate(alertDetailProvider(widget.alertId)),
        data: (alert) => RefreshIndicator(
          onRefresh: () => ref.refresh(alertDetailProvider(widget.alertId).future),
          child: ContentContainer(child: _AlertBody(alert: alert, isGuard: isGuard)),
        ),
      ),
      bottomNavigationBar: alert == null || !alert.isOpen
          ? null
          : BottomActionBar(
              child: isGuard ? _guardActions(alert) : _residentActions(alert),
            ),
    );
  }

  Widget _residentActions(EmergencyAlert alert) {
    final societyPhone = ref.watch(mySocietyProvider).value?.contactPhone;
    final securityPhone = alert.acknowledgedByMobile ?? societyPhone;
    return Row(
      children: [
        Expanded(
          child: AppButton.outlined(
            key: const ValueKey('cancel-alert'),
            label: 'Cancel alert',
            onPressed: _busy ? null : () => _cancel(alert),
          ),
        ),
        Gaps.hMd,
        Expanded(
          child: AppButton(
            key: const ValueKey('call-security'),
            label: 'Call security',
            icon: Icons.call_rounded,
            onPressed: securityPhone == null ? null : () => callNumber(context, securityPhone),
          ),
        ),
      ],
    );
  }

  Widget _guardActions(EmergencyAlert alert) {
    final mobile = alert.raisedByMobile;
    final primary = alert.status == AlertStatus.responding
        ? AppButton(
            key: const ValueKey('resolve-alert'),
            label: 'Mark resolved',
            icon: Icons.task_alt_rounded,
            isLoading: _busy,
            onPressed: () => _resolve(alert),
          )
        : AppButton.destructive(
            key: const ValueKey('respond-alert'),
            label: "I'm on my way",
            icon: Icons.directions_run_rounded,
            isLoading: _busy,
            onPressed: () => _run((a) => a.markResponding(alert.id), 'The family has been told you are on the way.'),
          );
    return Row(
      children: [
        if (mobile != null) ...[
          Expanded(
            child: AppButton.outlined(
              label: 'Call',
              icon: Icons.call_rounded,
              onPressed: () => callNumber(context, mobile),
            ),
          ),
          Gaps.hMd,
        ],
        Expanded(flex: 2, child: primary),
      ],
    );
  }
}

class _AlertBody extends StatelessWidget {
  const _AlertBody({required this.alert, required this.isGuard});

  final EmergencyAlert alert;
  final bool isGuard;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final status = alert.status;
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: AppSpacing.screenPadding,
      children: [
        Card(
          child: Padding(
            padding: AppSpacing.cardPadding,
            child: Row(
              children: [
                ToneIcon(icon: alert.category.icon, tone: alert.isOpen ? StatusTone.danger : StatusTone.neutral, size: AppSizes.avatarLg),
                Gaps.hLg,
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(alert.category.title, style: theme.textTheme.titleLarge),
                      Gaps.xs,
                      Text('${alert.flat.towerLabel}, Flat ${alert.flat.number}', style: theme.textTheme.bodyMedium),
                      Gaps.sm,
                      StatusChip(label: isGuard ? status.guardLabel : status.label, tone: status.tone, icon: status.icon),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        Gaps.lg,
        if (alert.isOpen && !isGuard) ...[
          InlineBanner(
            tone: StatusTone.warning,
            showProgress: status == AlertStatus.raised,
            icon: Icons.directions_run_rounded,
            title: switch (status) {
              AlertStatus.raised => 'Alerting security…',
              AlertStatus.acknowledged => '${alert.acknowledgedBy ?? 'Security'} has seen your alert',
              _ => '${alert.acknowledgedBy ?? 'Security'} is on the way',
            },
            message: 'Stay where you are if it is safe. This screen updates automatically.',
          ),
          Gaps.lg,
        ],
        Card(child: Padding(padding: AppSpacing.cardPadding, child: AlertProgress(alert: alert))),
        Gaps.xl,
        const SectionHeader(title: 'Details'),
        InfoGroup(
          children: [
            InfoRow(
              icon: Icons.person_outline_rounded,
              label: 'Raised by',
              value: alert.raisedByName,
              trailing: isGuard && alert.raisedByMobile != null
                  ? IconButton(
                      tooltip: 'Call ${alert.raisedByName}',
                      icon: const Icon(Icons.call_outlined),
                      onPressed: () => callNumber(context, alert.raisedByMobile!),
                    )
                  : null,
            ),
            InfoRow(icon: Icons.schedule_rounded, label: 'Raised', value: Formatters.smartDateTime(alert.raisedAt)),
            if (alert.note != null) InfoRow(icon: Icons.notes_rounded, label: 'Details', value: alert.note!),
            if (alert.acknowledgedBy != null)
              InfoRow(
                icon: Icons.shield_outlined,
                label: 'Security',
                value: alert.acknowledgedBy!,
                trailing: !isGuard && alert.acknowledgedByMobile != null && alert.isOpen
                    ? IconButton(
                        tooltip: 'Call ${alert.acknowledgedBy}',
                        icon: const Icon(Icons.call_outlined),
                        onPressed: () => callNumber(context, alert.acknowledgedByMobile!),
                      )
                    : null,
              ),
            if (alert.notifiedFamily.isNotEmpty)
              InfoRow(icon: Icons.family_restroom_rounded, label: 'Family alerted', value: alert.notifiedFamily.join(', ')),
            if (alert.closingNote != null)
              InfoRow(
                icon: status == AlertStatus.cancelled ? Icons.block_rounded : Icons.task_alt_rounded,
                label: status == AlertStatus.cancelled ? 'Cancellation reason' : 'Resolution',
                value: alert.closingNote!,
              ),
          ],
        ),
        if (alert.history.isNotEmpty) ...[
          Gaps.xl,
          const SectionHeader(title: 'Activity'),
          Card(child: Padding(padding: AppSpacing.cardPadding, child: TimelineList(events: alert.history))),
        ],
        Gaps.xl,
      ],
    );
  }
}

/// Full-screen red alert shown to security until the alert is acknowledged.
class _GuardTakeover extends StatelessWidget {
  const _GuardTakeover({required this.alert, required this.busy, required this.onAcknowledge});

  final EmergencyAlert alert;
  final bool busy;
  final VoidCallback onAcknowledge;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final onAlarm = scheme.onError;
    final mobile = alert.raisedByMobile;

    return Scaffold(
      backgroundColor: scheme.error,
      appBar: AppBar(
        backgroundColor: scheme.error,
        foregroundColor: onAlarm,
        title: const Text('EMERGENCY ALERT'),
      ),
      body: SafeArea(
        child: ContentContainer(
          child: ListView(
            padding: const EdgeInsets.all(AppSpacing.xxl),
            children: [
              Semantics(
                liveRegion: true,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(alert.category.icon, color: onAlarm, size: AppSizes.iconHero),
                    Gaps.lg,
                    Text(alert.category.title.toUpperCase(), style: theme.textTheme.headlineMedium?.copyWith(color: onAlarm)),
                    Gaps.sm,
                    Text(
                      '${alert.flat.towerLabel} · Flat ${alert.flat.number}',
                      style: theme.textTheme.headlineSmall?.copyWith(color: onAlarm),
                    ),
                  ],
                ),
              ),
              Gaps.xl,
              _TakeoverLine(icon: Icons.person_outline_rounded, text: alert.raisedByName, color: onAlarm),
              if (mobile != null) _TakeoverLine(icon: Icons.phone_outlined, text: Formatters.mobile(mobile), color: onAlarm),
              _TakeoverLine(
                icon: Icons.schedule_rounded,
                text: '${Formatters.time(alert.raisedAt)} · ${Formatters.relative(alert.raisedAt)}',
                color: onAlarm,
              ),
              if (alert.note != null) ...[
                Gaps.lg,
                Container(
                  padding: AppSpacing.cardPadding,
                  decoration: BoxDecoration(
                    border: Border.all(color: onAlarm.withValues(alpha: 0.6)),
                    borderRadius: AppRadius.mdAll,
                  ),
                  child: Text('"${alert.note}"', style: theme.textTheme.titleMedium?.copyWith(color: onAlarm)),
                ),
              ],
            ],
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: ContentContainer(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.lg, AppSpacing.lg),
            child: Row(
              children: [
                if (mobile != null) ...[
                  Expanded(
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: onAlarm,
                        side: BorderSide(color: onAlarm),
                        minimumSize: const Size.fromHeight(AppSizes.buttonHeightLarge),
                      ),
                      onPressed: () => callNumber(context, mobile),
                      icon: const Icon(Icons.call_rounded),
                      label: const Text('Call'),
                    ),
                  ),
                  Gaps.hMd,
                ],
                Expanded(
                  flex: 2,
                  child: FilledButton.icon(
                    key: const ValueKey('acknowledge-alert'),
                    style: FilledButton.styleFrom(
                      backgroundColor: onAlarm,
                      foregroundColor: scheme.error,
                      minimumSize: const Size.fromHeight(AppSizes.buttonHeightLarge),
                    ),
                    onPressed: busy ? null : onAcknowledge,
                    icon: busy
                        ? SizedBox.square(
                            dimension: AppSizes.iconSm,
                            child: CircularProgressIndicator(strokeWidth: AppSizes.progressStroke, color: scheme.error),
                          )
                        : const Icon(Icons.check_circle_outline_rounded),
                    label: const Text('Acknowledge'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TakeoverLine extends StatelessWidget {
  const _TakeoverLine({required this.icon, required this.text, required this.color});

  final IconData icon;
  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Row(
        children: [
          Icon(icon, color: color, size: AppSizes.iconMd),
          Gaps.hMd,
          Expanded(child: Text(text, style: Theme.of(context).textTheme.titleMedium?.copyWith(color: color))),
        ],
      ),
    );
  }
}
