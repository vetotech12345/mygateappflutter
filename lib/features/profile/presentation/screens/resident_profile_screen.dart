import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/app_spacing.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/utils/launchers.dart';
import '../../../../core/widgets/app_avatar.dart';
import '../../../../core/widgets/layout.dart';
import '../../../../core/widgets/loading_view.dart';
import '../../../../core/widgets/section_header.dart';
import '../../../../core/widgets/status_tone.dart';
import '../../../auth/application/auth_providers.dart';
import '../../../auth/domain/app_user.dart';
import '../widgets/demo_tools_card.dart';
import '../widgets/profile_widgets.dart';
import '../widgets/society_info_card.dart';

class ResidentProfileScreen extends ConsumerWidget {
  const ResidentProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    final resident = user?.resident;
    if (user == null || resident == null) return const Scaffold(body: LoadingView());
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: ContentContainer(
        child: ListView(
          padding: AppSpacing.screenPadding,
          children: [
            ProfileHeaderCard(
              user: user,
              badge: RoleBadge(
                label: resident.occupancy == OccupancyType.owner ? 'Owner' : 'Tenant',
                icon: Icons.home_outlined,
              ),
            ),
            Gaps.lg,
            SocietyInfoCard(user: user),
            Gaps.xl,
            SectionHeader(
              title: 'Family members',
              subtitle: resident.familyMembers.isEmpty ? null : Formatters.plural(resident.familyMembers.length, 'member'),
            ),
            Card(
              child: resident.familyMembers.isEmpty
                  ? Padding(
                      padding: AppSpacing.cardPadding,
                      child: Text(
                        'No family members added. Ask your society office to add them so they can use the app too.',
                        style: theme.textTheme.bodyMedium,
                      ),
                    )
                  : Column(
                      children: [
                        for (var i = 0; i < resident.familyMembers.length; i++) ...[
                          if (i > 0) const Divider(),
                          _FamilyTile(member: resident.familyMembers[i]),
                        ],
                      ],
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

class _FamilyTile extends StatelessWidget {
  const _FamilyTile({required this.member});

  final FamilyMember member;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: AppAvatar(name: member.name, size: AppSizes.avatarSm, tone: StatusTone.info),
      title: Text(member.name),
      subtitle: Text([member.relation, if (member.mobile != null) Formatters.mobile(member.mobile!)].join(' · ')),
      trailing: member.mobile == null
          ? null
          : IconButton(
              tooltip: 'Call ${member.name}',
              icon: const Icon(Icons.call_outlined),
              onPressed: () => callNumber(context, member.mobile!),
            ),
    );
  }
}
