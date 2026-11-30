import 'package:flutter/material.dart';

import '../../../app/theme/app_spacing.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/layout.dart';
import '../../../core/widgets/status_chip.dart';
import '../../../core/widgets/status_tone.dart';
import '../domain/amenity.dart';

extension AmenityBookingStatusUi on AmenityBookingStatus {
  String get label => switch (this) {
        AmenityBookingStatus.pending => 'Awaiting approval',
        AmenityBookingStatus.confirmed => 'Confirmed',
        AmenityBookingStatus.rejected => 'Not approved',
        AmenityBookingStatus.cancelled => 'Cancelled',
        AmenityBookingStatus.completed => 'Completed',
      };

  StatusTone get tone => switch (this) {
        AmenityBookingStatus.pending => StatusTone.warning,
        AmenityBookingStatus.confirmed => StatusTone.success,
        AmenityBookingStatus.rejected => StatusTone.danger,
        AmenityBookingStatus.cancelled => StatusTone.neutral,
        AmenityBookingStatus.completed => StatusTone.neutral,
      };

  IconData get icon => switch (this) {
        AmenityBookingStatus.pending => Icons.hourglass_top_rounded,
        AmenityBookingStatus.confirmed => Icons.check_circle_outline_rounded,
        AmenityBookingStatus.rejected => Icons.block_rounded,
        AmenityBookingStatus.cancelled => Icons.cancel_outlined,
        AmenityBookingStatus.completed => Icons.done_all_rounded,
      };
}

extension AmenityUi on Amenity {
  IconData get icon {
    final name = this.name.toLowerCase();
    if (name.contains('pool') || name.contains('swim')) return Icons.pool_rounded;
    if (name.contains('court') || name.contains('badminton') || name.contains('tennis')) return Icons.sports_tennis_rounded;
    if (name.contains('gym')) return Icons.fitness_center_rounded;
    if (name.contains('guest')) return Icons.bed_outlined;
    if (name.contains('lawn') || name.contains('garden')) return Icons.park_outlined;
    return Icons.meeting_room_outlined;
  }

  String get feeLabel => isFree ? 'Free' : '${fee.format()} per slot';
}

/// "Tue, 2 Dec · 7:00 AM – 8:00 AM"
String slotRangeLabel(DateTime start, DateTime end) =>
    '${Formatters.weekdayDate(start)} · ${Formatters.time(start)} – ${Formatters.time(end)}';

class AmenityCard extends StatelessWidget {
  const AmenityCard({super.key, required this.amenity, this.onTap});

  final Amenity amenity;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AppCard(
      key: ValueKey('amenity-${amenity.id}'),
      onTap: onTap,
      child: Row(
        children: [
          ToneIcon(icon: amenity.icon, tone: amenity.isActive ? StatusTone.primary : StatusTone.neutral),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(amenity.name, style: theme.textTheme.titleSmall),
                if (amenity.location != null) Text(amenity.location!, style: theme.textTheme.bodySmall),
                Gaps.sm,
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.xs,
                  children: [
                    if (!amenity.isActive)
                      const StatusChip(label: 'Closed', tone: StatusTone.neutral, icon: Icons.lock_outline_rounded, dense: true)
                    else
                      StatusChip(
                        label: amenity.feeLabel,
                        tone: amenity.isFree ? StatusTone.success : StatusTone.info,
                        icon: Icons.currency_rupee_rounded,
                        dense: true,
                      ),
                    if (amenity.isActive && amenity.requiresApproval)
                      const StatusChip(label: 'Needs approval', tone: StatusTone.warning, dense: true),
                  ],
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right_rounded),
        ],
      ),
    );
  }
}

class AmenityBookingCard extends StatelessWidget {
  const AmenityBookingCard({super.key, required this.booking, this.onTap});

  final AmenityBooking booking;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AppCard(
      key: ValueKey('amenity-booking-${booking.id}'),
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(booking.amenityName, style: theme.textTheme.titleSmall)),
              Gaps.hSm,
              Flexible(
                child: StatusChip(label: booking.status.label, tone: booking.status.tone, icon: booking.status.icon, dense: true),
              ),
            ],
          ),
          Gaps.xs,
          Text(slotRangeLabel(booking.startsAt, booking.endsAt), style: theme.textTheme.bodyMedium),
          Text(
            '${Formatters.plural(booking.guests, 'person', 'people')} · ${booking.fee.isZero ? 'Free' : booking.fee.format()}',
            style: theme.textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}
