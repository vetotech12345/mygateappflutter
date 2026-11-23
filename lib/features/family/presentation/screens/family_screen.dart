import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/app_avatar.dart';
import '../../../../core/widgets/async_value_view.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/inline_banner.dart';
import '../../../../core/widgets/layout.dart';
import '../../../../core/widgets/loading_view.dart';
import '../../../../core/widgets/section_header.dart';
import '../../../../core/widgets/status_chip.dart';
import '../../../../core/widgets/status_tone.dart';
import '../../../auth/application/auth_providers.dart';
import '../../../auth/domain/app_user.dart';
import '../../application/family_providers.dart';
import '../../domain/household_member.dart';
import '../family_ui.dart';

/// Everyone living in the resident's flat. Family members can be added,
/// edited and removed; registered residents come from the society office.
class FamilyScreen extends ConsumerWidget {
  const FamilyScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    final resident = user?.resident;
    if (user == null || resident == null) return const Scaffold(body: LoadingView());
    final flat = resident.primaryFlat;
    final value = ref.watch(myHouseholdProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('My Family')),
      floatingActionButton: FloatingActionButton.extended(
        key: const ValueKey('add-family-member'),
        heroTag: 'add-family-member',
        onPressed: () => context.push(AppRoutes.residentNewFamilyMember),
        icon: const Icon(Icons.person_add_alt_1_rounded),
        label: const Text('Add member'),
      ),
      body: AsyncValueView<Household>(
        value: value,
        onRetry: () => ref.invalidate(householdProvider(flat.id)),
        data: (household) => RefreshIndicator(
          onRefresh: () => ref.refresh(householdProvider(flat.id).future),
          child: ContentContainer(
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.lg, AppSpacing.lg, AppSpacing.fabClearance),
              children: [
                Text('Flat ${flat.label} · ${resident.society.name}', style: theme.textTheme.bodyMedium),
                Gaps.md,
                _YouCard(user: user, you: household.you),
                Gaps.lg,
                const InlineBanner(
                  tone: StatusTone.info,
                  icon: Icons.health_and_safety_outlined,
                  message: 'Everyone with a phone number is alerted when someone in your flat raises an SOS. '
                      'Give app access so they can approve visitors from their own phone.',
                ),
                Gaps.xl,
                SectionHeader(
                  title: 'Living with you',
                  subtitle: household.others.isEmpty ? null : Formatters.plural(household.others.length, 'person', 'people'),
                ),
                if (household.others.isEmpty)
                  EmptyState(
                    compact: true,
                    icon: Icons.family_restroom_rounded,
                    title: 'No family members yet',
                    message: 'Add the people who live with you so security knows them and they get your alerts.',
                    actionLabel: 'Add member',
                    onAction: () => context.push(AppRoutes.residentNewFamilyMember),
                  )
                else
                  for (final member in household.others) ...[
                    HouseholdMemberCard(
                      member: member,
                      onTap: member.canBeEdited ? () => context.push(AppRoutes.residentEditFamilyMember(member.id)) : null,
                    ),
                    Gaps.md,
                  ],
                if (household.family.length >= maxFamilyMembers)
                  Text(
                    'Your flat has reached the limit of $maxFamilyMembers family members.',
                    style: theme.textTheme.bodySmall,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _YouCard extends StatelessWidget {
  const _YouCard({required this.user, required this.you});

  final AppUser user;
  final HouseholdMember? you;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final relation = you?.relation;
    final role = relation != null
        ? '${relation.label} · family member'
        : (user.resident?.occupancy == OccupancyType.tenant ? 'Tenant' : 'Owner');
    return Card(
      child: Padding(
        padding: AppSpacing.cardPadding,
        child: Row(
          children: [
            AppAvatar(name: user.displayName, imageUrl: user.avatarUrl, size: AppSizes.avatarMd),
            Gaps.hMd,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(user.displayName, style: theme.textTheme.titleSmall),
                  const SizedBox(height: AppSpacing.xxs),
                  Text('$role · ${Formatters.mobile(user.mobile)}', style: theme.textTheme.bodySmall),
                ],
              ),
            ),
            const StatusChip(label: 'You', tone: StatusTone.primary, dense: true),
          ],
        ),
      ),
    );
  }
}
