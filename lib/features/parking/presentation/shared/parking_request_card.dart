import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/app_spacing.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../core/widgets/dialogs.dart';
import '../../../../core/widgets/status_chip.dart';
import '../../application/parking_providers.dart';
import '../../domain/parking_models.dart';
import 'parking_ui.dart';
import 'parking_widgets.dart';

/// A parking request or visitor booking with its decision.
class ParkingRequestCard extends ConsumerWidget {
  const ParkingRequestCard({super.key, required this.request});

  final ParkingRequest request;

  bool get _cancellable {
    final r = request;
    if (r.status == ParkingRequestStatus.pending) return true;
    final arrival = r.visitor?.expectedArrival;
    return r.status == ParkingRequestStatus.approved &&
        r.type == ParkingRequestType.visitorSlot &&
        arrival != null &&
        arrival.isAfter(DateTime.now());
  }

  Future<void> _cancel(BuildContext context, WidgetRef ref) async {
    final confirmed = await showConfirmDialog(
      context,
      title: 'Cancel ${request.referenceNumber}?',
      message: request.type == ParkingRequestType.visitorSlot
          ? 'The booked slot is released for other visitors.'
          : 'The society office will stop processing this request.',
      confirmLabel: 'Cancel request',
      cancelLabel: 'Keep it',
      destructive: true,
    );
    if (!confirmed || !context.mounted) return;
    try {
      await ref.read(parkingActionsProvider).cancelRequest(request.id);
      if (context.mounted) context.showMessage('${request.referenceNumber} cancelled.');
    } catch (error) {
      if (context.mounted) context.showError(error);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final r = request;
    final busy = ref.watch(parkingBusyProvider).contains('request-${r.id}');
    final visitor = r.visitor;
    final number = r.displayVehicleNumber;
    final period = visitor != null
        ? '${Formatters.smartDateTime(visitor.expectedArrival)} – ${Formatters.time(visitor.expectedDeparture)}'
        : [
            if (r.validFrom != null) 'From ${Formatters.date(r.validFrom!)}',
            if (r.validUntil != null) 'until ${Formatters.date(r.validUntil!)}',
          ].join(' ');
    return AppCard(
      key: ValueKey('request-${r.id}'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              ToneIcon(icon: r.type.icon, tone: r.status.tone),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(visitor == null ? r.type.label : 'Visitor parking · ${visitor.name}', style: theme.textTheme.titleSmall),
                    Text('${r.referenceNumber} · ${r.flat.label} · ${Formatters.relative(r.createdAt)}',
                        style: theme.textTheme.bodySmall),
                  ],
                ),
              ),
              StatusChip(label: r.status.label, tone: r.status.tone, dense: true),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              if (number != null) VehiclePlate(number: number),
              if (r.vehicleType != null) Text(r.vehicleType!.label, style: theme.textTheme.bodySmall),
            ],
          ),
          if (period.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.sm),
            Text(period, style: theme.textTheme.bodyMedium),
          ],
          if (r.reason != null && r.reason!.isNotEmpty && visitor == null)
            Text('“${r.reason}”', style: theme.textTheme.bodySmall),
          if (r.assignedSlot != null) ...[
            const SizedBox(height: AppSpacing.sm),
            Row(
              children: [
                Icon(Icons.local_parking_rounded, size: AppSizes.iconSm, color: theme.colorScheme.primary),
                const SizedBox(width: AppSpacing.xs),
                Expanded(child: Text('Slot ${r.assignedSlot!.label}', style: theme.textTheme.titleSmall)),
              ],
            ),
          ],
          if (r.quote != null)
            Text('Estimated ${r.quote!.total.format()} (server estimate)', style: theme.textTheme.bodySmall),
          if (r.decisionRemarks != null) ...[
            const SizedBox(height: AppSpacing.sm),
            Text(r.decisionRemarks!, style: theme.textTheme.bodySmall),
          ],
          if (r.decidedBy != null && r.decidedAt != null)
            Text('${r.status.label} by ${r.decidedBy} · ${Formatters.smartDateTime(r.decidedAt!)}',
                style: theme.textTheme.bodySmall),
          if (_cancellable) ...[
            const SizedBox(height: AppSpacing.sm),
            Align(
              alignment: Alignment.centerRight,
              child: AppButton.text(
                key: ValueKey('cancel-${r.id}'),
                label: 'Cancel',
                icon: Icons.close_rounded,
                isLoading: busy,
                onPressed: () => _cancel(context, ref),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
