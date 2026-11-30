import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../l10n/l10n.dart';
import '../../app/router/app_routes.dart';
import '../../app/theme/app_spacing.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/status_chip.dart';
import '../../core/widgets/status_tone.dart';
import '../../features/auth/domain/app_user.dart';
import '../models/activity_item.dart';

IconData activityIcon(ActivityKind kind) => switch (kind) {
      ActivityKind.visitor => Icons.person_outline_rounded,
      ActivityKind.delivery => Icons.local_shipping_outlined,
      ActivityKind.staff => Icons.cleaning_services_outlined,
      ActivityKind.complaint => Icons.build_circle_outlined,
      ActivityKind.notice => Icons.campaign_outlined,
    };

StatusTone activityTone(String? status) => switch (status) {
      'PENDING' || 'OPEN' => StatusTone.warning,
      'APPROVED' || 'INSIDE' || 'RESOLVED' => StatusTone.success,
      'REJECTED' => StatusTone.danger,
      'CHECKED_IN' || 'ENTERED' || 'IN_PROGRESS' => StatusTone.primary,
      'PRE_APPROVED' || 'LEFT_AT_GATE' => StatusTone.info,
      _ => StatusTone.neutral,
    };

/// Route for an activity row, scoped to the viewer's role.
String? activityRoute(ActivityItem item, UserRole role) => switch (item.kind) {
      ActivityKind.visitor => AppRoutes.visitorFor(role, item.referenceId),
      ActivityKind.delivery => AppRoutes.deliveryFor(role, item.referenceId),
      ActivityKind.staff => AppRoutes.staffFor(role, item.referenceId),
      ActivityKind.complaint => role == UserRole.resident ? AppRoutes.residentComplaint(item.referenceId) : null,
      ActivityKind.notice => role == UserRole.resident ? AppRoutes.residentNotice(item.referenceId) : null,
    };

class ActivityTile extends StatelessWidget {
  const ActivityTile({super.key, required this.item, required this.role});

  final ActivityItem item;
  final UserRole role;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final route = activityRoute(item, role);
    return InkWell(
      onTap: route == null ? null : () => context.push(route),
      borderRadius: AppRadius.mdAll,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm + 2, horizontal: AppSpacing.xs),
        child: Row(
          children: [
            ToneIcon(icon: activityIcon(item.kind), tone: activityTone(item.status), size: AppSizes.avatarSm + 4),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(item.title, style: theme.textTheme.titleSmall, maxLines: 1, overflow: TextOverflow.ellipsis),
                  const SizedBox(height: AppSpacing.xxs),
                  Text(item.subtitle, style: theme.textTheme.bodySmall, maxLines: 1, overflow: TextOverflow.ellipsis),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Text(Formatters.relative(item.at), style: theme.textTheme.bodySmall),
          ],
        ),
      ),
    );
  }
}

/// Card containing a short list of activity rows.
class ActivityCard extends StatelessWidget {
  const ActivityCard({super.key, required this.items, required this.role, this.emptyMessage});

  final List<ActivityItem> items;
  final UserRole role;
  final String? emptyMessage;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.xs),
        child: items.isEmpty
            ? Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Text(emptyMessage ?? context.l10n.noActivityToday, style: Theme.of(context).textTheme.bodyMedium),
              )
            : Column(
                children: [
                  for (var i = 0; i < items.length; i++) ...[
                    if (i > 0) const Divider(),
                    ActivityTile(item: items[i], role: role),
                  ],
                ],
              ),
      ),
    );
  }
}
