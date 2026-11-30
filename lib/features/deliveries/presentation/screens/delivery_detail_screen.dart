import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../l10n/l10n.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/config/app_config.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/utils/launchers.dart';
import '../../../../core/widgets/async_value_view.dart';
import '../../../../core/widgets/bottom_action_bar.dart';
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
import '../../application/delivery_providers.dart';
import '../../domain/delivery.dart';
import '../delivery_ui.dart';
import '../widgets/delivery_card.dart';

class DeliveryDetailScreen extends ConsumerStatefulWidget {
  const DeliveryDetailScreen({super.key, required this.deliveryId});

  final String deliveryId;

  @override
  ConsumerState<DeliveryDetailScreen> createState() => _DeliveryDetailScreenState();
}

class _DeliveryDetailScreenState extends ConsumerState<DeliveryDetailScreen> {
  Timer? _poller;

  @override
  void initState() {
    super.initState();
    _poller = Timer.periodic(ref.read(appConfigProvider).approvalPollInterval, (_) {
      final status = ref.read(deliveryDetailProvider(widget.deliveryId)).value?.status;
      if (status == DeliveryStatus.pending) ref.invalidate(deliveryDetailProvider(widget.deliveryId));
    });
  }

  @override
  void dispose() {
    _poller?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final value = ref.watch(deliveryDetailProvider(widget.deliveryId));
    final role = ref.watch(currentUserProvider)?.role ?? UserRole.unknown;
    final delivery = value.value;

    Widget? actions;
    if (delivery != null) {
      if (role == UserRole.resident && delivery.status == DeliveryStatus.pending) {
        actions = DeliveryDecisionButtons(delivery: delivery);
      } else if (role == UserRole.guard && DeliveryGateAction.appliesTo(delivery)) {
        actions = DeliveryGateAction(delivery: delivery, large: true);
      }
    }

    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.deliveryDetails)),
      body: AsyncValueView<Delivery>(
        value: value,
        onRetry: () => ref.invalidate(deliveryDetailProvider(widget.deliveryId)),
        data: (delivery) => RefreshIndicator(
          onRefresh: () => ref.refresh(deliveryDetailProvider(widget.deliveryId).future),
          child: ContentContainer(child: _DeliveryBody(delivery: delivery, isGuard: role == UserRole.guard)),
        ),
      ),
      bottomNavigationBar: actions == null ? null : BottomActionBar(child: actions),
    );
  }
}

class _DeliveryBody extends ConsumerWidget {
  const _DeliveryBody({required this.delivery, required this.isGuard});

  final Delivery delivery;
  final bool isGuard;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final category = lookupLabel(ref.watch(referenceDataOrDefaultsProvider).deliveryCategories, delivery.categoryCode);

    final banner = switch (delivery.status) {
      DeliveryStatus.pending when isGuard => InlineBanner(
          title: context.l10n.waitingForFlat(delivery.flat.label),
          message: context.l10n.residentNotified,
          tone: StatusTone.info,
          showProgress: true,
        ),
      DeliveryStatus.pending => InlineBanner(
          title: context.l10n.deliveryAtGate,
          message: context.l10n.deliveryApproveOptions,
          tone: StatusTone.warning,
          icon: Icons.notifications_active_outlined,
        ),
      DeliveryStatus.leftAtGate => InlineBanner(
          title: context.l10n.keptAtSecurityDesk,
          message: isGuard ? context.l10n.handOverWhenCollected : context.l10n.collectFromDesk(delivery.gate?.name ?? context.l10n.theGate),
          tone: StatusTone.info,
          icon: Icons.inventory_2_outlined,
        ),
      DeliveryStatus.rejected => InlineBanner(
          title: context.l10n.entryNotPermitted,
          message: context.l10n.residentRejectedDelivery,
          tone: StatusTone.danger,
          icon: Icons.block_rounded,
        ),
      DeliveryStatus.approved when isGuard => InlineBanner(
          title: delivery.requiresApproval ? context.l10n.approvedByResident : context.l10n.allowedBySocietyRules,
          message: context.l10n.markEntryWhenAgentGoesIn,
          tone: StatusTone.success,
          icon: Icons.verified_outlined,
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
                ToneIcon(icon: deliveryCategoryIcon(delivery.categoryCode), tone: delivery.status.tone, size: AppSizes.avatarLg),
                Gaps.hLg,
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(delivery.company, style: theme.textTheme.titleLarge),
                      Gaps.xs,
                      Text('$category delivery · ${delivery.flat.label}', style: theme.textTheme.bodyMedium),
                      Gaps.sm,
                      StatusChip(label: delivery.status.label, tone: delivery.status.tone),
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
        InfoGroup(children: [
          InfoRow(icon: Icons.tag_rounded, label: context.l10n.deliveryId, value: delivery.id),
          InfoRow(icon: deliveryCategoryIcon(delivery.categoryCode), label: context.l10n.category, value: category),
          InfoRow(
            icon: Icons.person_outline_rounded,
            label: context.l10n.deliveryAgent,
            value: delivery.agentMobile == null ? delivery.agentName : '${delivery.agentName} · ${Formatters.mobile(delivery.agentMobile!)}',
            trailing: delivery.agentMobile == null
                ? null
                : IconButton(
                    tooltip: context.l10n.callAgent,
                    icon: const Icon(Icons.call_outlined),
                    onPressed: () => callNumber(context, delivery.agentMobile!),
                  ),
          ),
          InfoRow(icon: Icons.door_front_door_outlined, label: context.l10n.flat, value: delivery.flat.towerAndNumber),
          if (delivery.gate != null) InfoRow(icon: Icons.sensor_door_outlined, label: context.l10n.gateLabel, value: delivery.gate!.name),
          InfoRow(icon: Icons.inventory_2_outlined, label: context.l10n.packages, value: '${delivery.packageCount}'),
          InfoRow(
            icon: Icons.rule_rounded,
            label: context.l10n.approval,
            value: delivery.requiresApproval ? context.l10n.approvalRequired : context.l10n.approvalNotRequired,
          ),
          if (delivery.notes != null) InfoRow(icon: Icons.notes_rounded, label: context.l10n.notes, value: delivery.notes!),
          InfoRow(icon: Icons.schedule_rounded, label: context.l10n.arrived, value: Formatters.smartDateTime(delivery.requestedAt)),
          if (delivery.entryAt != null) InfoRow(icon: Icons.login_rounded, label: context.l10n.entry, value: Formatters.smartDateTime(delivery.entryAt!)),
          if (delivery.exitAt != null) InfoRow(icon: Icons.logout_rounded, label: context.l10n.exit, value: Formatters.smartDateTime(delivery.exitAt!)),
        ]),
        if (delivery.history.isNotEmpty) ...[
          Gaps.xl,
          SectionHeader(title: context.l10n.statusHistory),
          Card(child: Padding(padding: AppSpacing.cardPadding, child: TimelineList(events: delivery.history))),
        ],
        Gaps.xl,
      ],
    );
  }
}
