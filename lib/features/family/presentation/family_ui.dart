import 'package:flutter/material.dart';

import '../../../app/theme/app_spacing.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/launchers.dart';
import '../../../core/widgets/app_avatar.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/layout.dart';
import '../../../core/widgets/status_chip.dart';
import '../../../core/widgets/status_tone.dart';
import '../domain/household_member.dart';

extension HouseholdMemberUi on HouseholdMember {
  /// "Spouse · Child · +91 98765 43211"
  String get summary => [
        relation?.label ?? 'Registered resident',
        if (isMinor) 'Child',
        if (mobile != null) Formatters.mobile(mobile!),
      ].join(' · ');
}

/// One person in the household list.
class HouseholdMemberCard extends StatelessWidget {
  const HouseholdMemberCard({super.key, required this.member, this.onTap});

  final HouseholdMember member;

  /// `null` for people the resident cannot edit.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final mobile = member.mobile;
    return AppCard(
      key: ValueKey('family-member-${member.id}'),
      onTap: onTap,
      child: Row(
        children: [
          AppAvatar(
            name: member.name,
            size: AppSizes.avatarMd,
            tone: member.isRegisteredResident ? StatusTone.primary : StatusTone.info,
          ),
          Gaps.hMd,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(member.name, style: theme.textTheme.titleSmall, maxLines: 1, overflow: TextOverflow.ellipsis),
                const SizedBox(height: AppSpacing.xxs),
                Text(member.summary, style: theme.textTheme.bodySmall, maxLines: 2, overflow: TextOverflow.ellipsis),
                if (member.hasAppAccess || member.isRegisteredResident) ...[
                  const SizedBox(height: AppSpacing.sm),
                  Wrap(
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.xs,
                    children: [
                      if (member.isRegisteredResident)
                        const StatusChip(label: 'Owner / tenant', tone: StatusTone.primary, icon: Icons.verified_user_outlined, dense: true)
                      else if (member.hasAppAccess)
                        const StatusChip(label: 'App access', tone: StatusTone.success, icon: Icons.phone_android_rounded, dense: true),
                    ],
                  ),
                ],
              ],
            ),
          ),
          if (mobile != null)
            IconButton(
              tooltip: 'Call ${member.name}',
              icon: const Icon(Icons.call_outlined),
              onPressed: () => callNumber(context, mobile),
            ),
          if (onTap != null) Icon(Icons.chevron_right_rounded, color: theme.colorScheme.onSurfaceVariant),
        ],
      ),
    );
  }
}
