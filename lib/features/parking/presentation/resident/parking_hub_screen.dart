import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/widgets/async_value_view.dart';
import '../../../../core/widgets/layout.dart';
import '../../../../core/widgets/loading_view.dart';
import '../../../../core/widgets/quick_action_tile.dart';
import '../../../../core/widgets/section_header.dart';
import '../../../../core/widgets/stat_tile.dart';
import '../../../../core/widgets/status_tone.dart';
import '../../application/parking_providers.dart';
import '../../domain/parking_models.dart';
import '../shared/parking_widgets.dart';

/// Resident parking home: summary, alerts and every parking feature.
class ParkingHubScreen extends ConsumerWidget {
  const ParkingHubScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summary = ref.watch(parkingSummaryProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Parking & vehicles'),
        actions: [
          IconButton(
            tooltip: 'Society & parking rules',
            icon: const Icon(Icons.apartment_rounded),
            onPressed: () => context.push(AppRoutes.residentSociety),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => ref.refresh(parkingSummaryProvider.future),
        child: ContentContainer(
          child: ListView(
            padding: AppSpacing.screenPadding,
            children: [
              const ParkingDemoBanner(),
              AsyncValueView<ParkingSummary>(
                value: summary,
                onRetry: () => ref.invalidate(parkingSummaryProvider),
                loading: const SizedBox(height: AppSizes.illustrationHeight, child: LoadingView()),
                data: (data) => _SummaryBody(summary: data),
              ),
              Gaps.xl,
              const SectionHeader(title: 'Manage'),
              const _HubActions(),
              Gaps.xl,
            ],
          ),
        ),
      ),
    );
  }
}

class _SummaryBody extends StatelessWidget {
  const _SummaryBody({required this.summary});

  final ParkingSummary summary;

  @override
  Widget build(BuildContext context) {
    final s = summary;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (s.alerts.isNotEmpty) ...[
          SectionHeader(title: 'Alerts', subtitle: '${s.alerts.length} need your attention'),
          for (final alert in s.alerts) ...[
            ParkingAlertCard(alert: alert, onTap: () => _openAlert(context, alert)),
            Gaps.sm,
          ],
          Gaps.lg,
        ],
        const SectionHeader(title: 'At a glance'),
        StatGrid(children: [
          StatTile(
            icon: Icons.directions_car_filled_rounded,
            value: '${s.approvedVehicleCount}/${s.vehicleCount}',
            label: s.pendingVehicleCount > 0 ? 'Approved vehicles · ${s.pendingVehicleCount} pending' : 'Approved vehicles',
            onTap: () => context.push(AppRoutes.residentVehicles),
          ),
          StatTile(
            icon: Icons.local_parking_rounded,
            value: '${s.activeAllocationCount}',
            label: 'Active parking slots',
            tone: StatusTone.success,
            onTap: () => context.push(AppRoutes.residentParkingSlots),
          ),
          StatTile(
            icon: Icons.pending_actions_rounded,
            value: '${s.pendingRequestCount}',
            label: 'Pending requests',
            tone: StatusTone.warning,
            onTap: () => context.push(AppRoutes.residentParkingRequests),
          ),
          StatTile(
            icon: Icons.confirmation_number_rounded,
            value: '${s.activePermitCount}',
            label: 'Valid permits',
            tone: StatusTone.info,
            onTap: () => context.push(AppRoutes.residentParkingPermits),
          ),
          StatTile(
            icon: Icons.people_alt_rounded,
            value: '${s.visitorVehiclesInside}',
            label: 'Visitor vehicles inside',
            tone: StatusTone.highlight,
            onTap: () => context.push(AppRoutes.residentVisitorParking),
          ),
          StatTile(
            icon: Icons.payments_rounded,
            value: s.unpaidAmount.format(),
            label: 'Parking dues',
            tone: s.unpaidAmount.isPositive ? StatusTone.danger : StatusTone.neutral,
            onTap: () => context.push(AppRoutes.residentPaidParking),
          ),
        ]),
      ],
    );
  }

  void _openAlert(BuildContext context, ParkingAlert alert) {
    final route = switch (alert.type) {
      ParkingAlertType.permitExpiring => AppRoutes.residentParkingPermits,
      ParkingAlertType.overstay => alert.referenceId == null
          ? AppRoutes.residentParkingHistory
          : AppRoutes.residentParkingSession(alert.referenceId!),
      ParkingAlertType.paymentDue => AppRoutes.residentPaidParking,
      ParkingAlertType.requestUpdate => AppRoutes.residentParkingRequests,
      ParkingAlertType.vehicleUpdate =>
        alert.referenceId == null ? AppRoutes.residentVehicles : AppRoutes.residentVehicle(alert.referenceId!),
      ParkingAlertType.general => null,
    };
    if (route != null) context.push(route);
  }
}

class _HubActions extends StatelessWidget {
  const _HubActions();

  @override
  Widget build(BuildContext context) {
    final actions = [
      QuickActionTile(
        icon: Icons.directions_car_filled_rounded,
        label: 'My Vehicles',
        onTap: () => context.push(AppRoutes.residentVehicles),
      ),
      QuickActionTile(
        icon: Icons.local_parking_rounded,
        label: 'My Slots',
        tone: StatusTone.success,
        onTap: () => context.push(AppRoutes.residentParkingSlots),
      ),
      QuickActionTile(
        icon: Icons.people_alt_rounded,
        label: 'Visitor Parking',
        tone: StatusTone.info,
        onTap: () => context.push(AppRoutes.residentVisitorParking),
      ),
      QuickActionTile(
        icon: Icons.payments_rounded,
        label: 'Paid Parking',
        tone: StatusTone.highlight,
        onTap: () => context.push(AppRoutes.residentPaidParking),
      ),
      QuickActionTile(
        icon: Icons.pending_actions_rounded,
        label: 'Requests',
        tone: StatusTone.warning,
        onTap: () => context.push(AppRoutes.residentParkingRequests),
      ),
      QuickActionTile(
        icon: Icons.confirmation_number_rounded,
        label: 'Permits',
        tone: StatusTone.info,
        onTap: () => context.push(AppRoutes.residentParkingPermits),
      ),
      QuickActionTile(
        icon: Icons.history_rounded,
        label: 'History',
        tone: StatusTone.neutral,
        onTap: () => context.push(AppRoutes.residentParkingHistory),
      ),
      QuickActionTile(
        icon: Icons.rule_rounded,
        label: 'Society Rules',
        tone: StatusTone.neutral,
        onTap: () => context.push(AppRoutes.residentSociety),
      ),
    ];
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.md, horizontal: AppSpacing.xs),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final columns = constraints.maxWidth > AppSizes.maxContentWidth - AppSpacing.huge ? 8 : 4;
            final width = constraints.maxWidth / columns;
            return Wrap(
              runSpacing: AppSpacing.sm,
              children: [for (final action in actions) SizedBox(width: width, child: action)],
            );
          },
        ),
      ),
    );
  }
}
