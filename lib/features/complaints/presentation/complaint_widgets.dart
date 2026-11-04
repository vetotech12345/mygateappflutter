import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/app_spacing.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/status_chip.dart';
import '../../../core/widgets/status_tone.dart';
import '../../../shared/models/lookup_item.dart';
import '../../../shared/services/reference_data/reference_data_providers.dart';
import '../domain/complaint.dart';

extension ComplaintStatusUi on ComplaintStatus {
  String get label => switch (this) {
        ComplaintStatus.open => 'Open',
        ComplaintStatus.inProgress => 'In progress',
        ComplaintStatus.resolved => 'Resolved',
        ComplaintStatus.closed => 'Closed',
      };

  StatusTone get tone => switch (this) {
        ComplaintStatus.open => StatusTone.warning,
        ComplaintStatus.inProgress => StatusTone.primary,
        ComplaintStatus.resolved => StatusTone.success,
        ComplaintStatus.closed => StatusTone.neutral,
      };

  IconData get icon => switch (this) {
        ComplaintStatus.open => Icons.flag_outlined,
        ComplaintStatus.inProgress => Icons.engineering_outlined,
        ComplaintStatus.resolved => Icons.task_alt_rounded,
        ComplaintStatus.closed => Icons.lock_outline_rounded,
      };
}

IconData complaintCategoryIcon(String code) => switch (code) {
      'PLUMBING' => Icons.plumbing_rounded,
      'ELECTRICAL' => Icons.electrical_services_rounded,
      'LIFT' => Icons.elevator_outlined,
      'SECURITY' => Icons.security_rounded,
      'HOUSEKEEPING' => Icons.cleaning_services_outlined,
      'PARKING' => Icons.local_parking_rounded,
      'AMENITIES' => Icons.pool_outlined,
      _ => Icons.report_problem_outlined,
    };

class ComplaintCard extends ConsumerWidget {
  const ComplaintCard({super.key, required this.complaint, this.onTap});

  final Complaint complaint;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final category = lookupLabel(ref.watch(referenceDataOrDefaultsProvider).complaintCategories, complaint.categoryCode);
    return AppCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              ToneIcon(icon: complaintCategoryIcon(complaint.categoryCode), tone: complaint.status.tone),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(complaint.title, style: theme.textTheme.titleSmall, maxLines: 2, overflow: TextOverflow.ellipsis),
                    const SizedBox(height: AppSpacing.xxs),
                    Text('${complaint.ticketNumber} · $category', style: theme.textTheme.bodySmall),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              StatusChip(label: complaint.status.label, tone: complaint.status.tone, icon: complaint.status.icon, dense: true),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  'Updated ${Formatters.relative(complaint.updatedAt)}',
                  style: theme.textTheme.bodySmall,
                  textAlign: TextAlign.end,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Horizontal OPEN → IN_PROGRESS → RESOLVED → CLOSED tracker.
class ComplaintStatusTracker extends StatelessWidget {
  const ComplaintStatusTracker({super.key, required this.status});

  final ComplaintStatus status;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final active = status.tone.resolve(context).solid;
    final inactive = theme.colorScheme.outlineVariant;
    return Semantics(
      label: 'Complaint status: ${status.label}',
      excludeSemantics: true,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final step in ComplaintStatus.values) ...[
            Expanded(
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Container(
                          height: AppSizes.borderEmphasis + 1,
                          color: step.step == 0 ? Colors.transparent : (step.step <= status.step ? active : inactive),
                        ),
                      ),
                      Container(
                        width: AppSizes.iconLg,
                        height: AppSizes.iconLg,
                        decoration: BoxDecoration(
                          color: step.step <= status.step ? active : theme.colorScheme.surfaceContainerLowest,
                          shape: BoxShape.circle,
                          border: Border.all(color: step.step <= status.step ? active : inactive, width: AppSizes.borderEmphasis),
                        ),
                        child: step.step <= status.step
                            ? Icon(Icons.check_rounded, size: AppSizes.iconSm, color: theme.colorScheme.surfaceContainerLowest)
                            : null,
                      ),
                      Expanded(
                        child: Container(
                          height: AppSizes.borderEmphasis + 1,
                          color: step.step == ComplaintStatus.values.length - 1
                              ? Colors.transparent
                              : (step.step < status.step ? active : inactive),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    step.label,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: step == status ? theme.colorScheme.onSurface : theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Attachment thumbnail for a network URL or (mock mode) a local file path.
class AttachmentImage extends StatelessWidget {
  const AttachmentImage({super.key, required this.source});

  final String source;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final fallback = Container(
      color: scheme.surfaceContainerLow,
      alignment: Alignment.center,
      child: Icon(Icons.image_not_supported_outlined, color: scheme.onSurfaceVariant),
    );
    final Widget image;
    if (source.startsWith('http')) {
      image = Image.network(source, fit: BoxFit.cover, errorBuilder: (_, _, _) => fallback);
    } else if (!kIsWeb) {
      image = Image.file(File(source), fit: BoxFit.cover, errorBuilder: (_, _, _) => fallback);
    } else {
      image = fallback;
    }
    return ClipRRect(
      borderRadius: AppRadius.mdAll,
      child: SizedBox(width: AppSizes.imagePreview, height: AppSizes.imagePreview, child: image),
    );
  }
}
