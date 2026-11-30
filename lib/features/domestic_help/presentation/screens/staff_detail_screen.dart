import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../l10n/l10n.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/utils/launchers.dart';
import '../../../../core/widgets/app_avatar.dart';
import '../../../../core/widgets/async_value_view.dart';
import '../../../../core/widgets/bottom_action_bar.dart';
import '../../../../core/widgets/info_row.dart';
import '../../../../core/widgets/layout.dart';
import '../../../../core/widgets/section_header.dart';
import '../../../../core/widgets/status_tone.dart';
import '../../../../shared/models/lookup_item.dart';
import '../../../../shared/services/reference_data/reference_data_providers.dart';
import '../../../auth/application/auth_providers.dart';
import '../../../auth/domain/app_user.dart';
import '../../application/domestic_help_providers.dart';
import '../../domain/domestic_staff.dart';
import '../widgets/staff_widgets.dart';

/// Staff profile, current attendance status and attendance timeline.
class StaffDetailScreen extends ConsumerWidget {
  const StaffDetailScreen({super.key, required this.staffId});

  final String staffId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final value = ref.watch(staffDetailProvider(staffId));
    final isGuard = ref.watch(currentUserProvider)?.role == UserRole.guard;
    final staff = value.value;

    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.staffProfile)),
      body: AsyncValueView<DomesticStaff>(
        value: value,
        onRetry: () => ref.invalidate(staffDetailProvider(staffId)),
        data: (staff) => ContentContainer(child: _StaffBody(staff: staff)),
      ),
      bottomNavigationBar: isGuard && staff != null
          ? BottomActionBar(child: StaffAttendanceButton(staff: staff, large: true))
          : null,
    );
  }
}

class _StaffBody extends ConsumerWidget {
  const _StaffBody({required this.staff});

  final DomesticStaff staff;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final category = lookupLabel(ref.watch(referenceDataOrDefaultsProvider).staffCategories, staff.categoryCode);
    final args = (staffId: staff.id, from: null);
    final attendance = ref.watch(attendanceProvider(args));
    final attendanceNotifier = ref.read(attendanceProvider(args).notifier);

    return RefreshIndicator(
      onRefresh: () async {
        ref.invalidate(staffDetailProvider(staff.id));
        await attendanceNotifier.refresh();
      },
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: AppSpacing.screenPadding,
        children: [
          Card(
            child: Padding(
              padding: AppSpacing.cardPadding,
              child: Row(
                children: [
                  AppAvatar(
                    name: staff.name,
                    imageUrl: staff.photoUrl,
                    size: AppSizes.avatarLg,
                    tone: staff.isInside ? StatusTone.success : StatusTone.neutral,
                  ),
                  Gaps.hLg,
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(staff.name, style: theme.textTheme.titleLarge),
                        Gaps.xs,
                        Row(
                          children: [
                            Icon(staffCategoryIcon(staff.categoryCode), size: AppSizes.iconSm, color: theme.colorScheme.onSurfaceVariant),
                            Gaps.hSm,
                            Text(category, style: theme.textTheme.bodyMedium),
                          ],
                        ),
                        Gaps.sm,
                        PresenceChip(isInside: staff.isInside, dense: false),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          Gaps.lg,
          InfoGroup(children: [
            InfoRow(icon: Icons.access_time_rounded, label: context.l10n.currentStatus, value: staffLastSeen(staff)),
            if (staff.mobile.isNotEmpty)
              InfoRow(
                icon: Icons.phone_outlined,
                label: context.l10n.mobile,
                value: Formatters.mobile(staff.mobile),
                trailing: IconButton(
                  tooltip: context.l10n.callName(staff.name),
                  icon: const Icon(Icons.call_outlined),
                  onPressed: () => callNumber(context, staff.mobile),
                ),
              ),
            InfoRow(
              icon: Icons.door_front_door_outlined,
              label: context.l10n.assignedFlats,
              value: staff.assignedFlats.map((f) => f.label).join(', '),
            ),
            if (staff.passNumber != null) InfoRow(icon: Icons.badge_outlined, label: context.l10n.staffPass, value: staff.passNumber!),
            if (staff.workingSince != null)
              InfoRow(icon: Icons.event_outlined, label: context.l10n.workingSince, value: Formatters.date(staff.workingSince!)),
          ]),
          Gaps.xl,
          SectionHeader(title: context.l10n.attendanceHistory, subtitle: context.l10n.attendanceHistorySub),
          Card(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.sm),
              child: attendance.when(
                skipLoadingOnReload: true,
                loading: () => const Padding(
                  padding: EdgeInsets.all(AppSpacing.lg),
                  child: Center(child: CircularProgressIndicator()),
                ),
                error: (error, _) => Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Text(AppException.from(error).message, style: theme.textTheme.bodySmall),
                ),
                data: (state) {
                  if (state.items.isEmpty) {
                    return Padding(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      child: Text(context.l10n.noAttendanceYet, style: theme.textTheme.bodyMedium),
                    );
                  }
                  return Column(
                    children: [
                      for (var i = 0; i < state.items.length; i++) ...[
                        if (i > 0) const Divider(),
                        AttendanceTile(record: state.items[i]),
                      ],
                      if (state.hasMore)
                        TextButton(
                          onPressed: state.isLoadingMore ? null : attendanceNotifier.loadMore,
                          child: Text(state.isLoadingMore ? context.l10n.loadingEllipsis : context.l10n.showMore),
                        ),
                    ],
                  );
                },
              ),
            ),
          ),
          Gaps.xl,
        ],
      ),
    );
  }
}
