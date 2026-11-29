import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/app_spacing.dart';
import '../../../../core/widgets/layout.dart';
import '../../../../core/widgets/loading_view.dart';
import '../../../../core/widgets/section_header.dart';
import '../../../../core/widgets/status_chip.dart';
import '../../../../core/widgets/status_tone.dart';
import '../../../../l10n/l10n.dart';
import '../../../auth/application/auth_providers.dart';
import '../../../auth/domain/app_user.dart';
import '../../../guard/presentation/widgets/duty_status_card.dart';
import '../widgets/demo_tools_card.dart';
import '../widgets/profile_widgets.dart';
import '../widgets/society_info_card.dart';

class GuardProfileScreen extends ConsumerWidget {
  const GuardProfileScreen({super.key});

  static String _permissionLabel(AppLocalizations l10n, GuardPermission permission) => switch (permission) {
        GuardPermission.visitorEntry => l10n.permVisitorEntry,
        GuardPermission.deliveryEntry => l10n.permDeliveryEntry,
        GuardPermission.staffAttendance => l10n.permStaffAttendance,
        GuardPermission.vehicleEntry => l10n.permVehicleEntry,
      };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    final guard = user?.guard;
    if (user == null || guard == null) return const Scaffold(body: LoadingView());
    final l10n = context.l10n;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.profileTitle)),
      body: ContentContainer(
        child: ListView(
          padding: AppSpacing.screenPadding,
          children: [
            ProfileHeaderCard(user: user, badge: RoleBadge(label: l10n.securityStaff, icon: Icons.shield_outlined)),
            Gaps.lg,
            DutyStatusCard(guard: guard),
            Gaps.lg,
            SocietyInfoCard(user: user),
            Gaps.xl,
            SectionHeader(title: l10n.permissions, subtitle: l10n.assignedBySupervisor),
            Card(
              child: Padding(
                padding: AppSpacing.cardPadding,
                child: Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  children: [
                    for (final permission in GuardPermission.values)
                      StatusChip(
                        label: _permissionLabel(l10n, permission),
                        tone: guard.can(permission) ? StatusTone.success : StatusTone.neutral,
                        icon: guard.can(permission) ? Icons.check_rounded : Icons.block_rounded,
                      ),
                  ],
                ),
              ),
            ),
            Gaps.xl,
            const SettingsSection(),
            Gaps.xl,
            const DemoToolsCard(),
            Gaps.xl,
            const LogoutButton(),
            Gaps.xl,
          ],
        ),
      ),
    );
  }
}
