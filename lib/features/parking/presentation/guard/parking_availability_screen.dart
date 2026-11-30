import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../l10n/l10n.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/widgets/async_value_view.dart';
import '../../../../core/widgets/layout.dart';
import '../../../../core/widgets/loading_view.dart';
import '../../../../core/widgets/status_tone.dart';
import '../../../vehicles/domain/vehicle_number.dart';
import '../../application/parking_providers.dart';
import '../../domain/guard_parking.dart';
import '../../domain/parking_models.dart';
import '../shared/parking_ui.dart';
import '../shared/parking_widgets.dart';
import 'guard_parking_dashboard_screen.dart';
import 'guard_parking_gate.dart';

/// Live availability per area, with a slot map for each.
class ParkingAvailabilityScreen extends ConsumerWidget {
  const ParkingAvailabilityScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return GuardParkingGate(
      title: CurrentStrings.value.parkingAvailability,
      child: Scaffold(
        appBar: AppBar(title: Text(context.l10n.parkingAvailability)),
        body: AsyncValueView<GuardParkingDashboard>(
          value: ref.watch(guardParkingDashboardProvider),
          onRetry: () => ref.invalidate(guardParkingDashboardProvider),
          loading: const SkeletonList(),
          data: (data) => RefreshIndicator(
            onRefresh: () => ref.refresh(guardParkingDashboardProvider.future),
            child: ContentContainer(
              child: ListView(
                padding: AppSpacing.screenPadding,
                children: [
                  const ParkingDemoBanner(),
                  Text(
                    '${data.availableSlots} of ${data.totalSlots} slots free · tap an area for its slot map',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  Gaps.md,
                  for (final area in data.areas) ...[
                    AreaAvailabilityTile(area: area, onTap: () => _showSlots(context, area)),
                    Gaps.sm,
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _showSlots(BuildContext context, ParkingArea area) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _SlotMapSheet(area: area),
    );
  }
}

class _SlotMapSheet extends ConsumerWidget {
  const _SlotMapSheet({required this.area});

  final ParkingArea area;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final slots = ref.watch(parkingSlotsProvider(area.id));
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.65,
      maxChildSize: 0.92,
      builder: (context, controller) => ListView(
        controller: controller,
        padding: const EdgeInsets.fromLTRB(AppSpacing.lg, 0, AppSpacing.lg, AppSpacing.xl),
        children: [
          Text(area.name, style: theme.textTheme.titleLarge),
          Text([area.usage.label, if (area.level != null) CurrentStrings.value.levelValue('${area.level}')].join(' · '), style: theme.textTheme.bodySmall),
          Gaps.md,
          Wrap(
            spacing: AppSpacing.md,
            runSpacing: AppSpacing.xs,
            children: [
              for (final status in ParkingSlotStatus.values) _Legend(status: status),
            ],
          ),
          Gaps.lg,
          AsyncValueView<List<ParkingSlot>>(
            value: slots,
            onRetry: () => ref.invalidate(parkingSlotsProvider(area.id)),
            loading: const LoadingView(),
            data: (items) => Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: [for (final slot in items) _SlotTile(slot: slot)],
            ),
          ),
        ],
      ),
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend({required this.status});

  final ParkingSlotStatus status;

  @override
  Widget build(BuildContext context) {
    final colors = status.tone.resolve(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: AppSpacing.md,
          height: AppSpacing.md,
          decoration: BoxDecoration(color: colors.background, border: Border.all(color: colors.solid), borderRadius: AppRadius.smAll),
        ),
        const SizedBox(width: AppSpacing.xs),
        Text(status.label, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}

class _SlotTile extends StatelessWidget {
  const _SlotTile({required this.slot});

  final ParkingSlot slot;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = slot.status.tone.resolve(context);
    final occupant = slot.occupiedBy;
    return Semantics(
      label: '${CurrentStrings.value.slotNumber(slot.number)}, ${slot.status.label}${occupant == null ? '' : ', ${VehicleNumber.display(occupant)}'}',
      excludeSemantics: true,
      child: Container(
        width: 92,
        padding: const EdgeInsets.all(AppSpacing.sm),
        decoration: BoxDecoration(
          color: colors.background,
          borderRadius: AppRadius.mdAll,
          border: Border.all(color: colors.solid.withValues(alpha: 0.6)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(slot.number, style: theme.textTheme.labelLarge?.copyWith(color: colors.foreground)),
                ),
                Icon(vehicleTypeIcon(slot.vehicleTypes.firstOrNull), size: AppSizes.iconXs, color: colors.foreground),
              ],
            ),
            Text(
              occupant == null ? slot.status.label : VehicleNumber.display(occupant),
              style: theme.textTheme.labelSmall?.copyWith(color: colors.foreground),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}
