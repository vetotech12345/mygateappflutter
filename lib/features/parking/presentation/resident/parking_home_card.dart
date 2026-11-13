import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/error_view.dart';
import '../../../../core/widgets/section_header.dart';
import '../../../../core/widgets/status_chip.dart';
import '../../../../core/widgets/status_tone.dart';
import '../../application/parking_providers.dart';
import '../../domain/parking_models.dart';
import '../shared/parking_ui.dart';

/// Parking section of the resident dashboard. Hidden when the connected
/// backend does not offer parking.
class ResidentParkingCard extends ConsumerWidget {
  const ResidentParkingCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!ref.watch(parkingAvailableProvider)) return const SizedBox.shrink();
    final summary = ref.watch(parkingSummaryProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(
          title: 'Parking & vehicles',
          actionLabel: 'Open',
          onAction: () => context.push(AppRoutes.residentParking),
        ),
        summary.when(
          skipLoadingOnRefresh: true,
          skipLoadingOnReload: true,
          loading: () => const AppCard(child: LinearProgressIndicator()),
          error: (error, _) => Card(
            child: ErrorView(error: error, compact: true, onRetry: () => ref.invalidate(parkingSummaryProvider)),
          ),
          data: (data) => _Summary(summary: data),
        ),
        const SizedBox(height: AppSpacing.xxl),
      ],
    );
  }
}

class _Summary extends StatelessWidget {
  const _Summary({required this.summary});

  final ParkingSummary summary;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final s = summary;
    final alert = s.alerts.isEmpty ? null : s.alerts.first;
    Widget metric(String value, String label, IconData icon, StatusTone tone) => Expanded(
          child: Column(
            children: [
              Icon(icon, color: tone.resolve(context).solid, size: AppSizes.iconMd),
              const SizedBox(height: AppSpacing.xs),
              Text(value, style: theme.textTheme.titleMedium),
              Text(label, style: theme.textTheme.bodySmall, textAlign: TextAlign.center, maxLines: 2),
            ],
          ),
        );
    return AppCard(
      key: const ValueKey('resident-parking-card'),
      onTap: () => context.push(AppRoutes.residentParking),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              metric('${s.approvedVehicleCount}', 'Vehicles', Icons.directions_car_filled_rounded, StatusTone.primary),
              metric('${s.activeAllocationCount}', 'Slots', Icons.local_parking_rounded, StatusTone.success),
              metric('${s.pendingRequestCount}', 'Requests', Icons.pending_actions_rounded, StatusTone.warning),
              metric(s.unpaidAmount.format(), 'Dues', Icons.payments_rounded,
                  s.unpaidAmount.isPositive ? StatusTone.danger : StatusTone.neutral),
            ],
          ),
          if (alert != null) ...[
            const Divider(height: AppSpacing.xl),
            Row(
              children: [
                Icon(alert.type.icon, color: alert.severity.tone.resolve(context).solid, size: AppSizes.iconMd),
                const SizedBox(width: AppSpacing.sm),
                Expanded(child: Text(alert.title, style: theme.textTheme.bodyMedium, maxLines: 2, overflow: TextOverflow.ellipsis)),
                if (s.alerts.length > 1)
                  StatusChip(label: '+${s.alerts.length - 1}', tone: alert.severity.tone, dense: true),
              ],
            ),
          ],
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              ActionChip(
                avatar: const Icon(Icons.people_alt_outlined, size: AppSizes.iconSm),
                label: const Text('Visitor parking'),
                onPressed: () => context.push(AppRoutes.residentNewVisitorParking),
              ),
              ActionChip(
                avatar: const Icon(Icons.directions_car_outlined, size: AppSizes.iconSm),
                label: const Text('My vehicles'),
                onPressed: () => context.push(AppRoutes.residentVehicles),
              ),
              ActionChip(
                avatar: const Icon(Icons.history_rounded, size: AppSizes.iconSm),
                label: const Text('History'),
                onPressed: () => context.push(AppRoutes.residentParkingHistory),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
