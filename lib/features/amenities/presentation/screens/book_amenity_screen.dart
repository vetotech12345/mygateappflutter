import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/async_value_view.dart';
import '../../../../core/widgets/choice_chip_bar.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/info_row.dart';
import '../../../../core/widgets/inline_banner.dart';
import '../../../../core/widgets/layout.dart';
import '../../../../core/widgets/loading_view.dart';
import '../../../../core/widgets/section_header.dart';
import '../../../../core/widgets/status_tone.dart';
import '../../../auth/application/auth_providers.dart';
import '../../application/amenity_providers.dart';
import '../../domain/amenity.dart';
import '../amenity_ui.dart';

/// Pick a day, a free slot and the head count, then book.
class BookAmenityScreen extends ConsumerStatefulWidget {
  const BookAmenityScreen({super.key, required this.amenityId});

  final String amenityId;

  @override
  ConsumerState<BookAmenityScreen> createState() => _BookAmenityScreenState();
}

class _BookAmenityScreenState extends ConsumerState<BookAmenityScreen> {
  final _note = TextEditingController();
  late DateTime _day = _today();
  AmenitySlot? _slot;
  int _guests = 1;
  Map<String, String> _errors = const {};
  bool _saving = false;

  static DateTime _today() {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day);
  }

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  Future<void> _book(Amenity amenity) async {
    final slot = _slot;
    final flat = ref.read(currentUserProvider)?.resident?.primaryFlat;
    if (slot == null || flat == null) return;
    final request = NewAmenityBooking(
      amenityId: amenity.id,
      flatId: flat.id,
      startsAt: slot.startsAt,
      endsAt: slot.endsAt,
      guests: _guests,
      note: _note.text,
    );
    final errors = validateAmenityBooking(amenity, request, now: DateTime.now());
    setState(() => _errors = errors);
    if (errors.isNotEmpty) return;
    FocusScope.of(context).unfocus();
    setState(() => _saving = true);
    try {
      final booking = await ref.read(amenityActionsProvider).book(request);
      if (!mounted) return;
      context.showMessage(booking.status == AmenityBookingStatus.pending
          ? 'Request sent. The society office will confirm it.'
          : '${amenity.name} booked for ${slotRangeLabel(booking.startsAt, booking.endsAt)}.');
      context.pushReplacement(AppRoutes.residentAmenityBooking(booking.id));
    } catch (error) {
      if (!mounted) return;
      final exception = AppException.from(error);
      if (exception is ValidationException && exception.fieldErrors.isNotEmpty) {
        setState(() => _errors = exception.fieldErrors);
      } else {
        context.showError(exception);
        if (exception is ConflictException) {
          setState(() => _slot = null);
          ref.invalidate(amenitySlotsProvider((amenityId: amenity.id, day: _day)));
        }
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final value = ref.watch(amenityProvider(widget.amenityId));
    final amenity = value.value;
    return Scaffold(
      appBar: AppBar(title: Text(amenity?.name ?? 'Amenity')),
      body: AsyncValueView<Amenity>(
        value: value,
        onRetry: () => ref.invalidate(amenityProvider(widget.amenityId)),
        data: (amenity) => FormScaffoldBody(
          bottom: AppButton(
            key: const ValueKey('book-amenity'),
            label: _slot == null ? 'Pick a slot' : 'Book ${Formatters.time(_slot!.startsAt)} slot',
            icon: Icons.event_available_outlined,
            isLoading: _saving,
            onPressed: !amenity.isActive || _slot == null ? null : () => _book(amenity),
          ),
          children: _form(context, amenity),
        ),
      ),
    );
  }

  List<Widget> _form(BuildContext context, Amenity amenity) {
    final theme = Theme.of(context);
    final errorStyle = theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.error);
    final days = amenity.bookableDays(DateTime.now());
    return [
      if (amenity.description.isNotEmpty) Text(amenity.description, style: theme.textTheme.bodyMedium),
      Gaps.md,
      if (amenity.location != null) InfoRow(icon: Icons.place_outlined, label: 'Where', value: amenity.location!),
      InfoRow(icon: Icons.currency_rupee_rounded, label: 'Charge', value: amenity.feeLabel),
      InfoRow(
        icon: Icons.timer_outlined,
        label: 'Slot length',
        value: Formatters.duration(Duration(minutes: amenity.slotMinutes)),
      ),
      InfoRow(
        icon: Icons.event_repeat_outlined,
        label: 'Cancel until',
        value: '${Formatters.duration(amenity.cancelCutoff)} before the start',
      ),
      if (!amenity.isActive) ...[
        Gaps.md,
        const InlineBanner(
          tone: StatusTone.neutral,
          icon: Icons.lock_outline_rounded,
          message: 'Closed for bookings right now. Check the notices for when it reopens.',
        ),
      ] else if (amenity.requiresApproval) ...[
        Gaps.md,
        const InlineBanner(
          tone: StatusTone.warning,
          icon: Icons.hourglass_top_rounded,
          message: 'The society office approves each booking. You will get a notification once it is confirmed.',
        ),
      ],
      if (amenity.rules.isNotEmpty) ...[
        Gaps.lg,
        const SectionHeader(title: 'House rules'),
        for (final rule in amenity.rules)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.xs),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.check_rounded, size: AppSizes.iconSm),
                Gaps.hSm,
                Expanded(child: Text(rule, style: theme.textTheme.bodySmall)),
              ],
            ),
          ),
      ],
      if (amenity.isActive) ...[
        Gaps.lg,
        const FieldLabel('Day'),
        ChoiceChipBar<DateTime>(
          options: [
            for (final (i, day) in days.indexed)
              ChipOption(value: day, label: i == 0 ? 'Today' : (i == 1 ? 'Tomorrow' : Formatters.weekdayDate(day))),
          ],
          selected: _day,
          onSelected: (day) => setState(() {
            _day = day;
            _slot = null;
          }),
        ),
        Gaps.md,
        const FieldLabel('Slot'),
        _Slots(
          amenityId: amenity.id,
          day: _day,
          selected: _slot,
          onSelected: (slot) => setState(() {
            _slot = slot;
            _errors = const {};
          }),
        ),
        if (_errors['startsAt'] != null) Text(_errors['startsAt']!, style: errorStyle),
        Gaps.lg,
        const FieldLabel('People coming (including you)'),
        Row(
          children: [
            IconButton.outlined(
              key: const ValueKey('guests-minus'),
              tooltip: 'One person fewer',
              onPressed: _guests <= 1 ? null : () => setState(() => _guests--),
              icon: const Icon(Icons.remove_rounded),
            ),
            SizedBox(
              width: AppSizes.avatarLg,
              child: Text('$_guests', textAlign: TextAlign.center, style: theme.textTheme.titleLarge, semanticsLabel: '$_guests people'),
            ),
            IconButton.outlined(
              key: const ValueKey('guests-plus'),
              tooltip: 'One more person',
              onPressed: _guests >= amenity.maxGuests ? null : () => setState(() => _guests++),
              icon: const Icon(Icons.add_rounded),
            ),
            Gaps.hMd,
            Expanded(child: Text('Up to ${amenity.maxGuests}', style: theme.textTheme.bodySmall)),
          ],
        ),
        if (_errors['guests'] != null) Text(_errors['guests']!, style: errorStyle),
        Gaps.lg,
        AppTextField(
          fieldKey: const ValueKey('amenity-note'),
          label: 'Note for the office (optional)',
          hint: 'e.g. Birthday party, caterer arriving at 5 PM',
          controller: _note,
          maxLines: 2,
          maxLength: amenityNoteMaxLength,
          textCapitalization: TextCapitalization.sentences,
          errorText: _errors['note'],
        ),
      ],
    ];
  }
}

class _Slots extends ConsumerWidget {
  const _Slots({required this.amenityId, required this.day, required this.selected, required this.onSelected});

  final String amenityId;
  final DateTime day;
  final AmenitySlot? selected;
  final ValueChanged<AmenitySlot> onSelected;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final args = (amenityId: amenityId, day: day);
    final value = ref.watch(amenitySlotsProvider(args));
    final now = DateTime.now();
    return AsyncValueView<List<AmenitySlot>>(
      value: value,
      onRetry: () => ref.invalidate(amenitySlotsProvider(args)),
      loading: const SizedBox(height: AppSizes.avatarXl, child: LoadingView()),
      data: (slots) {
        final upcoming = slots.where((s) => s.endsAt.isAfter(now)).toList();
        if (upcoming.isEmpty) {
          return const EmptyState(
            icon: Icons.event_busy_outlined,
            title: 'No slots left this day',
            message: 'Try another day.',
            compact: true,
          );
        }
        return Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            for (final slot in upcoming)
              ChoiceChip(
                key: ValueKey('slot-${slot.startsAt.toIso8601String()}'),
                label: Text(
                  slot.bookedByMe
                      ? '${Formatters.time(slot.startsAt)} · Yours'
                      : '${Formatters.time(slot.startsAt)} – ${Formatters.time(slot.endsAt)}',
                ),
                tooltip: slot.bookedByMe ? 'Already booked by your flat' : (slot.isBookableAt(now) ? null : 'Not available'),
                selected: selected?.startsAt == slot.startsAt,
                onSelected: slot.isBookableAt(now) ? (_) => onSelected(slot) : null,
              ),
          ],
        );
      },
    );
  }
}
