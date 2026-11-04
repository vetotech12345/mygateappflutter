import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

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
      appBar: AppBar(title: const Text('Delivery details')),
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
          title: 'Waiting for ${delivery.flat.label}',
          message: 'The resident has been notified. This screen updates automatically.',
          tone: StatusTone.info,
          showProgress: true,
        ),
      DeliveryStatus.pending => const InlineBanner(
          title: 'Delivery at the gate',
          message: 'Approve to let the agent come up, ask security to keep it at the gate, or reject it.',
          tone: StatusTone.warning,
          icon: Icons.notifications_active_outlined,
        ),
      DeliveryStatus.leftAtGate => InlineBanner(
          title: 'Kept at the security desk',
          message: isGuard ? 'Hand it over when the resident collects it.' : 'Collect it from the security desk at ${delivery.gate?.name ?? 'the gate'}.',
          tone: StatusTone.info,
          icon: Icons.inventory_2_outlined,
        ),
      DeliveryStatus.rejected => const InlineBanner(
          title: 'Entry not permitted',
          message: 'The resident rejected this delivery.',
          tone: StatusTone.danger,
          icon: Icons.block_rounded,
        ),
      DeliveryStatus.approved when isGuard => InlineBanner(
          title: delivery.requiresApproval ? 'Approved by resident' : 'Allowed by society rules',
          message: 'Mark entry when the agent goes in.',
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
        const SectionHeader(title: 'Details'),
        InfoGroup(children: [
          InfoRow(icon: Icons.tag_rounded, label: 'Delivery ID', value: delivery.id),
          InfoRow(icon: deliveryCategoryIcon(delivery.categoryCode), label: 'Category', value: category),
          InfoRow(
            icon: Icons.person_outline_rounded,
            label: 'Delivery agent',
            value: delivery.agentMobile == null ? delivery.agentName : '${delivery.agentName} · ${Formatters.mobile(delivery.agentMobile!)}',
            trailing: delivery.agentMobile == null
                ? null
                : IconButton(
                    tooltip: 'Call agent',
                    icon: const Icon(Icons.call_outlined),
                    onPressed: () => callNumber(context, delivery.agentMobile!),
                  ),
          ),
          InfoRow(icon: Icons.door_front_door_outlined, label: 'Flat', value: '${delivery.flat.towerLabel}, Flat ${delivery.flat.number}'),
          if (delivery.gate != null) InfoRow(icon: Icons.sensor_door_outlined, label: 'Gate', value: delivery.gate!.name),
          InfoRow(icon: Icons.inventory_2_outlined, label: 'Packages', value: '${delivery.packageCount}'),
          InfoRow(
            icon: Icons.rule_rounded,
            label: 'Approval',
            value: delivery.requiresApproval ? 'Resident approval required' : 'Not required for this category',
          ),
          if (delivery.notes != null) InfoRow(icon: Icons.notes_rounded, label: 'Notes', value: delivery.notes!),
          InfoRow(icon: Icons.schedule_rounded, label: 'Arrived', value: Formatters.smartDateTime(delivery.requestedAt)),
          if (delivery.entryAt != null) InfoRow(icon: Icons.login_rounded, label: 'Entry', value: Formatters.smartDateTime(delivery.entryAt!)),
          if (delivery.exitAt != null) InfoRow(icon: Icons.logout_rounded, label: 'Exit', value: Formatters.smartDateTime(delivery.exitAt!)),
        ]),
        if (delivery.history.isNotEmpty) ...[
          Gaps.xl,
          const SectionHeader(title: 'Status history'),
          Card(child: Padding(padding: AppSpacing.cardPadding, child: TimelineList(events: delivery.history))),
        ],
        Gaps.xl,
      ],
    );
  }
}
