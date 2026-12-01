import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_routes.dart';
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
import '../../../family/application/family_providers.dart';
import '../../../family/domain/household_member.dart';
import '../../../family/presentation/family_ui.dart';
import '../widgets/demo_tools_card.dart';
import '../widgets/profile_widgets.dart';
import '../widgets/resident_settings.dart';
import '../widgets/society_info_card.dart';

class ResidentProfileScreen extends ConsumerWidget {
  const ResidentProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    final resident = user?.resident;
    if (user == null || resident == null) return const Scaffold(body: LoadingView());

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
            const _FamilySection(),
            Gaps.xl,
            // Notification preferences and theme; Support & Feedback and
            // Logout are in General Settings below.
            const SettingsSection(showLanguage: false),
            Gaps.xl,
            const ResidentSettings(),
            Gaps.xl,
            const DemoToolsCard(),
            Gaps.xl,
          ],
        ),
      ),
    );
  }
}

/// The first few people of the household, with a link to manage them.
class _FamilySection extends ConsumerWidget {
  const _FamilySection();

  static const _shown = 4;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final household = ref.watch(myHouseholdProvider).value;
    final others = household?.others ?? const <HouseholdMember>[];
    void manage() => context.push(AppRoutes.residentFamily);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(
          title: 'Family',
          subtitle: others.isEmpty ? null : Formatters.plural(others.length, 'person', 'people'),
          actionLabel: others.isEmpty ? 'Add' : 'Manage',
          onAction: manage,
        ),
        Card(
          child: others.isEmpty
              ? Padding(
                  padding: AppSpacing.cardPadding,
                  child: Text(
                    household == null
                        ? 'Loading your family…'
                        : 'No family members added yet. Add the people who live with you so they get your flat\'s alerts.',
                    style: theme.textTheme.bodyMedium,
                  ),
                )
              : Column(
                  children: [
                    for (var i = 0; i < others.length && i < _shown; i++) ...[
                      if (i > 0) const Divider(),
                      ListTile(
                        leading: AppAvatar(name: others[i].name, size: AppSizes.avatarSm, tone: StatusTone.info),
                        title: Text(others[i].name),
                        subtitle: Text(others[i].summary),
                        trailing: others[i].mobile == null
                            ? null
                            : IconButton(
                                tooltip: 'Call ${others[i].name}',
                                icon: const Icon(Icons.call_outlined),
                                onPressed: () => callNumber(context, others[i].mobile!),
                              ),
                      ),
                    ],
                    if (others.length > _shown) ...[
                      const Divider(),
                      ListTile(
                        title: Text('See all ${others.length}'),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: manage,
                      ),
                    ],
                  ],
                ),
        ),
      ],
    );
  }
}
