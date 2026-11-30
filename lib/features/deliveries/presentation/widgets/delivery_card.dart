import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../l10n/l10n.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../core/widgets/dialogs.dart';
import '../../../../core/widgets/status_chip.dart';
import '../../../../core/widgets/status_tone.dart';
import '../../../../shared/models/lookup_item.dart';
import '../../../../shared/services/reference_data/reference_data_providers.dart';
import '../../application/delivery_providers.dart';
import '../../domain/delivery.dart';
import '../delivery_ui.dart';

class DeliveryCard extends ConsumerWidget {
  const DeliveryCard({super.key, required this.delivery, this.onTap, this.actions});

  final Delivery delivery;
  final VoidCallback? onTap;
  final Widget? actions;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final categories = ref.watch(referenceDataOrDefaultsProvider).deliveryCategories;
    final category = lookupLabel(categories, delivery.categoryCode);
    final when = delivery.exitAt ?? delivery.entryAt ?? delivery.decidedAt ?? delivery.requestedAt;

    return AppCard(
      onTap: onTap,
      accentTone: delivery.status == DeliveryStatus.pending ? StatusTone.warning : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              ToneIcon(icon: deliveryCategoryIcon(delivery.categoryCode), tone: delivery.status.tone),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(delivery.company, style: theme.textTheme.titleSmall, maxLines: 1, overflow: TextOverflow.ellipsis),
                    const SizedBox(height: AppSpacing.xxs),
                    Text(
                      '$category · ${delivery.flat.label} · ${delivery.agentName}',
                      style: theme.textTheme.bodySmall,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              // Shrinks instead of overflowing with long labels or large text.
              Flexible(child: StatusChip(label: delivery.status.label, tone: delivery.status.tone, dense: true)),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              Icon(Icons.schedule_rounded, size: AppSizes.iconXs, color: theme.colorScheme.onSurfaceVariant),
              const SizedBox(width: AppSpacing.xs),
              Expanded(child: Text(Formatters.smartDateTime(when), style: theme.textTheme.bodySmall)),
              if (delivery.packageCount > 1)
                Text(context.l10n.packagesCount(delivery.packageCount), style: theme.textTheme.bodySmall),
            ],
          ),
          if (actions != null) ...[
            const SizedBox(height: AppSpacing.md),
            actions!,
          ],
        ],
      ),
    );
  }
}

/// Resident response to a pending delivery.
class DeliveryDecisionButtons extends ConsumerWidget {
  const DeliveryDecisionButtons({super.key, required this.delivery});

  final Delivery delivery;

  Future<void> _act(BuildContext context, WidgetRef ref, Future<Delivery> Function(DeliveryActions) action, String done) async {
    try {
      await action(ref.read(deliveryActionsProvider));
      if (context.mounted) context.showMessage(done);
    } catch (error) {
      if (context.mounted) context.showError(error);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final busy = ref.watch(deliveryBusyProvider).contains(delivery.id);
    return Row(
      children: [
        Expanded(
          child: AppButton.outlined(
            key: ValueKey('reject-delivery-${delivery.id}'),
            label: context.l10n.reject,
            onPressed: busy
                ? null
                : () async {
                    final confirmed = await showConfirmDialog(
                      context,
                      title: context.l10n.rejectDeliveryQuestion,
                      message: context.l10n.rejectDeliveryMessage(delivery.company),
                      confirmLabel: context.l10n.reject,
                      destructive: true,
                    );
                    if (confirmed && context.mounted) {
                      await _act(context, ref, (a) => a.reject(delivery.id), context.l10n.deliveryRejected);
                    }
                  },
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: AppButton.tonal(
            key: ValueKey('gate-delivery-${delivery.id}'),
            label: context.l10n.atGate,
            onPressed: busy ? null : () => _act(context, ref, (a) => a.leaveAtGate(delivery.id), context.l10n.keptAtGateMessage),
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: AppButton(
            key: ValueKey('approve-delivery-${delivery.id}'),
            label: context.l10n.approve,
            isLoading: busy,
            onPressed: () => _act(context, ref, (a) => a.approve(delivery.id), context.l10n.deliveryApproved),
          ),
        ),
      ],
    );
  }
}

/// Guard entry / exit action for a delivery, or `null` when none applies.
class DeliveryGateAction extends ConsumerWidget {
  const DeliveryGateAction({super.key, required this.delivery, this.large = false});

  final Delivery delivery;
  final bool large;

  static bool appliesTo(Delivery delivery) =>
      delivery.status == DeliveryStatus.approved || delivery.status == DeliveryStatus.entered;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final busy = ref.watch(deliveryBusyProvider).contains(delivery.id);
    final isEntry = delivery.status == DeliveryStatus.approved;
    if (!appliesTo(delivery)) return const SizedBox.shrink();
    return AppButton(
      variant: isEntry ? AppButtonVariant.primary : AppButtonVariant.tonal,
      label: isEntry ? context.l10n.markEntry : context.l10n.markExit,
      icon: isEntry ? Icons.login_rounded : Icons.logout_rounded,
      size: large ? AppButtonSize.large : AppButtonSize.regular,
      isLoading: busy,
      onPressed: () async {
        try {
          final actions = ref.read(deliveryActionsProvider);
          await (isEntry ? actions.markEntry(delivery.id) : actions.markExit(delivery.id));
          if (context.mounted) context.showMessage(isEntry ? context.l10n.entryRecorded : context.l10n.exitRecorded);
        } catch (error) {
          if (context.mounted) context.showError(error);
        }
      },
    );
  }
}
