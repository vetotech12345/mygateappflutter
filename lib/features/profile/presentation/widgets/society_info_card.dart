import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../l10n/l10n.dart';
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
                Expanded(child: Text(resident != null ? context.l10n.societyAndFlat : context.l10n.assignment, style: theme.textTheme.titleSmall)),
                StatusChip(label: context.l10n.verified, tone: StatusTone.success, icon: Icons.verified_rounded, dense: true),
              ],
            ),
            const SizedBox(height: AppSpacing.xs),
            if (user.society != null)
              InfoRow(
                icon: Icons.apartment_rounded,
                label: context.l10n.society,
                value: [user.society!.name, ?user.society!.city].join(', '),
              ),
            if (resident != null) ...[
              InfoRow(icon: Icons.domain_rounded, label: context.l10n.towerWing, value: resident.primaryFlat.towerLabel),
              InfoRow(
                icon: Icons.door_front_door_outlined,
                label: resident.flats.length > 1 ? context.l10n.flats : context.l10n.flat,
                value: resident.flats.map((f) => f.label).join(', '),
              ),
              InfoRow(
                icon: Icons.badge_outlined,
                label: context.l10n.occupancy,
                value: resident.occupancy == OccupancyType.owner ? context.l10n.owner : context.l10n.tenant,
              ),
            ],
            if (guard != null) ...[
              InfoRow(icon: Icons.sensor_door_outlined, label: context.l10n.assignedGate, value: guard.gate.name),
              if (guard.shiftLabel != null) InfoRow(icon: Icons.schedule_rounded, label: context.l10n.shift, value: guard.shiftLabel!),
            ],
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                key: const ValueKey('open-society-details'),
                onPressed: () => context.push(AppRoutes.societyFor(user.role)),
                icon: Icon(user.hasMultipleSocieties ? Icons.swap_horiz_rounded : Icons.apartment_rounded),
                label: Text(user.hasMultipleSocieties ? context.l10n.societyDetailsSwitch : context.l10n.societyDetailsParking),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
