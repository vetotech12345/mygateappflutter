import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/app_spacing.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../core/widgets/async_value_view.dart';
import '../../../../core/widgets/dialogs.dart';
import '../../../../core/widgets/info_row.dart';
import '../../../../core/widgets/inline_banner.dart';
import '../../../../core/widgets/layout.dart';
import '../../../../core/widgets/status_chip.dart';
import '../../../../core/widgets/status_tone.dart';
import '../../application/amenity_providers.dart';
import '../../domain/amenity.dart';
import '../amenity_ui.dart';

/// One booking, with Cancel while it is still allowed.
class AmenityBookingScreen extends ConsumerStatefulWidget {
  const AmenityBookingScreen({super.key, required this.bookingId});

  final String bookingId;

  @override
  ConsumerState<AmenityBookingScreen> createState() => _AmenityBookingScreenState();
}

class _AmenityBookingScreenState extends ConsumerState<AmenityBookingScreen> {
  bool _cancelling = false;

  Future<void> _cancel(AmenityBooking booking) async {
    final confirmed = await showConfirmDialog(
      context,
      title: 'Cancel this booking?',
      message: '${booking.amenityName}, ${slotRangeLabel(booking.startsAt, booking.endsAt)}. The slot opens up for others.',
      confirmLabel: 'Cancel booking',
      cancelLabel: 'Keep it',
      destructive: true,
    );
    if (!confirmed || !mounted) return;
    setState(() => _cancelling = true);
    try {
      await ref.read(amenityActionsProvider).cancel(booking.id);
      if (mounted) context.showMessage('Booking cancelled.');
    } catch (error) {
      if (mounted) context.showError(error);
    } finally {
      if (mounted) setState(() => _cancelling = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final value = ref.watch(amenityBookingProvider(widget.bookingId));
    final booking = value.value;
    final now = DateTime.now();
    final canCancel = booking != null && booking.canCancelAt(now);
    return Scaffold(
      appBar: AppBar(title: const Text('Booking')),
      body: AsyncValueView<AmenityBooking>(
        value: value,
        onRetry: () => ref.invalidate(amenityBookingProvider(widget.bookingId)),
        data: (booking) => RefreshIndicator(
          onRefresh: () => ref.refresh(amenityBookingProvider(widget.bookingId).future),
          child: ContentContainer(child: _body(context, booking, now)),
        ),
      ),
      bottomNavigationBar: !canCancel
          ? null
          : SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.sm, AppSpacing.lg, AppSpacing.md),
                child: AppButton.outlined(
                  key: const ValueKey('cancel-amenity-booking'),
                  label: 'Cancel booking',
                  icon: Icons.event_busy_outlined,
                  isLoading: _cancelling,
                  onPressed: () => _cancel(booking),
                ),
              ),
            ),
    );
  }

  Widget _body(BuildContext context, AmenityBooking booking, DateTime now) {
    final theme = Theme.of(context);
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: AppSpacing.screenPadding,
      children: [
        Text(booking.amenityName, style: theme.textTheme.titleLarge),
        Gaps.sm,
        Align(
          alignment: Alignment.centerLeft,
          child: StatusChip(label: booking.status.label, tone: booking.status.tone, icon: booking.status.icon),
        ),
        Gaps.lg,
        InfoRow(icon: Icons.event_outlined, label: 'When', value: slotRangeLabel(booking.startsAt, booking.endsAt)),
        InfoRow(icon: Icons.apartment_rounded, label: 'Flat', value: booking.flat.label),
        InfoRow(icon: Icons.groups_outlined, label: 'People', value: '${booking.guests}'),
        InfoRow(icon: Icons.currency_rupee_rounded, label: 'Charge', value: booking.fee.isZero ? 'Free' : booking.fee.format()),
        if (booking.bookedByName != null) InfoRow(icon: Icons.person_outline_rounded, label: 'Booked by', value: booking.bookedByName!),
        InfoRow(icon: Icons.schedule_rounded, label: 'Requested', value: Formatters.smartDateTime(booking.createdAt)),
        if (booking.note != null) InfoRow(icon: Icons.notes_rounded, label: 'Note', value: booking.note!),
        if (booking.status == AmenityBookingStatus.rejected && booking.rejectionReason != null) ...[
          Gaps.md,
          InlineBanner(tone: StatusTone.danger, icon: Icons.block_rounded, title: 'Not approved', message: booking.rejectionReason!),
        ],
        if (booking.status == AmenityBookingStatus.pending) ...[
          Gaps.md,
          const InlineBanner(
            tone: StatusTone.warning,
            icon: Icons.hourglass_top_rounded,
            message: 'Waiting for the society office. You will be notified when it is confirmed.',
          ),
        ],
        if (booking.status.isActive && !booking.canCancelAt(now) && booking.endsAt.isAfter(now)) ...[
          Gaps.md,
          InlineBanner(
            tone: StatusTone.neutral,
            message:
                'It is too late to cancel here (allowed until ${Formatters.duration(booking.cancelCutoff)} before the start). Contact the society office.',
          ),
        ],
        Gaps.xl,
      ],
    );
  }
}
