import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/app_spacing.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/async_value_view.dart';
import '../../../../core/widgets/info_row.dart';
import '../../../../core/widgets/inline_banner.dart';
import '../../../../core/widgets/layout.dart';
import '../../../../core/widgets/section_header.dart';
import '../../../../core/widgets/status_chip.dart';
import '../../../../core/widgets/status_tone.dart';
import '../../../../core/widgets/timeline_list.dart';
import '../../../../shared/models/lookup_item.dart';
import '../../../../shared/services/reference_data/reference_data_providers.dart';
import '../../application/complaint_providers.dart';
import '../../domain/complaint.dart';
import '../complaint_widgets.dart';

class ComplaintDetailScreen extends ConsumerWidget {
  const ComplaintDetailScreen({super.key, required this.complaintId});

  final String complaintId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final value = ref.watch(complaintDetailProvider(complaintId));
    return Scaffold(
      appBar: AppBar(title: Text(value.value?.ticketNumber ?? 'Complaint')),
      body: AsyncValueView<Complaint>(
        value: value,
        onRetry: () => ref.invalidate(complaintDetailProvider(complaintId)),
        data: (complaint) => RefreshIndicator(
          onRefresh: () => ref.refresh(complaintDetailProvider(complaintId).future),
          child: ContentContainer(child: _ComplaintBody(complaint: complaint)),
        ),
      ),
    );
  }
}

class _ComplaintBody extends ConsumerWidget {
  const _ComplaintBody({required this.complaint});

  final Complaint complaint;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final category = lookupLabel(ref.watch(referenceDataOrDefaultsProvider).complaintCategories, complaint.categoryCode);
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: AppSpacing.screenPadding,
      children: [
        Card(
          child: Padding(
            padding: AppSpacing.cardPadding,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    StatusChip(label: complaint.status.label, tone: complaint.status.tone, icon: complaint.status.icon),
                    const Spacer(),
                    Text(category, style: theme.textTheme.labelMedium),
                  ],
                ),
                Gaps.md,
                Text(complaint.title, style: theme.textTheme.titleLarge),
                Gaps.sm,
                Text(complaint.description, style: theme.textTheme.bodyMedium),
                Gaps.xl,
                ComplaintStatusTracker(status: complaint.status),
              ],
            ),
          ),
        ),
        Gaps.lg,
        if (complaint.adminRemarks != null) ...[
          InlineBanner(
            title: 'Remarks from the society office',
            message: complaint.adminRemarks!,
            tone: complaint.status == ComplaintStatus.resolved ? StatusTone.success : StatusTone.info,
            icon: Icons.support_agent_rounded,
          ),
          Gaps.lg,
        ],
        InfoGroup(children: [
          InfoRow(icon: Icons.confirmation_number_outlined, label: 'Ticket number', value: complaint.ticketNumber),
          InfoRow(icon: complaintCategoryIcon(complaint.categoryCode), label: 'Category', value: category),
          InfoRow(icon: Icons.door_front_door_outlined, label: 'Flat', value: complaint.flat.label),
          InfoRow(icon: Icons.event_outlined, label: 'Submitted', value: Formatters.smartDateTime(complaint.createdAt)),
          InfoRow(icon: Icons.update_rounded, label: 'Last updated', value: Formatters.smartDateTime(complaint.updatedAt)),
        ]),
        if (complaint.attachments.isNotEmpty) ...[
          Gaps.xl,
          const SectionHeader(title: 'Attachments'),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [for (final source in complaint.attachments) AttachmentImage(source: source)],
          ),
        ],
        if (complaint.history.isNotEmpty) ...[
          Gaps.xl,
          const SectionHeader(title: 'Activity'),
          Card(
            child: Padding(
              padding: AppSpacing.cardPadding,
              child: TimelineList(
                events: complaint.history,
                toneFor: (event) => switch (event.status) {
                  'RESOLVED' => StatusTone.success,
                  'IN_PROGRESS' => StatusTone.primary,
                  'OPEN' => StatusTone.warning,
                  _ => StatusTone.neutral,
                },
              ),
            ),
          ),
        ],
        Gaps.xl,
      ],
    );
  }
}
