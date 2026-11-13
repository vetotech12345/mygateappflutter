import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/app_spacing.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../core/widgets/dialogs.dart';
import '../../../../core/widgets/status_chip.dart';
import '../../../../core/widgets/status_tone.dart';
import '../../../../shared/models/society_refs.dart';
import '../../../auth/domain/app_user.dart';
import '../../application/society_providers.dart';

/// Every society membership of the user, with a switch action for the ones
/// the mobile app can use. Society creation and administration are not
/// available here: they belong to the admin dashboard.
class SocietyMembershipsCard extends ConsumerWidget {
  const SocietyMembershipsCard({super.key, required this.user});

  final AppUser user;

  Future<void> _switch(BuildContext context, WidgetRef ref, SocietyMembership membership) async {
    final confirmed = await showConfirmDialog(
      context,
      title: 'Switch to ${membership.societyName}?',
      message: 'The app will show your ${membership.roleLabel.toLowerCase()} account, flats and parking in '
          '${membership.societyName}.',
      confirmLabel: 'Switch society',
    );
    if (!confirmed || !context.mounted) return;
    try {
      final updated = await ref.read(societySwitchControllerProvider.notifier).switchTo(membership.societyId);
      if (context.mounted) context.showMessage('Now using ${updated.society?.name ?? membership.societyName}.');
    } catch (error) {
      if (context.mounted) context.showError(error);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final switching = ref.watch(societySwitchControllerProvider);
    final activeId = user.currentSocietyId;
    final memberships = user.memberships.isEmpty && user.society != null
        ? [
            SocietyMembership(
              societyId: user.society!.id,
              societyName: user.society!.name,
              roleCode: user.role == UserRole.guard ? 'GUARD' : 'RESIDENT',
              status: MembershipStatus.active,
            ),
          ]
        : user.memberships;
    return Card(
      child: Column(
        children: [
          for (var i = 0; i < memberships.length; i++) ...[
            if (i > 0) const Divider(height: 1),
            _MembershipTile(
              membership: memberships[i],
              isActive: memberships[i].societyId == activeId,
              isSwitching: switching == memberships[i].societyId,
              canSwitch: switching == null &&
                  memberships[i].isActive &&
                  memberships[i].isSupportedInApp &&
                  memberships[i].societyId != activeId,
              onSwitch: () => _switch(context, ref, memberships[i]),
            ),
          ],
          if (user.hasMultipleSocieties)
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSpacing.lg, 0, AppSpacing.lg, AppSpacing.md),
              child: Text(
                'Switching changes which society the app works in. Your access in each society is decided by '
                'its office.',
                style: theme.textTheme.bodySmall,
              ),
            ),
        ],
      ),
    );
  }
}

class _MembershipTile extends StatelessWidget {
  const _MembershipTile({
    required this.membership,
    required this.isActive,
    required this.isSwitching,
    required this.canSwitch,
    required this.onSwitch,
  });

  final SocietyMembership membership;
  final bool isActive;
  final bool isSwitching;
  final bool canSwitch;
  final VoidCallback onSwitch;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final m = membership;
    final (statusLabel, tone) = switch (m.status) {
      MembershipStatus.active => ('Active', StatusTone.success),
      MembershipStatus.pending => ('Awaiting approval', StatusTone.warning),
      MembershipStatus.inactive => ('Inactive', StatusTone.neutral),
    };
    return Padding(
      key: ValueKey('membership-${m.societyId}'),
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.md),
      child: Row(
        children: [
          ToneIcon(
            icon: isActive ? Icons.apartment_rounded : Icons.domain_rounded,
            tone: isActive ? StatusTone.primary : StatusTone.neutral,
            size: AppSizes.avatarSm,
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(m.societyName, style: theme.textTheme.titleSmall),
                const SizedBox(height: AppSpacing.xxs),
                Wrap(
                  spacing: AppSpacing.xs,
                  runSpacing: AppSpacing.xxs,
                  children: [
                    StatusChip(label: m.roleLabel, tone: StatusTone.info, dense: true),
                    StatusChip(label: statusLabel, tone: tone, dense: true),
                    if (isActive) const StatusChip(label: 'Current', tone: StatusTone.primary, icon: Icons.check_rounded, dense: true),
                  ],
                ),
                if (!m.isSupportedInApp)
                  Text('Managed from the admin dashboard', style: theme.textTheme.bodySmall),
              ],
            ),
          ),
          if (canSwitch || isSwitching)
            AppButton.tonal(
              key: ValueKey('switch-${m.societyId}'),
              label: 'Switch',
              expand: false,
              isLoading: isSwitching,
              onPressed: canSwitch ? onSwitch : null,
            ),
        ],
      ),
    );
  }
}
