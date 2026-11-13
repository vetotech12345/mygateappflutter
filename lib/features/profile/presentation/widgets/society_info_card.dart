import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/widgets/info_row.dart';
import '../../../../core/widgets/status_chip.dart';
import '../../../../core/widgets/status_tone.dart';
import '../../../auth/domain/app_user.dart';

/// Society / flat (resident) or gate (guard) details as verified by the
/// backend. Read-only for the user.
class SocietyInfoCard extends StatelessWidget {
  const SocietyInfoCard({super.key, required this.user});

  final AppUser user;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final resident = user.resident;
    final guard = user.guard;
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.lg, AppSpacing.sm),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(child: Text(resident != null ? 'Society & flat' : 'Assignment', style: theme.textTheme.titleSmall)),
                const StatusChip(label: 'Verified', tone: StatusTone.success, icon: Icons.verified_rounded, dense: true),
              ],
            ),
            const SizedBox(height: AppSpacing.xs),
            if (user.society != null)
              InfoRow(
                icon: Icons.apartment_rounded,
                label: 'Society',
                value: [user.society!.name, ?user.society!.city].join(', '),
              ),
            if (resident != null) ...[
              InfoRow(icon: Icons.domain_rounded, label: 'Tower / wing', value: resident.primaryFlat.towerLabel),
              InfoRow(
                icon: Icons.door_front_door_outlined,
                label: resident.flats.length > 1 ? 'Flats' : 'Flat',
                value: resident.flats.map((f) => f.label).join(', '),
              ),
              InfoRow(
                icon: Icons.badge_outlined,
                label: 'Occupancy',
                value: resident.occupancy == OccupancyType.owner ? 'Owner' : 'Tenant',
              ),
            ],
            if (guard != null) ...[
              InfoRow(icon: Icons.sensor_door_outlined, label: 'Assigned gate', value: guard.gate.name),
              if (guard.shiftLabel != null) InfoRow(icon: Icons.schedule_rounded, label: 'Shift', value: guard.shiftLabel!),
            ],
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                key: const ValueKey('open-society-details'),
                onPressed: () => context.push(AppRoutes.societyFor(user.role)),
                icon: Icon(user.hasMultipleSocieties ? Icons.swap_horiz_rounded : Icons.apartment_rounded),
                label: Text(user.hasMultipleSocieties ? 'Society details & switch society' : 'Society details & parking rules'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
