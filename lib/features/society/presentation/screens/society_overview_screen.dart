import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/utils/launchers.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/error_view.dart';
import '../../../../core/widgets/info_row.dart';
import '../../../../core/widgets/inline_banner.dart';
import '../../../../core/widgets/layout.dart';
import '../../../../core/widgets/loading_view.dart';
import '../../../../core/widgets/section_header.dart';
import '../../../../core/widgets/status_chip.dart';
import '../../../../core/widgets/status_tone.dart';
import '../../../../shared/models/society_refs.dart';
import '../../../../shared/widgets/demo_mode_badge.dart';
import '../../../auth/application/auth_providers.dart';
import '../../../auth/domain/app_user.dart';
import '../../../parking/application/parking_providers.dart';
import '../../../parking/domain/parking_models.dart';
import '../../../parking/presentation/shared/parking_ui.dart';
import '../../application/society_providers.dart';
import '../widgets/society_switcher.dart';

/// Society information for residents (flats) and guards (gate), memberships,
/// parking rules and parking areas. Read-only: societies are created and
/// administered from the admin dashboard.
class SocietyOverviewScreen extends ConsumerWidget {
  const SocietyOverviewScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    final society = user?.society;
    if (user == null || society == null) return const Scaffold(body: LoadingView());
    final parkingAvailable = ref.watch(parkingAvailableProvider);
    final isGuard = user.role == UserRole.guard;

    return Scaffold(
      appBar: AppBar(title: const Text('My society')),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(parkingConfigProvider);
          await ref.refresh(mySocietyProvider.future).then((_) {}, onError: (_) {});
        },
        child: ContentContainer(
          child: ListView(
            padding: AppSpacing.screenPadding,
            children: [
              _SocietyHeader(user: user, society: society),
              Gaps.xl,
              const SectionHeader(title: 'Address & contacts'),
              const _SocietyContacts(),
              Gaps.xl,
              if (isGuard) ...[
                const SectionHeader(title: 'Your assignment'),
                _GuardAssignment(guard: user.guard!),
              ] else ...[
                SectionHeader(
                  title: user.resident!.flats.length > 1 ? 'Your flats' : 'Your flat',
                  subtitle: user.resident!.occupancy == OccupancyType.owner ? 'Owner' : 'Tenant',
                ),
                for (final flat in user.resident!.flats) ...[
                  _FlatCard(flat: flat, isPrimary: flat == user.resident!.primaryFlat),
                  Gaps.md,
                ],
              ],
              Gaps.lg,
              const SectionHeader(title: 'Society memberships'),
              SocietyMembershipsCard(user: user),
              if (parkingAvailable) ...[
                Gaps.xl,
                const SectionHeader(title: 'Parking rules'),
                const _ParkingRules(),
                Gaps.xl,
                AppButton.tonal(
                  key: const ValueKey('society-parking-action'),
                  label: isGuard ? 'Open vehicles & parking' : 'Manage parking & vehicles',
                  icon: Icons.local_parking_rounded,
                  onPressed: () => context.push(isGuard ? AppRoutes.guardParking : AppRoutes.residentParking),
                ),
              ],
              Gaps.xl,
            ],
          ),
        ),
      ),
    );
  }
}

class _SocietyHeader extends StatelessWidget {
  const _SocietyHeader({required this.user, required this.society});

  final AppUser user;
  final SocietyRef society;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final semantic = context.semanticColors;
    final membership = user.memberships.where((m) => m.societyId == society.id).firstOrNull;
    return Container(
      decoration: BoxDecoration(gradient: semantic.heroGradient, borderRadius: AppRadius.xlAll),
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.apartment_rounded, color: semantic.onHero, size: AppSizes.iconXl),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(society.name, style: theme.textTheme.titleLarge?.copyWith(color: semantic.onHero)),
                    if (society.city != null)
                      Text(society.city!, style: theme.textTheme.bodyMedium?.copyWith(color: semantic.onHeroMuted)),
                  ],
                ),
              ),
            ],
          ),
          Gaps.md,
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              StatusChip(
                label: user.role == UserRole.guard ? 'Security staff' : 'Resident',
                tone: StatusTone.info,
                icon: user.role == UserRole.guard ? Icons.shield_outlined : Icons.home_outlined,
              ),
              StatusChip(
                label: membership == null || membership.isActive ? 'Active member' : 'Membership pending',
                tone: membership == null || membership.isActive ? StatusTone.success : StatusTone.warning,
                icon: Icons.verified_rounded,
              ),
              const DemoModeBadge(),
            ],
          ),
        ],
      ),
    );
  }
}

class _SocietyContacts extends ConsumerWidget {
  const _SocietyContacts();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final value = ref.watch(mySocietyProvider);
    return value.when(
      skipLoadingOnRefresh: true,
      loading: () => const Padding(padding: EdgeInsets.all(AppSpacing.lg), child: LinearProgressIndicator()),
      error: (error, _) => error is FeatureUnavailableException
          ? InlineBanner(
              key: const ValueKey('society-profile-unavailable'),
              message: error.message,
              tone: StatusTone.info,
              icon: Icons.info_outline_rounded,
            )
          : ErrorView(error: error, compact: true, onRetry: () => ref.invalidate(mySocietyProvider)),
      data: (profile) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InfoGroup(children: [
            if (profile.fullAddress != null) InfoRow(icon: Icons.place_outlined, label: 'Address', value: profile.fullAddress!),
            if (profile.contactPhone != null)
              InfoRow(
                icon: Icons.call_outlined,
                label: 'Society office',
                value: profile.contactPhone!,
                trailing: IconButton(
                  tooltip: 'Call the society office',
                  icon: const Icon(Icons.call_rounded),
                  onPressed: () => callNumber(context, profile.contactPhone!),
                ),
              ),
            if (profile.contactEmail != null) InfoRow(icon: Icons.mail_outline_rounded, label: 'Email', value: profile.contactEmail!),
            if (profile.officeHours != null) InfoRow(icon: Icons.schedule_rounded, label: 'Office hours', value: profile.officeHours!),
            if (profile.code != null) InfoRow(icon: Icons.tag_rounded, label: 'Society code', value: profile.code!),
          ]),
          if (profile.towers.isNotEmpty) ...[
            Gaps.md,
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: [
                for (final tower in profile.towers)
                  StatusChip(
                    label: [
                      tower.name,
                      if (tower.floorCount != null) '${tower.floorCount} floors',
                      if (tower.wings.isNotEmpty) 'wings ${tower.wings.join(', ')}',
                    ].join(' · '),
                    tone: StatusTone.neutral,
                    icon: Icons.domain_rounded,
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _FlatCard extends ConsumerWidget {
  const _FlatCard({required this.flat, required this.isPrimary});

  final FlatRef flat;
  final bool isPrimary;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final details = ref.watch(flatDetailsProvider(flat.id)).value;
    return AppCard(
      key: ValueKey('flat-${flat.id}'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const ToneIcon(icon: Icons.door_front_door_outlined, tone: StatusTone.primary),
              const SizedBox(width: AppSpacing.md),
              Expanded(child: Text('Flat ${flat.label}', style: theme.textTheme.titleMedium)),
              if (isPrimary) const StatusChip(label: 'Primary', tone: StatusTone.success, dense: true),
            ],
          ),
          Gaps.sm,
          InfoRow(
            icon: Icons.domain_rounded,
            label: 'Tower',
            value: details?.towerName ?? flat.towerLabel,
          ),
          if ((details?.wing ?? flat.wing) != null)
            InfoRow(icon: Icons.call_split_rounded, label: 'Wing', value: (details?.wing ?? flat.wing)!),
          if (details?.floorLabel != null) InfoRow(icon: Icons.stairs_outlined, label: 'Floor', value: details!.floorLabel!),
          InfoRow(icon: Icons.tag_rounded, label: 'Flat number', value: flat.number),
          if (details?.flatType != null || details?.areaSqft != null)
            InfoRow(
              icon: Icons.square_foot_rounded,
              label: 'Type & size',
              value: [?details?.flatType, if (details?.areaSqft != null) '${details!.areaSqft} sq ft'].join(' · '),
            ),
        ],
      ),
    );
  }
}

class _GuardAssignment extends StatelessWidget {
  const _GuardAssignment({required this.guard});

  final GuardProfile guard;

  @override
  Widget build(BuildContext context) {
    return InfoGroup(children: [
      InfoRow(icon: Icons.sensor_door_outlined, label: 'Assigned gate', value: guard.gate.name),
      if (guard.shiftLabel != null) InfoRow(icon: Icons.schedule_rounded, label: 'Shift', value: guard.shiftLabel!),
      InfoRow(
        icon: Icons.verified_user_outlined,
        label: 'Duty status',
        value: guard.isOnDuty ? 'On duty' : 'Off duty',
        trailing: StatusChip(
          label: guard.isOnDuty ? 'On duty' : 'Off duty',
          tone: guard.isOnDuty ? StatusTone.success : StatusTone.warning,
          dense: true,
        ),
      ),
    ]);
  }
}

class _ParkingRules extends ConsumerWidget {
  const _ParkingRules();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final value = ref.watch(parkingConfigProvider);
    return value.when(
      skipLoadingOnRefresh: true,
      loading: () => const Padding(padding: EdgeInsets.all(AppSpacing.lg), child: LinearProgressIndicator()),
      error: (error, _) => ErrorView(error: error, compact: true, onRetry: () => ref.invalidate(parkingConfigProvider)),
      data: (config) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (config.rules.isEmpty) Text('No parking rules published yet.', style: theme.textTheme.bodyMedium),
                for (final (index, rule) in config.rules.indexed)
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('${index + 1}.', style: theme.textTheme.titleSmall),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(child: Text(rule, style: theme.textTheme.bodyMedium)),
                      ],
                    ),
                  ),
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.xs,
                  children: [
                    StatusChip(
                      label: config.visitorParkingEnabled ? 'Visitor parking offered' : 'No visitor parking',
                      tone: config.visitorParkingEnabled ? StatusTone.success : StatusTone.neutral,
                      dense: true,
                    ),
                    StatusChip(
                      label: config.paidParkingEnabled ? 'Paid parking offered' : 'No paid parking',
                      tone: config.paidParkingEnabled ? StatusTone.highlight : StatusTone.neutral,
                      dense: true,
                    ),
                    StatusChip(label: 'Up to ${config.maxVehiclesPerFlat} vehicles per flat', tone: StatusTone.info, dense: true),
                  ],
                ),
              ],
            ),
          ),
          Gaps.xl,
          const SectionHeader(title: 'Parking areas', subtitle: 'Configured by the society office'),
          for (final area in config.areas) ...[
            _AreaRow(area: area),
            Gaps.sm,
          ],
        ],
      ),
    );
  }
}

class _AreaRow extends StatelessWidget {
  const _AreaRow({required this.area});

  final ParkingArea area;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AppCard(
      key: ValueKey('society-area-${area.id}'),
      padding: AppSpacing.cardPaddingCompact,
      child: Row(
        children: [
          ToneIcon(icon: area.usage.icon, tone: area.usage.tone, size: AppSizes.avatarSm),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(area.name, style: theme.textTheme.titleSmall),
                Text(
                  [
                    area.usage.label,
                    if (area.level != null) 'Level ${area.level}',
                    if (area.vehicleTypes.isNotEmpty) area.vehicleTypes.map((t) => t.label).join('/'),
                  ].join(' · '),
                  style: theme.textTheme.bodySmall,
                ),
                if (area.notes != null) Text(area.notes!, style: theme.textTheme.bodySmall),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text('${area.totalSlots} slots', style: theme.textTheme.labelLarge),
              if (area.isReserved) const StatusChip(label: 'Reserved', tone: StatusTone.warning, dense: true),
            ],
          ),
        ],
      ),
    );
  }
}
