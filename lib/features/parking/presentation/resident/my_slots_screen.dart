import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/async_value_view.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/info_row.dart';
import '../../../../core/widgets/layout.dart';
import '../../../../core/widgets/loading_view.dart';
import '../../../../core/widgets/status_chip.dart';
import '../../../../core/widgets/status_tone.dart';
import '../../application/parking_providers.dart';
import '../../domain/parking_models.dart';
import '../shared/parking_ui.dart';
import '../shared/parking_widgets.dart';

/// Slots allocated to the resident's flats.
class MySlotsScreen extends ConsumerWidget {
  const MySlotsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final allocations = ref.watch(myParkingAllocationsProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('My parking slots')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push(AppRoutes.residentNewParkingRequest),
        icon: const Icon(Icons.add_road_rounded),
        label: const Text('Request a slot'),
      ),
      body: AsyncValueView<List<ParkingAllocation>>(
        value: allocations,
        onRetry: () => ref.invalidate(myParkingAllocationsProvider),
        loading: const SkeletonList(),
        data: (items) => RefreshIndicator(
          onRefresh: () => ref.refresh(myParkingAllocationsProvider.future),
          child: ContentContainer(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.lg, AppSpacing.lg, AppSpacing.fabClearance),
              children: [
                const ParkingDemoBanner(),
                if (items.isEmpty)
                  const SizedBox(
                    height: AppSizes.illustrationHeight + AppSpacing.huge,
                    child: EmptyState(
                      icon: Icons.local_parking_rounded,
                      title: 'No parking slot allotted',
                      message: 'Request a slot from the society office. You need an approved vehicle first.',
                    ),
                  )
                else
                  for (final allocation in items) ...[
                    _AllocationCard(allocation: allocation),
                    Gaps.md,
                  ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _AllocationCard extends StatelessWidget {
  const _AllocationCard({required this.allocation});

  final ParkingAllocation allocation;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final a = allocation;
    final types = a.slot.vehicleTypes.map((t) => t.label).join(', ');
    final validity = a.validUntil == null
        ? 'Permanent${a.validFrom == null ? '' : ' since ${Formatters.date(a.validFrom!)}'}'
        : '${a.validFrom == null ? 'Until' : '${Formatters.date(a.validFrom!)} –'} ${Formatters.date(a.validUntil!)}';
    return AppCard(
      key: ValueKey('allocation-${a.id}'),
      accentTone: a.status == AllocationStatus.suspended ? StatusTone.danger : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              ToneIcon(icon: Icons.local_parking_rounded, tone: a.status.tone, size: AppSizes.avatarLg - 8),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Slot ${a.slot.number}', style: theme.textTheme.titleLarge),
                    Text(
                      [a.slot.area.name, if (a.slot.area.level != null) 'Level ${a.slot.area.level}'].join(' · '),
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              StatusChip(label: a.status.label, tone: a.status.tone, dense: true),
            ],
          ),
          const Divider(height: AppSpacing.xl),
          InfoRow(icon: Icons.category_outlined, label: 'Allocation type', value: a.type.label),
          if (types.isNotEmpty) InfoRow(icon: Icons.directions_car_outlined, label: 'Vehicle type supported', value: types),
          InfoRow(
            icon: Icons.directions_car_filled_rounded,
            label: 'Assigned vehicle',
            value: a.vehicle == null
                ? 'Any vehicle of ${a.flat?.label ?? 'your flat'} with a permit'
                : '${a.vehicle!.displayNumber}${a.vehicle!.description.isEmpty ? '' : ' · ${a.vehicle!.description}'}',
          ),
          InfoRow(icon: Icons.event_available_rounded, label: 'Validity', value: validity),
          if (a.status == AllocationStatus.suspended)
            Text(
              'Suspended until the vehicle is approved again or reactivated.',
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.error),
            ),
        ],
      ),
    );
  }
}
