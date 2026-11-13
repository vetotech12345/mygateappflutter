import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/paged_list_view.dart';
import '../../../../core/widgets/status_tone.dart';
import '../../application/parking_providers.dart';
import '../../domain/parking_models.dart';
import '../shared/parking_request_card.dart';
import '../shared/parking_widgets.dart';

/// Visitor parking bookings and their status.
class VisitorParkingScreen extends ConsumerWidget {
  const VisitorParkingScreen({super.key});

  static const ParkingRequestFilter _filter = (status: null, type: ParkingRequestType.visitorSlot);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final value = ref.watch(parkingRequestsProvider(_filter));
    final notifier = ref.read(parkingRequestsProvider(_filter).notifier);
    return Scaffold(
      appBar: AppBar(title: const Text('Visitor parking')),
      floatingActionButton: FloatingActionButton.extended(
        key: const ValueKey('book-visitor-parking'),
        onPressed: () => context.push(AppRoutes.residentNewVisitorParking),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Book visitor parking'),
      ),
      body: Column(
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.sm, AppSpacing.lg, 0),
            child: ParkingDemoBanner(bottomSpacing: 0),
          ),
          Expanded(
            child: PagedListView<ParkingRequest>(
              value: value,
              onLoadMore: notifier.loadMore,
              onRefresh: notifier.refresh,
              padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.lg, AppSpacing.lg, AppSpacing.fabClearance),
              empty: EmptyState(
                icon: Icons.people_alt_outlined,
                title: 'No visitor parking booked',
                message: 'Book a slot before your guests arrive so security can let their vehicle in quickly.',
                tone: StatusTone.info,
                actionLabel: 'Book visitor parking',
                onAction: () => context.push(AppRoutes.residentNewVisitorParking),
              ),
              itemBuilder: (context, request) => ParkingRequestCard(request: request),
            ),
          ),
        ],
      ),
    );
  }
}
