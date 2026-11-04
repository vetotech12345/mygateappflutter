import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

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
import '../../../../shared/models/lookup_item.dart';
import '../../../../shared/services/reference_data/reference_data_providers.dart';
import '../../../auth/application/auth_providers.dart';
import '../../../auth/domain/app_user.dart';
import '../../application/visitor_providers.dart';
import '../../domain/visitor.dart';
import '../visitor_ui.dart';
import '../widgets/invite_code_card.dart';
import '../widgets/visitor_decision_buttons.dart';

/// Visitor profile with status, timeline and the actions allowed for the
/// signed-in role. While a request is pending the status is re-fetched from
/// the backend periodically.
class VisitorDetailScreen extends ConsumerStatefulWidget {
  const VisitorDetailScreen({super.key, required this.visitorId});

  final String visitorId;

  @override
  ConsumerState<VisitorDetailScreen> createState() => _VisitorDetailScreenState();
}

class _VisitorDetailScreenState extends ConsumerState<VisitorDetailScreen> {
  Timer? _poller;

  @override
  void initState() {
    super.initState();
    final interval = ref.read(appConfigProvider).approvalPollInterval;
    _poller = Timer.periodic(interval, (_) {
      final status = ref.read(visitorDetailProvider(widget.visitorId)).value?.status;
      if (status == VisitorStatus.pending) ref.invalidate(visitorDetailProvider(widget.visitorId));
      if (mounted) setState(() {}); // refreshes elapsed-time labels
    });
  }

  @override
  void dispose() {
    _poller?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final value = ref.watch(visitorDetailProvider(widget.visitorId));
    final role = ref.watch(currentUserProvider)?.role ?? UserRole.unknown;
    final visitor = value.value;

    return Scaffold(
      appBar: AppBar(title: const Text('Visitor details')),
      body: AsyncValueView<Visitor>(
        value: value,
        onRetry: () => ref.invalidate(visitorDetailProvider(widget.visitorId)),
        data: (visitor) => RefreshIndicator(
          onRefresh: () => ref.refresh(visitorDetailProvider(widget.visitorId).future),
          child: ContentContainer(child: _VisitorDetailBody(visitor: visitor, role: role)),
        ),
      ),
      bottomNavigationBar: visitor == null ? null : _VisitorActionBar(visitor: visitor, role: role),
    );
  }
}

class _VisitorDetailBody extends ConsumerWidget {
  const _VisitorDetailBody({required this.visitor, required this.role});

  final Visitor visitor;
  final UserRole role;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final reference = ref.watch(referenceDataOrDefaultsProvider);
    final typeLabel = lookupLabel(reference.visitorTypes, visitor.typeCode);
    final societyName = ref.watch(currentUserProvider)?.society?.name;
    final isGuard = role == UserRole.guard;

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: AppSpacing.screenPadding,
      children: [
        Card(
          child: Padding(
            padding: AppSpacing.cardPadding,
            child: Row(
              children: [
                AppAvatar(
                  name: visitor.name,
                  imageUrl: visitor.photoUrl,
                  size: AppSizes.avatarLg,
                  square: true,
                  tone: visitor.status.tone,
                ),
                Gaps.hLg,
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(visitor.name, style: theme.textTheme.titleLarge),
                      Gaps.xs,
                      Text('$typeLabel · ${visitor.flat.label}', style: theme.textTheme.bodyMedium),
                      Gaps.sm,
                      StatusChip(label: visitor.status.label, tone: visitor.status.tone, icon: visitor.status.icon),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        Gaps.lg,
        _StatusBanner(visitor: visitor, isGuard: isGuard, approvalTimeout: reference.approvalTimeout),
        if (visitor.isInvite && visitor.status == VisitorStatus.preApproved) ...[
          InviteCodeCard(visitor: visitor, societyName: societyName, allowCopy: !isGuard),
          Gaps.lg,
        ],
        const SectionHeader(title: 'Details'),
        InfoGroup(
          children: [
            InfoRow(icon: Icons.tag_rounded, label: 'Visitor ID', value: visitor.id),
            if (visitor.mobile.isNotEmpty)
              InfoRow(
                icon: Icons.phone_outlined,
                label: 'Mobile number',
                value: Formatters.mobile(visitor.mobile),
                trailing: IconButton(
                  tooltip: 'Call ${visitor.name}',
                  icon: const Icon(Icons.call_outlined),
                  onPressed: () => callNumber(context, visitor.mobile),
                ),
              ),
            InfoRow(icon: visitorTypeIcon(visitor.typeCode), label: 'Visitor type', value: typeLabel),
            InfoRow(icon: Icons.door_front_door_outlined, label: 'Destination flat', value: '${visitor.flat.towerLabel}, Flat ${visitor.flat.number}'),
            if (visitor.gate != null) InfoRow(icon: Icons.sensor_door_outlined, label: 'Gate', value: visitor.gate!.name),
            if (visitor.purpose.isNotEmpty) InfoRow(icon: Icons.info_outline_rounded, label: 'Purpose', value: visitor.purpose),
            if (visitor.vehicleNumber != null) InfoRow(icon: Icons.directions_car_outlined, label: 'Vehicle', value: visitor.vehicleNumber!),
            if (visitor.guestCount > 1) InfoRow(icon: Icons.groups_outlined, label: 'Guests', value: '${visitor.guestCount}'),
            InfoRow(
              icon: Icons.schedule_rounded,
              label: visitor.isInvite ? 'Invited' : 'Requested',
              value: [Formatters.smartDateTime(visitor.requestedAt), if (visitor.createdBy != null) 'by ${visitor.createdBy}'].join(' '),
            ),
            if (visitor.decidedAt != null)
              InfoRow(
                icon: visitor.status == VisitorStatus.rejected ? Icons.block_rounded : Icons.verified_outlined,
                label: visitor.status == VisitorStatus.rejected ? 'Rejected' : 'Approved',
                value: [Formatters.smartDateTime(visitor.decidedAt!), if (visitor.decidedBy != null) 'by ${visitor.decidedBy}'].join(' '),
              ),
            if (visitor.entryAt != null) InfoRow(icon: Icons.login_rounded, label: 'Entry', value: Formatters.smartDateTime(visitor.entryAt!)),
            if (visitor.exitAt != null) InfoRow(icon: Icons.logout_rounded, label: 'Exit', value: Formatters.smartDateTime(visitor.exitAt!)),
            if (visitor.timeInside != null)
              InfoRow(
                icon: Icons.timelapse_rounded,
                label: visitor.exitAt == null ? 'Inside for' : 'Time inside',
                value: Formatters.duration(visitor.timeInside!),
              ),
          ],
        ),
        if (visitor.history.isNotEmpty) ...[
          Gaps.xl,
          const SectionHeader(title: 'Activity'),
          Card(child: Padding(padding: AppSpacing.cardPadding, child: TimelineList(events: visitor.history))),
        ],
        Gaps.xl,
      ],
    );
  }
}

class _StatusBanner extends StatelessWidget {
  const _StatusBanner({required this.visitor, required this.isGuard, required this.approvalTimeout});

  final Visitor visitor;
  final bool isGuard;
  final Duration approvalTimeout;

  @override
  Widget build(BuildContext context) {
    final banner = switch (visitor.status) {
      VisitorStatus.pending when isGuard => DateTime.now().difference(visitor.requestedAt) > approvalTimeout
          ? InlineBanner(
              title: 'No response yet',
              message: 'Waiting ${Formatters.duration(DateTime.now().difference(visitor.requestedAt))}. You can call the resident or cancel this request.',
              tone: StatusTone.warning,
              icon: Icons.timer_outlined,
            )
          : InlineBanner(
              title: 'Waiting for ${visitor.flat.label}',
              message: 'The resident has been notified. This screen updates automatically.',
              tone: StatusTone.info,
              showProgress: true,
            ),
      VisitorStatus.pending => InlineBanner(
          title: 'Waiting at ${visitor.gate?.name ?? 'the gate'}',
          message: 'Approve to let security allow entry, or reject to deny it.',
          tone: StatusTone.warning,
          icon: Icons.notifications_active_outlined,
        ),
      VisitorStatus.approved when isGuard => const InlineBanner(
          title: 'Approved by resident',
          message: 'Mark entry when the visitor walks in.',
          tone: StatusTone.success,
          icon: Icons.verified_outlined,
        ),
      VisitorStatus.rejected => InlineBanner(
          title: 'Entry not permitted',
          message: visitor.rejectionReason == null ? 'The resident declined this visitor.' : 'Reason: ${visitor.rejectionReason}',
          tone: StatusTone.danger,
          icon: Icons.block_rounded,
        ),
      VisitorStatus.checkedIn => InlineBanner(
          title: 'Currently inside',
          message: 'Entered ${Formatters.smartDateTime(visitor.entryAt ?? visitor.requestedAt)}.',
          tone: StatusTone.primary,
          icon: Icons.login_rounded,
        ),
      _ => null,
    };
    if (banner == null) return const SizedBox.shrink();
    return Padding(padding: const EdgeInsets.only(bottom: AppSpacing.lg), child: banner);
  }
}

class _VisitorActionBar extends ConsumerWidget {
  const _VisitorActionBar({required this.visitor, required this.role});

  final Visitor visitor;
  final UserRole role;

  Future<void> _cancel(BuildContext context, WidgetRef ref, {required bool isInvite}) async {
    final confirmed = await showConfirmDialog(
      context,
      title: isInvite ? 'Cancel this invite?' : 'Cancel this request?',
      message: isInvite
          ? '${visitor.name} will no longer be able to enter with code ${visitor.passCode}.'
          : 'The request for ${visitor.name} will be withdrawn and the resident will no longer be asked.',
      confirmLabel: isInvite ? 'Cancel invite' : 'Cancel request',
      cancelLabel: 'Keep',
      destructive: true,
    );
    if (!confirmed || !context.mounted) return;
    try {
      await ref.read(visitorActionsProvider).cancel(visitor.id);
      if (context.mounted) {
        context.showMessage(isInvite ? 'Invite cancelled.' : 'Request cancelled.');
        if (context.canPop()) context.pop();
      }
    } catch (error) {
      if (context.mounted) context.showError(error);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final busy = ref.watch(visitorBusyProvider).contains(visitor.id);
    final societyName = ref.watch(currentUserProvider)?.society?.name;
    final isGuard = role == UserRole.guard;
    final now = DateTime.now();

    final Widget? content = switch ((isGuard, visitor.status)) {
      (false, VisitorStatus.pending) => VisitorDecisionButtons(visitor: visitor, large: true),
      (false, VisitorStatus.preApproved) => Row(
          children: [
            Expanded(
              child: AppButton.outlined(
                label: 'Cancel invite',
                isLoading: busy,
                onPressed: () => _cancel(context, ref, isInvite: true),
              ),
            ),
            Gaps.hMd,
            Expanded(
              child: AppButton(
                label: 'Copy invite',
                icon: Icons.copy_rounded,
                onPressed: () async {
                  await Clipboard.setData(ClipboardData(text: InviteCodeCard.shareText(visitor, societyName)));
                  if (context.mounted) context.showMessage('Invite message copied.');
                },
              ),
            ),
          ],
        ),
      (true, VisitorStatus.pending) => AppButton.outlined(
          label: 'Cancel request',
          icon: Icons.close_rounded,
          size: AppButtonSize.large,
          isLoading: busy,
          onPressed: () => _cancel(context, ref, isInvite: false),
        ),
      (true, VisitorStatus.approved) => MarkEntryButton(visitor: visitor, large: true),
      (true, VisitorStatus.preApproved) when visitor.isPassValidAt(now) => MarkEntryButton(visitor: visitor, large: true),
      (true, VisitorStatus.checkedIn) => RecordExitButton(visitor: visitor, large: true),
      _ => null,
    };
    if (content == null) return const SizedBox.shrink();
    return BottomActionBar(child: content);
  }
}
