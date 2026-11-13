import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/choice_chip_bar.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/paged_list_view.dart';
import '../../../../core/widgets/status_tone.dart';
import '../../../vehicles/application/vehicle_providers.dart';
import '../../../vehicles/domain/vehicle.dart';
import '../../application/parking_providers.dart';
import '../../domain/parking_models.dart';
import '../shared/parking_widgets.dart';

/// Entry and exit history of the resident's vehicles and visitor vehicles,
/// filterable by vehicle and date range.
class ParkingHistoryScreen extends ConsumerStatefulWidget {
  const ParkingHistoryScreen({super.key, this.initialVehicleId});

  final String? initialVehicleId;

  @override
  ConsumerState<ParkingHistoryScreen> createState() => _ParkingHistoryScreenState();
}

class _ParkingHistoryScreenState extends ConsumerState<ParkingHistoryScreen> {
  late String? _vehicleId = widget.initialVehicleId;
  DateTimeRange? _range;

  Future<void> _pickRange() async {
    final now = DateTime.now();
    final picked = await showDateRangePicker(
      context: context,
      firstDate: now.subtract(const Duration(days: 365)),
      lastDate: now,
      initialDateRange: _range,
      helpText: 'Show entries between',
    );
    if (picked != null) setState(() => _range = picked);
  }

  @override
  Widget build(BuildContext context) {
    final vehicles = ref.watch(myVehiclesProvider).value ?? const <Vehicle>[];
    final ParkingSessionFilter filter = (
      scope: SessionScope.mine,
      vehicleId: _vehicleId,
      category: null,
      search: '',
      paidOnly: false,
      from: _range?.start,
      to: _range?.end,
    );
    final value = ref.watch(parkingSessionsProvider(filter));
    final notifier = ref.read(parkingSessionsProvider(filter).notifier);
    final range = _range;

    return Scaffold(
      appBar: AppBar(title: const Text('Parking history')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.sm, AppSpacing.lg, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const ParkingDemoBanner(bottomSpacing: AppSpacing.sm),
                ChoiceChipBar<String?>(
                  options: [
                    const ChipOption(value: null, label: 'All vehicles'),
                    for (final v in vehicles) ChipOption(value: v.id, label: v.displayNumber),
                  ],
                  selected: _vehicleId,
                  onSelected: (value) => setState(() => _vehicleId = value),
                ),
                const SizedBox(height: AppSpacing.sm),
                Row(
                  children: [
                    ActionChip(
                      key: const ValueKey('history-date-range'),
                      avatar: const Icon(Icons.date_range_rounded, size: AppSizes.iconSm),
                      label: Text(range == null
                          ? 'Any date'
                          : '${Formatters.shortDate(range.start)} – ${Formatters.shortDate(range.end)}'),
                      onPressed: _pickRange,
                    ),
                    if (range != null)
                      IconButton(
                        tooltip: 'Clear dates',
                        icon: const Icon(Icons.close_rounded),
                        onPressed: () => setState(() => _range = null),
                      ),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: PagedListView<ParkingSession>(
              value: value,
              onLoadMore: notifier.loadMore,
              onRefresh: notifier.refresh,
              empty: EmptyState(
                icon: Icons.history_rounded,
                title: 'No entries found',
                message: _vehicleId == null && range == null
                    ? 'Vehicle entries and exits recorded at the gate appear here.'
                    : 'Try another vehicle or date range.',
                tone: StatusTone.neutral,
              ),
              itemBuilder: (context, session) => ParkingSessionCard(
                session: session,
                onTap: () => context.push(AppRoutes.residentParkingSession(session.id)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
