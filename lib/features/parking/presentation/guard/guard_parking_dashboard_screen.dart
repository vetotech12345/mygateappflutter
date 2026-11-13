import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/async_value_view.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/layout.dart';
import '../../../../core/widgets/loading_view.dart';
import '../../../../core/widgets/quick_action_tile.dart';
import '../../../../core/widgets/section_header.dart';
import '../../../../core/widgets/stat_tile.dart';
import '../../../../core/widgets/status_chip.dart';
import '../../../../core/widgets/status_tone.dart';
import '../../application/parking_providers.dart';
import '../../domain/guard_parking.dart';
import '../../domain/parking_common.dart';
import '../../domain/parking_models.dart';
import '../shared/parking_ui.dart';
import '../shared/parking_widgets.dart';
import 'guard_parking_gate.dart';

/// Guard vehicle dashboard: who is inside, today's movements, availability.
class GuardParkingDashboardScreen extends ConsumerWidget {
  const GuardParkingDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return GuardParkingGate(
      title: 'Vehicles & parking',
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Vehicles & parking'),
          actions: [
            IconButton(
              tooltip: 'Search vehicles',
              icon: const Icon(Icons.search_rounded),
              onPressed: () => context.push(AppRoutes.guardVehicleSearch),
            ),
          ],
        ),
        body: RefreshIndicator(
          onRefresh: () => ref.refresh(guardParkingDashboardProvider.future),
          child: ContentContainer(
            child: ListView(
              padding: AppSpacing.screenPadding,
              children: [
                const ParkingDemoBanner(),
                const OffDutyBanner(),
                const SectionHeader(title: 'Vehicle actions'),
                const GuardVehicleActions(),
                Gaps.xl,
                AsyncValueView<GuardParkingDashboard>(
                  value: ref.watch(guardParkingDashboardProvider),
                  onRetry: () => ref.invalidate(guardParkingDashboardProvider),
                  loading: const SizedBox(height: AppSizes.illustrationHeight, child: LoadingView()),
                  data: (data) => _DashboardBody(data: data),
                ),
                Gaps.xl,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DashboardBody extends StatelessWidget {
  const _DashboardBody({required this.data});

  final GuardParkingDashboard data;

  @override
  Widget build(BuildContext context) {
    String sessions(SessionScope scope) =>
        Uri(path: AppRoutes.guardParkingSessions, queryParameters: {'scope': scope.name}).toString();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SectionHeader(title: 'Today'),
        StatGrid(minTileWidth: AppSizes.statTileMinWidthCompact, children: [
          StatTile(
            icon: Icons.local_parking_rounded,
            value: '${data.vehiclesInside}',
            label: 'Vehicles inside',
            tone: StatusTone.primary,
            onTap: () => context.push(sessions(SessionScope.active)),
          ),
          StatTile(
            icon: Icons.login_rounded,
            value: '${data.todayEntries}',
            label: "Today's entries",
            tone: StatusTone.success,
            onTap: () => context.push(sessions(SessionScope.history)),
          ),
          StatTile(
            icon: Icons.logout_rounded,
            value: '${data.todayExits}',
            label: "Today's exits",
            tone: StatusTone.neutral,
            onTap: () => context.push(sessions(SessionScope.history)),
          ),
          StatTile(
            icon: Icons.people_alt_rounded,
            value: '${data.visitorVehiclesWaiting}',
            label: 'Visitor vehicles expected',
            tone: StatusTone.info,
            onTap: () => context.push(AppRoutes.guardVehicleEntry),
          ),
          StatTile(
            icon: Icons.local_parking_outlined,
            value: '${data.availableSlots}/${data.totalSlots}',
            label: 'Slots free',
            tone: StatusTone.success,
            onTap: () => context.push(AppRoutes.guardParkingAvailability),
          ),
          StatTile(
            icon: Icons.pending_actions_rounded,
            value: '${data.pendingRequests}',
            label: 'Pending parking requests',
            tone: StatusTone.warning,
          ),
          StatTile(
            icon: Icons.payments_rounded,
            value: '${data.activePaidSessions}',
            label: 'Paid sessions',
            tone: StatusTone.highlight,
            onTap: () => context.push(Uri(
              path: AppRoutes.guardParkingSessions,
              queryParameters: {'scope': SessionScope.active.name, 'paid': 'true'},
            ).toString()),
          ),
          StatTile(
            icon: Icons.timer_off_rounded,
            value: '${data.overstayCount}',
            label: 'Overstays',
            tone: StatusTone.danger,
            onTap: () => context.push(sessions(SessionScope.overstay)),
          ),
        ]),
        Gaps.xxl,
        SectionHeader(
          title: 'Parking availability',
          actionLabel: 'Slot map',
          onAction: () => context.push(AppRoutes.guardParkingAvailability),
        ),
        for (final area in data.areas) ...[
          AreaAvailabilityTile(area: area, onTap: () => context.push(AppRoutes.guardParkingAvailability)),
          Gaps.sm,
        ],
        Gaps.xl,
        SectionHeader(
          title: 'Recent vehicle movements',
          actionLabel: 'All sessions',
          onAction: () => context.push(sessions(SessionScope.history)),
        ),
        if (data.recentSessions.isEmpty)
          const EmptyState(icon: Icons.local_parking_rounded, title: 'No vehicle movements yet', compact: true)
        else
          for (final session in data.recentSessions) ...[
            ParkingSessionCard(
              session: session,
              onTap: () => context.push(AppRoutes.guardParkingSession(session.id)),
            ),
            Gaps.md,
          ],
      ],
    );
  }
}

/// Large gate actions for vehicles.
class GuardVehicleActions extends StatelessWidget {
  const GuardVehicleActions({super.key});

  @override
  Widget build(BuildContext context) {
    final actions = [
      QuickActionTile.large(
        icon: Icons.login_rounded,
        label: 'Vehicle Entry',
        subtitle: 'Verify, then record entry',
        tone: StatusTone.primary,
        onTap: () => context.push(AppRoutes.guardVehicleEntry),
      ),
      QuickActionTile.large(
        icon: Icons.logout_rounded,
        label: 'Vehicle Exit',
        subtitle: 'Charges and exit',
        tone: StatusTone.success,
        onTap: () => context.push(AppRoutes.guardVehicleExit),
      ),
      QuickActionTile.large(
        icon: Icons.search_rounded,
        label: 'Search Vehicle',
        subtitle: 'Number, flat, slot, permit',
        tone: StatusTone.info,
        onTap: () => context.push(AppRoutes.guardVehicleSearch),
      ),
      QuickActionTile.large(
        icon: Icons.apartment_rounded,
        label: 'Society Vehicles',
        subtitle: 'Society, staff, service',
        tone: StatusTone.neutral,
        onTap: () => context.push(
          Uri(path: AppRoutes.guardVehicleSearch, queryParameters: {'category': VehicleCategory.society.name}).toString(),
        ),
      ),
    ];
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth > AppSizes.maxContentWidth - AppSpacing.huge ? 4 : 2;
        final width = (constraints.maxWidth - AppSpacing.md * (columns - 1)) / columns;
        return Wrap(
          spacing: AppSpacing.md,
          runSpacing: AppSpacing.md,
          children: [for (final action in actions) SizedBox(width: width, child: action)],
        );
      },
    );
  }
}

/// One parking area with its live occupancy.
class AreaAvailabilityTile extends StatelessWidget {
  const AreaAvailabilityTile({super.key, required this.area, this.onTap});

  final ParkingArea area;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tone = area.availableSlots == 0
        ? StatusTone.danger
        : area.occupancy > 0.8
            ? StatusTone.warning
            : StatusTone.success;
    final colors = tone.resolve(context);
    return AppCard(
      key: ValueKey('area-${area.id}'),
      onTap: onTap,
      padding: AppSpacing.cardPaddingCompact,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              ToneIcon(icon: area.usage.icon, tone: area.usage.tone, size: AppSizes.avatarSm),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(area.name, style: theme.textTheme.titleSmall),
                    Text(
                      [area.usage.label, if (area.level != null) 'Level ${area.level}'].join(' · '),
                      style: theme.textTheme.bodySmall,
                    ),
                    if (area.isReserved)
                      const Padding(
                        padding: EdgeInsets.only(top: AppSpacing.xs),
                        child: StatusChip(
                          label: 'Reserved',
                          tone: StatusTone.warning,
                          icon: Icons.lock_outline_rounded,
                          dense: true,
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Text('${area.availableSlots}/${area.totalSlots} free', style: theme.textTheme.labelLarge?.copyWith(color: colors.solid)),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Semantics(
            label: '${area.name}: ${area.availableSlots} of ${area.totalSlots} slots free',
            child: ClipRRect(
              borderRadius: AppRadius.pillAll,
              child: LinearProgressIndicator(
                value: area.occupancy,
                minHeight: AppSpacing.sm,
                color: colors.solid,
                backgroundColor: colors.background,
              ),
            ),
          ),
          if (area.notes != null) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(area.notes!, style: theme.textTheme.bodySmall),
          ],
        ],
      ),
    );
  }
}
