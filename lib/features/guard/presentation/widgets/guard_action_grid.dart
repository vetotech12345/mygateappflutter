import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/widgets/quick_action_tile.dart';
import '../../../../core/widgets/status_tone.dart';
import '../../../alerts/application/emergency_alert_providers.dart';
import '../../../gate_pass/application/gate_pass_providers.dart';
import '../../../gate_pass/domain/gate_pass.dart';
import '../../../kid_pass/application/kid_pass_providers.dart';
import '../../../kid_pass/domain/kid_exit_pass.dart';
import '../../../parking/application/parking_providers.dart';
import '../../domain/guard_dashboard.dart';

/// Large, high-contrast action tiles for fast use at the gate.
class GuardActionGrid extends ConsumerWidget {
  const GuardActionGrid({super.key, this.data});

  final GuardDashboard? data;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final parking = ref.watch(parkingAvailableProvider);
    final openAlerts = ref.watch(activeAlertsProvider).value?.length ?? 0;
    final kidPasses = ref.watch(currentKidPassesProvider).value ?? const <KidExitPass>[];
    final now = DateTime.now();
    final kidsOut = kidPasses.where((p) => p.status == KidPassStatus.exited).length;
    final kidsReady = kidPasses.where((p) => p.canExitAt(now)).length;
    final gatePassesNow = (ref.watch(currentGatePassesProvider).value ?? const <GatePass>[]).where((p) => p.canExitAt(now)).length;
    final actions = [
      QuickActionTile.large(
        icon: Icons.person_add_alt_1_rounded,
        label: 'New Visitor Entry',
        subtitle: 'Register and request approval',
        onTap: () => context.push(AppRoutes.guardNewVisitor),
      ),
      QuickActionTile.large(
        icon: Icons.logout_rounded,
        label: 'Visitor Exit',
        subtitle: data == null ? 'Record departures' : '${data!.insideNowCount} inside now',
        tone: StatusTone.success,
        onTap: () => context.push(AppRoutes.guardVisitorsInside),
      ),
      QuickActionTile.large(
        icon: Icons.local_shipping_rounded,
        label: 'Delivery Entry',
        subtitle: 'Food, courier, parcels',
        tone: StatusTone.info,
        onTap: () => context.push(AppRoutes.guardNewDelivery),
      ),
      QuickActionTile.large(
        icon: Icons.cleaning_services_rounded,
        label: 'Domestic Help Entry',
        subtitle: 'Check staff in or out',
        tone: StatusTone.highlight,
        onTap: () => context.push(AppRoutes.guardStaff),
      ),
      QuickActionTile.large(
        icon: Icons.hourglass_top_rounded,
        label: 'Pending Approvals',
        subtitle: 'Waiting for residents',
        tone: StatusTone.warning,
        badgeCount: data?.pendingApprovalCount ?? 0,
        onTap: () => context.push(AppRoutes.guardApprovals),
      ),
      QuickActionTile.large(
        key: const ValueKey('guard-alerts'),
        icon: Icons.emergency_share_rounded,
        label: 'Emergency Alerts',
        subtitle: openAlerts == 0 ? 'None active' : '$openAlerts active now',
        tone: StatusTone.danger,
        badgeCount: openAlerts,
        onTap: () => context.push(AppRoutes.guardAlerts),
      ),
      QuickActionTile.large(
        key: const ValueKey('guard-kid-passes'),
        icon: Icons.child_care_rounded,
        label: 'Kid Exit',
        subtitle: kidsOut + kidsReady == 0 ? 'No passes right now' : '$kidsReady can leave · $kidsOut out',
        tone: StatusTone.highlight,
        badgeCount: kidsOut,
        onTap: () => context.push(AppRoutes.guardKidPasses),
      ),
      QuickActionTile.large(
        key: const ValueKey('guard-gate-passes'),
        icon: Icons.inventory_2_rounded,
        label: 'Gate Pass',
        subtitle: gatePassesNow == 0 ? 'Check items going out' : '$gatePassesNow valid now',
        tone: StatusTone.info,
        onTap: () => context.push(AppRoutes.guardGatePasses),
      ),
      QuickActionTile.large(
        icon: Icons.receipt_long_rounded,
        label: 'Entry History',
        subtitle: 'Visitors, deliveries, staff',
        tone: StatusTone.neutral,
        onTap: () => context.go(AppRoutes.guardHistory),
      ),
      if (parking) ...[
        QuickActionTile.large(
          key: const ValueKey('guard-vehicle-entry'),
          icon: Icons.directions_car_filled_rounded,
          label: 'Vehicle Entry',
          subtitle: 'Verify and record vehicles',
          tone: StatusTone.primary,
          onTap: () => context.push(AppRoutes.guardVehicleEntry),
        ),
        QuickActionTile.large(
          key: const ValueKey('guard-parking'),
          icon: Icons.local_parking_rounded,
          label: 'Vehicles & Parking',
          subtitle: 'Exit, sessions, availability',
          tone: StatusTone.success,
          onTap: () => context.push(AppRoutes.guardParking),
        ),
      ],
    ];
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth > AppSizes.maxContentWidth - AppSpacing.huge ? 3 : 2;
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
