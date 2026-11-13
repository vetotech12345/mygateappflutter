import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/app_spacing.dart';
import '../../../../core/widgets/layout.dart';
import '../../../../core/widgets/loading_view.dart';
import '../../../../core/widgets/section_header.dart';
import '../../../../core/widgets/status_chip.dart';
import '../../../../core/widgets/status_tone.dart';
import '../../../auth/application/auth_providers.dart';
import '../../../auth/domain/app_user.dart';
import '../../../guard/presentation/widgets/duty_status_card.dart';
import '../widgets/demo_tools_card.dart';
import '../widgets/profile_widgets.dart';
import '../widgets/society_info_card.dart';

class GuardProfileScreen extends ConsumerWidget {
  const GuardProfileScreen({super.key});

  static String _permissionLabel(GuardPermission permission) => switch (permission) {
        GuardPermission.visitorEntry => 'Visitor entry & exit',
        GuardPermission.deliveryEntry => 'Delivery entry',
        GuardPermission.staffAttendance => 'Domestic staff attendance',
        GuardPermission.vehicleEntry => 'Vehicle entry, exit & parking',
      };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    final guard = user?.guard;
    if (user == null || guard == null) return const Scaffold(body: LoadingView());

    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: ContentContainer(
        child: ListView(
          padding: AppSpacing.screenPadding,
          children: [
            ProfileHeaderCard(user: user, badge: const RoleBadge(label: 'Security staff', icon: Icons.shield_outlined)),
            Gaps.lg,
            DutyStatusCard(guard: guard),
            Gaps.lg,
            SocietyInfoCard(user: user),
            Gaps.xl,
            const SectionHeader(title: 'Permissions', subtitle: 'Assigned by your supervisor'),
            Card(
              child: Padding(
                padding: AppSpacing.cardPadding,
                child: Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  children: [
                    for (final permission in GuardPermission.values)
                      StatusChip(
                        label: _permissionLabel(permission),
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
