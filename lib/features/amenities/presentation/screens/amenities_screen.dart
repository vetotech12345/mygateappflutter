import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/widgets/async_value_view.dart';
import '../../../../core/widgets/choice_chip_bar.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/layout.dart';
import '../../../../core/widgets/paged_list_view.dart';
import '../../application/amenity_providers.dart';
import '../../domain/amenity.dart';
import '../amenity_ui.dart';

enum _Tab { amenities, upcoming, past }

/// Society amenities to book, and the flat's bookings.
class AmenitiesScreen extends ConsumerStatefulWidget {
  const AmenitiesScreen({super.key, this.initialTab});

  /// `upcoming` or `past` to open on the bookings list.
  final String? initialTab;

  @override
  ConsumerState<AmenitiesScreen> createState() => _AmenitiesScreenState();
}

class _AmenitiesScreenState extends ConsumerState<AmenitiesScreen> {
  late _Tab _tab = _Tab.values.where((t) => t.name == widget.initialTab).firstOrNull ?? _Tab.amenities;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Amenities')),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.sm),
            child: ChoiceChipBar<_Tab>(
              padding: AppSpacing.screenHorizontal,
              options: const [
                ChipOption(value: _Tab.amenities, label: 'Book', icon: Icons.event_available_outlined),
                ChipOption(value: _Tab.upcoming, label: 'My bookings'),
                ChipOption(value: _Tab.past, label: 'Past'),
              ],
              selected: _tab,
              onSelected: (tab) => setState(() => _tab = tab),
            ),
          ),
          Expanded(
            child: switch (_tab) {
              _Tab.amenities => const _AmenityList(),
              _Tab.upcoming => const _BookingList(scope: AmenityBookingScope.upcoming),
              _Tab.past => const _BookingList(scope: AmenityBookingScope.past),
            },
          ),
        ],
      ),
    );
  }
}

class _AmenityList extends ConsumerWidget {
  const _AmenityList();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final value = ref.watch(amenitiesProvider);
    return AsyncValueView<List<Amenity>>(
      value: value,
      onRetry: () => ref.invalidate(amenitiesProvider),
      data: (amenities) => RefreshIndicator(
        onRefresh: () => ref.refresh(amenitiesProvider.future),
        child: amenities.isEmpty
            ? ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: const [
                  EmptyState(
                    icon: Icons.meeting_room_outlined,
                    title: 'No amenities yet',
                    message: 'Your society has not listed any bookable amenities.',
                  ),
                ],
              )
            : ListView.separated(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.lg, AppSpacing.xxl),
                itemCount: amenities.length,
                separatorBuilder: (_, _) => Gaps.md,
                itemBuilder: (context, i) => AmenityCard(
                  amenity: amenities[i],
                  onTap: () => context.push(AppRoutes.residentAmenity(amenities[i].id)),
                ),
              ),
      ),
    );
  }
}

class _BookingList extends ConsumerWidget {
  const _BookingList({required this.scope});

  final AmenityBookingScope scope;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final value = ref.watch(amenityBookingListProvider(scope));
    final notifier = ref.read(amenityBookingListProvider(scope).notifier);
    final upcoming = scope == AmenityBookingScope.upcoming;
    return PagedListView<AmenityBooking>(
      value: value,
      onLoadMore: notifier.loadMore,
      onRefresh: notifier.refresh,
      padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.lg, AppSpacing.xxl),
      empty: EmptyState(
        icon: Icons.event_busy_outlined,
        title: upcoming ? 'No upcoming bookings' : 'No past bookings',
        message: upcoming ? 'Book the clubhouse, a court or the pool from the Book tab.' : 'Bookings you have used or cancelled show here.',
      ),
      itemBuilder: (context, booking) => AmenityBookingCard(
        booking: booking,
        onTap: () => context.push(AppRoutes.residentAmenityBooking(booking.id)),
      ),
    );
  }
}
