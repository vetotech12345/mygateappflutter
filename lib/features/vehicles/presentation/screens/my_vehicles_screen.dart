import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/widgets/app_search_field.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/paged_list_view.dart';
import '../../../../core/widgets/status_tone.dart';
import '../../../parking/presentation/shared/parking_widgets.dart';
import '../../application/vehicle_providers.dart';
import '../../domain/vehicle.dart';
import '../widgets/vehicle_card.dart';

/// Vehicles registered to the resident's flats.
class MyVehiclesScreen extends ConsumerStatefulWidget {
  const MyVehiclesScreen({super.key});

  @override
  ConsumerState<MyVehiclesScreen> createState() => _MyVehiclesScreenState();
}

class _MyVehiclesScreenState extends ConsumerState<MyVehiclesScreen> {
  String _search = '';

  @override
  Widget build(BuildContext context) {
    final value = ref.watch(vehicleListProvider(_search));
    final notifier = ref.read(vehicleListProvider(_search).notifier);
    return Scaffold(
      appBar: AppBar(title: const Text('My vehicles')),
      floatingActionButton: FloatingActionButton.extended(
        key: const ValueKey('add-vehicle'),
        onPressed: () => context.push(AppRoutes.residentNewVehicle),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Add vehicle'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.sm, AppSpacing.lg, 0),
            child: Column(
              children: [
                const ParkingDemoBanner(bottomSpacing: AppSpacing.sm),
                AppSearchField(
                  hint: 'Search number, make or model',
                  onChanged: (value) => setState(() => _search = value),
                ),
              ],
            ),
          ),
          Expanded(
            child: PagedListView<Vehicle>(
              value: value,
              onLoadMore: notifier.loadMore,
              onRefresh: notifier.refresh,
              padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.lg, AppSpacing.lg, AppSpacing.fabClearance),
              empty: EmptyState(
                icon: Icons.directions_car_filled_rounded,
                title: _search.isEmpty ? 'No vehicles registered' : 'No matching vehicles',
                message: _search.isEmpty
                    ? 'Register your car or two-wheeler so security can recognise it at the gate.'
                    : 'Try another number, make or model.',
                tone: StatusTone.primary,
                actionLabel: _search.isEmpty ? 'Add vehicle' : null,
                onAction: _search.isEmpty ? () => context.push(AppRoutes.residentNewVehicle) : null,
              ),
              itemBuilder: (context, vehicle) => VehicleCard(
                vehicle: vehicle,
                onTap: () => context.push(AppRoutes.residentVehicle(vehicle.id)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
