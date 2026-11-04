import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/app_spacing.dart';
import '../../../../core/widgets/choice_chip_bar.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/paged_list_view.dart';
import '../../../../shared/models/activity_item.dart';
import '../../../../shared/widgets/activity_tile.dart';
import '../../../auth/domain/app_user.dart';
import '../../application/resident_providers.dart';

/// Unified feed of visitors, deliveries, staff and complaint updates.
class ResidentActivityScreen extends ConsumerStatefulWidget {
  const ResidentActivityScreen({super.key});

  @override
  ConsumerState<ResidentActivityScreen> createState() => _ResidentActivityScreenState();
}

class _ResidentActivityScreenState extends ConsumerState<ResidentActivityScreen> {
  ActivityKind? _kind;

  @override
  Widget build(BuildContext context) {
    final value = ref.watch(residentActivityProvider(_kind));
    final notifier = ref.read(residentActivityProvider(_kind).notifier);
    return Scaffold(
      appBar: AppBar(title: const Text('Activity')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.sm),
            child: ChoiceChipBar<ActivityKind?>(
              padding: AppSpacing.screenHorizontal,
              options: const [
                ChipOption(value: null, label: 'All'),
                ChipOption(value: ActivityKind.visitor, label: 'Visitors', icon: Icons.person_outline_rounded),
                ChipOption(value: ActivityKind.delivery, label: 'Deliveries', icon: Icons.local_shipping_outlined),
                ChipOption(value: ActivityKind.staff, label: 'Domestic help', icon: Icons.cleaning_services_outlined),
                ChipOption(value: ActivityKind.complaint, label: 'Complaints', icon: Icons.build_circle_outlined),
              ],
              selected: _kind,
              onSelected: (kind) => setState(() => _kind = kind),
            ),
          ),
          Expanded(
            child: PagedListView<ActivityItem>(
              value: value,
              onLoadMore: notifier.loadMore,
              onRefresh: notifier.refresh,
              separator: const Divider(),
              empty: const EmptyState(
                icon: Icons.history_rounded,
                title: 'Nothing here yet',
                message: 'Gate entries, deliveries and staff attendance for your flat will appear here.',
              ),
              itemBuilder: (context, item) => ActivityTile(item: item, role: UserRole.resident),
            ),
          ),
        ],
      ),
    );
  }
}
