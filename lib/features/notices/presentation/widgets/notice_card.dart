import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/app_spacing.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/status_chip.dart';
import '../../../../core/widgets/status_tone.dart';
import '../../../../shared/models/lookup_item.dart';
import '../../../../shared/services/reference_data/reference_data_providers.dart';
import '../../domain/notice.dart';

IconData noticeCategoryIcon(String code) => switch (code) {
      'MAINTENANCE' => Icons.handyman_outlined,
      'EVENT' => Icons.celebration_outlined,
      'FINANCE' => Icons.account_balance_wallet_outlined,
      'SAFETY' => Icons.health_and_safety_outlined,
      _ => Icons.campaign_outlined,
    };

class NoticeCard extends ConsumerWidget {
  const NoticeCard({super.key, required this.notice, this.onTap, this.compact = false});

  final Notice notice;
  final VoidCallback? onTap;
  final bool compact;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final category = lookupLabel(ref.watch(referenceDataOrDefaultsProvider).noticeCategories, notice.categoryCode);
    final unread = !notice.isRead;
    return AppCard(
      onTap: onTap,
      accentTone: notice.isImportant && unread ? StatusTone.danger : null,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ToneIcon(
            icon: noticeCategoryIcon(notice.categoryCode),
            tone: notice.isImportant ? StatusTone.danger : StatusTone.primary,
            size: AppSizes.avatarSm + 4,
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    if (notice.isImportant) ...[
                      const StatusChip(label: 'Important', tone: StatusTone.danger, icon: Icons.priority_high_rounded, dense: true),
                      const SizedBox(width: AppSpacing.sm),
                    ],
                    Expanded(
                      child: Text(
                        '$category · ${Formatters.relative(notice.publishedAt)}',
                        style: theme.textTheme.bodySmall,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (unread)
                      Semantics(
                        label: 'Unread',
                        child: Container(
                          width: AppSizes.statusDot,
                          height: AppSizes.statusDot,
                          decoration: BoxDecoration(color: theme.colorScheme.primary, shape: BoxShape.circle),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  notice.title,
                  style: theme.textTheme.titleSmall?.copyWith(fontWeight: unread ? FontWeight.w700 : FontWeight.w500),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                if (!compact) ...[
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    notice.body.replaceAll('\n', ' '),
                    style: theme.textTheme.bodySmall,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (notice.attachments.isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.sm),
                    Row(
                      children: [
                        Icon(Icons.attach_file_rounded, size: AppSizes.iconXs, color: theme.colorScheme.onSurfaceVariant),
                        const SizedBox(width: AppSpacing.xs),
                        Text(Formatters.plural(notice.attachments.length, 'attachment'), style: theme.textTheme.bodySmall),
                      ],
                    ),
                  ],
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
