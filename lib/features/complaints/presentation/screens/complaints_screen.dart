import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/widgets/choice_chip_bar.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/paged_list_view.dart';
import '../../application/complaint_providers.dart';
import '../../domain/complaint.dart';
import '../complaint_widgets.dart';

class ComplaintsScreen extends ConsumerStatefulWidget {
  const ComplaintsScreen({super.key});

  @override
  ConsumerState<ComplaintsScreen> createState() => _ComplaintsScreenState();
}

class _ComplaintsScreenState extends ConsumerState<ComplaintsScreen> {
  ComplaintStatus? _status;

  @override
  Widget build(BuildContext context) {
    final value = ref.watch(complaintListProvider(_status));
    final notifier = ref.read(complaintListProvider(_status).notifier);
    return Scaffold(
      appBar: AppBar(title: const Text('My complaints')),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'raise-complaint',
        onPressed: () => context.push(AppRoutes.residentNewComplaint),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Raise complaint'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.sm),
            child: ChoiceChipBar<ComplaintStatus?>(
              padding: AppSpacing.screenHorizontal,
              options: [
                const ChipOption(value: null, label: 'All'),
                for (final status in ComplaintStatus.values) ChipOption(value: status, label: status.label),
              ],
              selected: _status,
              onSelected: (status) => setState(() => _status = status),
            ),
          ),
          Expanded(
            child: PagedListView<Complaint>(
              value: value,
              onLoadMore: notifier.loadMore,
              onRefresh: notifier.refresh,
              padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.lg, AppSpacing.fabClearance),
              empty: EmptyState(
                icon: Icons.build_circle_outlined,
                title: _status == null ? 'No complaints raised' : 'No ${_status!.label.toLowerCase()} complaints',
                message: 'Report maintenance or society issues and track them until they are resolved.',
                actionLabel: _status == null ? 'Raise a complaint' : null,
                onAction: _status == null ? () => context.push(AppRoutes.residentNewComplaint) : null,
              ),
              itemBuilder: (context, complaint) => ComplaintCard(
                complaint: complaint,
                onTap: () => context.push(AppRoutes.residentComplaint(complaint.id)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
