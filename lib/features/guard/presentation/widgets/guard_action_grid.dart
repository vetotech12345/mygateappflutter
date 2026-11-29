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
import '../../../../l10n/l10n.dart';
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
    final l10n = context.l10n;
    final actions = [
      QuickActionTile.large(
        icon: Icons.person_add_alt_1_rounded,
        label: l10n.actionNewVisitor,
        subtitle: l10n.actionNewVisitorSub,
        onTap: () => context.push(AppRoutes.guardNewVisitor),
      ),
      QuickActionTile.large(
        icon: Icons.logout_rounded,
        label: l10n.actionVisitorExit,
        subtitle: data == null ? l10n.actionVisitorExitSub : l10n.insideNowCount(data!.insideNowCount),
        tone: StatusTone.success,
        onTap: () => context.push(AppRoutes.guardVisitorsInside),
      ),
      QuickActionTile.large(
        icon: Icons.local_shipping_rounded,
        label: l10n.actionDelivery,
        subtitle: l10n.actionDeliverySub,
        tone: StatusTone.info,
        onTap: () => context.push(AppRoutes.guardNewDelivery),
      ),
      QuickActionTile.large(
        icon: Icons.cleaning_services_rounded,
        label: l10n.actionStaff,
        subtitle: l10n.actionStaffSub,
        tone: StatusTone.highlight,
        onTap: () => context.push(AppRoutes.guardStaff),
      ),
      QuickActionTile.large(
        icon: Icons.hourglass_top_rounded,
        label: l10n.actionApprovals,
        subtitle: l10n.actionApprovalsSub,
        tone: StatusTone.warning,
        badgeCount: data?.pendingApprovalCount ?? 0,
        onTap: () => context.push(AppRoutes.guardApprovals),
      ),
      QuickActionTile.large(
        key: const ValueKey('guard-alerts'),
        icon: Icons.emergency_share_rounded,
        label: l10n.actionAlerts,
        subtitle: openAlerts == 0 ? l10n.alertsNoneActive : l10n.alertsActiveNow(openAlerts),
        tone: StatusTone.danger,
        badgeCount: openAlerts,
        onTap: () => context.push(AppRoutes.guardAlerts),
      ),
      QuickActionTile.large(
        key: const ValueKey('guard-kid-passes'),
        icon: Icons.child_care_rounded,
        label: l10n.actionKidExit,
        subtitle: kidsOut + kidsReady == 0 ? l10n.kidNoPasses : l10n.kidReadyAndOut(kidsReady, kidsOut),
        tone: StatusTone.highlight,
        badgeCount: kidsOut,
        onTap: () => context.push(AppRoutes.guardKidPasses),
      ),
      QuickActionTile.large(
        key: const ValueKey('guard-gate-passes'),
        icon: Icons.inventory_2_rounded,
        label: l10n.actionGatePass,
        subtitle: gatePassesNow == 0 ? l10n.gatePassCheckItems : l10n.gatePassValidNow(gatePassesNow),
        tone: StatusTone.info,
        onTap: () => context.push(AppRoutes.guardGatePasses),
      ),
      QuickActionTile.large(
        icon: Icons.receipt_long_rounded,
        label: l10n.actionHistory,
        subtitle: l10n.actionHistorySub,
        tone: StatusTone.neutral,
        onTap: () => context.go(AppRoutes.guardHistory),
      ),
      if (parking) ...[
        QuickActionTile.large(
          key: const ValueKey('guard-vehicle-entry'),
          icon: Icons.directions_car_filled_rounded,
          label: l10n.actionVehicleEntry,
          subtitle: l10n.actionVehicleEntrySub,
          tone: StatusTone.primary,
          onTap: () => context.push(AppRoutes.guardVehicleEntry),
        ),
        QuickActionTile.large(
          key: const ValueKey('guard-parking'),
          icon: Icons.local_parking_rounded,
          label: l10n.actionParking,
          subtitle: l10n.actionParkingSub,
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
