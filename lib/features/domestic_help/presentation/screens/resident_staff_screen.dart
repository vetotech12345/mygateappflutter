import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/paged_list_view.dart';
import '../../application/domestic_help_providers.dart';
import '../../domain/domestic_staff.dart';
import '../widgets/staff_widgets.dart';

/// Resident: domestic staff assigned to their flats with live presence.
class ResidentStaffScreen extends ConsumerWidget {
  const ResidentStaffScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    const args = (search: '', presence: StaffPresence.all);
    final value = ref.watch(staffListProvider(args));
    final notifier = ref.read(staffListProvider(args).notifier);
    final items = value.value?.items;
    final insideCount = items?.where((s) => s.isInside).length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Domestic help'),
        bottom: items == null || items.isEmpty
            ? null
            : PreferredSize(
                preferredSize: const Size.fromHeight(AppSpacing.xxl + AppSpacing.xs),
                child: Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                  child: Text('$insideCount of ${items.length} inside now', style: Theme.of(context).textTheme.bodySmall),
                ),
              ),
      ),
      body: PagedListView<DomesticStaff>(
        value: value,
        onLoadMore: notifier.loadMore,
        onRefresh: notifier.refresh,
        empty: const EmptyState(
          icon: Icons.cleaning_services_outlined,
          title: 'No staff linked to your flat',
          message: 'Ask your society office to register your maid, driver or cook so their entries show here.',
        ),
        itemBuilder: (context, staff) => StaffCard(
          staff: staff,
          onTap: () => context.push(AppRoutes.residentStaffMember(staff.id)),
        ),
      ),
    );
  }
}
