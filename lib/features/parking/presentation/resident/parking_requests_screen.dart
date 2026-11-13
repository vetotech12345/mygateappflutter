import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/widgets/choice_chip_bar.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/paged_list_view.dart';
import '../../application/parking_providers.dart';
import '../../domain/parking_models.dart';
import '../shared/parking_request_card.dart';
import '../shared/parking_ui.dart';
import '../shared/parking_widgets.dart';

/// Pending, approved, rejected and expired parking requests.
class ParkingRequestsScreen extends ConsumerStatefulWidget {
  const ParkingRequestsScreen({super.key});

  @override
  ConsumerState<ParkingRequestsScreen> createState() => _ParkingRequestsScreenState();
}

class _ParkingRequestsScreenState extends ConsumerState<ParkingRequestsScreen> {
  ParkingRequestStatus? _status;

  @override
  Widget build(BuildContext context) {
    final filter = (status: _status, type: null);
    final value = ref.watch(parkingRequestsProvider(filter));
    final notifier = ref.read(parkingRequestsProvider(filter).notifier);
    return Scaffold(
      appBar: AppBar(title: const Text('Parking requests')),
      floatingActionButton: FloatingActionButton.extended(
        key: const ValueKey('new-parking-request'),
        onPressed: () => context.push(AppRoutes.residentNewParkingRequest),
        icon: const Icon(Icons.add_rounded),
        label: const Text('New request'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.sm, AppSpacing.lg, 0),
            child: Column(
              children: [
                const ParkingDemoBanner(bottomSpacing: AppSpacing.sm),
                ChoiceChipBar<ParkingRequestStatus?>(
                  options: [
                    const ChipOption(value: null, label: 'All'),
                    for (final status in ParkingRequestStatus.values) ChipOption(value: status, label: status.label),
                  ],
                  selected: _status,
                  onSelected: (value) => setState(() => _status = value),
                ),
              ],
            ),
          ),
          Expanded(
            child: PagedListView<ParkingRequest>(
              value: value,
              onLoadMore: notifier.loadMore,
              onRefresh: notifier.refresh,
              padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.lg, AppSpacing.lg, AppSpacing.fabClearance),
              empty: EmptyState(
                icon: Icons.pending_actions_rounded,
                title: _status == null ? 'No parking requests yet' : 'No ${_status!.label.toLowerCase()} requests',
                message: 'Request an extra slot, a temporary permit or a monthly paid permit.',
                actionLabel: 'New request',
                onAction: () => context.push(AppRoutes.residentNewParkingRequest),
              ),
              itemBuilder: (context, request) => ParkingRequestCard(request: request),
            ),
          ),
        ],
      ),
    );
  }
}
