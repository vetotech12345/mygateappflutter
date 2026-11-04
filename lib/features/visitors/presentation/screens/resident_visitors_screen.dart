import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/widgets/app_search_field.dart';
import '../../../../core/widgets/choice_chip_bar.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/paged_list_view.dart';
import '../../../../core/widgets/status_tone.dart';
import '../../application/visitor_providers.dart';
import '../../domain/visitor.dart';
import '../../domain/visitor_repository.dart';
import '../widgets/visitor_card.dart';
import '../widgets/visitor_decision_buttons.dart';

/// Resident "Visitors" tab: pending approvals, expected visitors and history.
class ResidentVisitorsScreen extends ConsumerStatefulWidget {
  const ResidentVisitorsScreen({super.key, this.initialTab});

  /// `pending`, `expected` or `history`.
  final String? initialTab;

  @override
  ConsumerState<ResidentVisitorsScreen> createState() => _ResidentVisitorsScreenState();
}

class _ResidentVisitorsScreenState extends ConsumerState<ResidentVisitorsScreen> with SingleTickerProviderStateMixin {
  static const _tabs = ['pending', 'expected', 'history'];
  late final TabController _controller = TabController(length: _tabs.length, vsync: this, initialIndex: _indexOf(widget.initialTab));

  static int _indexOf(String? tab) => tab == null ? 0 : _tabs.indexOf(tab).clamp(0, _tabs.length - 1);

  @override
  void didUpdateWidget(covariant ResidentVisitorsScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialTab != oldWidget.initialTab && widget.initialTab != null) {
      _controller.animateTo(_indexOf(widget.initialTab));
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pendingCount = ref
            .watch(visitorListProvider((scope: VisitorScope.pending, search: '', status: null, from: null)))
            .value
            ?.items
            .length ??
        0;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Visitors'),
        bottom: TabBar(
          controller: _controller,
          tabs: [
            Tab(
              child: Badge.count(
                count: pendingCount,
                isLabelVisible: pendingCount > 0,
                offset: const Offset(AppSpacing.md, -AppSpacing.xs),
                child: const Text('Pending'),
              ),
            ),
            const Tab(text: 'Expected'),
            const Tab(text: 'History'),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'invite-visitor',
        onPressed: () => context.push(AppRoutes.residentInvite),
        icon: const Icon(Icons.person_add_alt_1_rounded),
        label: const Text('Invite'),
      ),
      body: TabBarView(
        controller: _controller,
        children: const [
          _VisitorScopeList(scope: VisitorScope.pending),
          _VisitorScopeList(scope: VisitorScope.expected),
          _VisitorHistory(),
        ],
      ),
    );
  }
}

class _VisitorScopeList extends ConsumerWidget {
  const _VisitorScopeList({required this.scope});

  final VisitorScope scope;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final args = (scope: scope, search: '', status: null, from: null);
    final value = ref.watch(visitorListProvider(args));
    final notifier = ref.read(visitorListProvider(args).notifier);
    final isPending = scope == VisitorScope.pending;
    return PagedListView<Visitor>(
      value: value,
      onLoadMore: notifier.loadMore,
      onRefresh: notifier.refresh,
      padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.lg, AppSpacing.lg, AppSpacing.fabClearance),
      empty: isPending
          ? const EmptyState(
              icon: Icons.verified_user_outlined,
              title: 'No one is waiting',
              message: "When a visitor arrives at the gate for your flat, you'll be asked to approve them here.",
              tone: StatusTone.success,
            )
          : EmptyState(
              icon: Icons.event_available_outlined,
              title: 'No expected visitors',
              message: 'Invite guests in advance so they can enter with a code.',
              actionLabel: 'Invite a visitor',
              onAction: () => GoRouter.of(context).push(AppRoutes.residentInvite),
            ),
      itemBuilder: (context, visitor) => VisitorCard(
        visitor: visitor,
        highlightPending: isPending,
        onTap: () => context.push(AppRoutes.residentVisitor(visitor.id)),
        actions: visitor.status == VisitorStatus.pending ? VisitorDecisionButtons(visitor: visitor) : null,
      ),
    );
  }
}

class _VisitorHistory extends ConsumerStatefulWidget {
  const _VisitorHistory();

  @override
  ConsumerState<_VisitorHistory> createState() => _VisitorHistoryState();
}

class _VisitorHistoryState extends ConsumerState<_VisitorHistory> {
  String _search = '';
  VisitorStatus? _status;

  static const _filters = [
    ChipOption<VisitorStatus?>(value: null, label: 'All'),
    ChipOption<VisitorStatus?>(value: VisitorStatus.checkedIn, label: 'Inside'),
    ChipOption<VisitorStatus?>(value: VisitorStatus.checkedOut, label: 'Exited'),
    ChipOption<VisitorStatus?>(value: VisitorStatus.rejected, label: 'Rejected'),
    ChipOption<VisitorStatus?>(value: VisitorStatus.preApproved, label: 'Invites'),
    ChipOption<VisitorStatus?>(value: VisitorStatus.expired, label: 'Expired'),
    ChipOption<VisitorStatus?>(value: VisitorStatus.cancelled, label: 'Cancelled'),
  ];

  @override
  Widget build(BuildContext context) {
    final args = (scope: VisitorScope.history, search: _search, status: _status, from: null);
    final value = ref.watch(visitorListProvider(args));
    final notifier = ref.read(visitorListProvider(args).notifier);
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.lg, AppSpacing.lg, AppSpacing.sm),
          child: AppSearchField(hint: 'Search name, mobile or purpose', onChanged: (v) => setState(() => _search = v)),
        ),
        ChoiceChipBar<VisitorStatus?>(
          options: _filters,
          selected: _status,
          onSelected: (status) => setState(() => _status = status),
          padding: AppSpacing.screenHorizontal,
        ),
        Expanded(
          child: PagedListView<Visitor>(
            value: value,
            onLoadMore: notifier.loadMore,
            onRefresh: notifier.refresh,
            padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.lg, AppSpacing.fabClearance),
            empty: EmptyState(
              icon: Icons.history_rounded,
              title: _search.isEmpty && _status == null ? 'No visitor history yet' : 'No matching visitors',
              message: _search.isEmpty && _status == null ? null : 'Try a different search or filter.',
            ),
            itemBuilder: (context, visitor) => VisitorCard(
              visitor: visitor,
              onTap: () => context.push(AppRoutes.residentVisitor(visitor.id)),
            ),
          ),
        ),
      ],
    );
  }
}
