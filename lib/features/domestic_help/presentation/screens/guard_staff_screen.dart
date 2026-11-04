import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/widgets/app_search_field.dart';
import '../../../../core/widgets/choice_chip_bar.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/inline_banner.dart';
import '../../../../core/widgets/paged_list_view.dart';
import '../../../../core/widgets/status_tone.dart';
import '../../../auth/application/auth_providers.dart';
import '../../../auth/domain/app_user.dart';
import '../../application/domestic_help_providers.dart';
import '../../domain/domestic_staff.dart';
import '../widgets/staff_widgets.dart';

/// Guard: search registered staff and record check-in / check-out.
class GuardStaffScreen extends ConsumerStatefulWidget {
  const GuardStaffScreen({super.key});

  @override
  ConsumerState<GuardStaffScreen> createState() => _GuardStaffScreenState();
}

class _GuardStaffScreenState extends ConsumerState<GuardStaffScreen> {
  String _search = '';
  StaffPresence _presence = StaffPresence.all;

  @override
  Widget build(BuildContext context) {
    final args = (search: _search, presence: _presence);
    final value = ref.watch(staffListProvider(args));
    final notifier = ref.read(staffListProvider(args).notifier);
    final canRecord = ref.watch(currentUserProvider)?.guard?.can(GuardPermission.staffAttendance) ?? false;

    return Scaffold(
      appBar: AppBar(title: const Text('Domestic help')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.sm, AppSpacing.lg, AppSpacing.sm),
            child: AppSearchField(
              hint: 'Search name, flat, mobile or pass no.',
              onChanged: (value) => setState(() => _search = value),
            ),
          ),
          ChoiceChipBar<StaffPresence>(
            padding: AppSpacing.screenHorizontal,
            options: const [
              ChipOption(value: StaffPresence.all, label: 'All staff'),
              ChipOption(value: StaffPresence.inside, label: 'Inside'),
              ChipOption(value: StaffPresence.outside, label: 'Outside'),
            ],
            selected: _presence,
            onSelected: (value) => setState(() => _presence = value),
          ),
          if (!canRecord)
            const Padding(
              padding: EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.lg, 0),
              child: InlineBanner(
                message: 'You can view staff, but recording their attendance needs permission from your supervisor.',
                tone: StatusTone.warning,
                icon: Icons.lock_outline_rounded,
              ),
            ),
          Expanded(
            child: PagedListView<DomesticStaff>(
              value: value,
              onLoadMore: notifier.loadMore,
              onRefresh: notifier.refresh,
              empty: EmptyState(
                icon: Icons.person_search_outlined,
                title: _search.isEmpty ? 'No staff found' : 'No staff match "$_search"',
                message: 'Only staff registered by the society office can be checked in.',
              ),
              itemBuilder: (context, staff) => StaffCard(
                staff: staff,
                onTap: () => context.push(AppRoutes.guardStaffMember(staff.id)),
                actions: canRecord ? StaffAttendanceButton(staff: staff) : null,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
