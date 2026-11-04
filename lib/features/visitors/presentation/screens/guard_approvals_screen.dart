import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/config/app_config.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/paged_list_view.dart';
import '../../../../core/widgets/status_tone.dart';
import '../../application/visitor_providers.dart';
import '../../domain/visitor.dart';
import '../../domain/visitor_repository.dart';
import '../widgets/visitor_card.dart';
import '../widgets/visitor_decision_buttons.dart';

/// Guard: requests waiting for residents, and visitors cleared for entry.
class GuardApprovalsScreen extends ConsumerStatefulWidget {
  const GuardApprovalsScreen({super.key, this.initialTab});

  /// `pending` or `approved`.
  final String? initialTab;

  @override
  ConsumerState<GuardApprovalsScreen> createState() => _GuardApprovalsScreenState();
}

class _GuardApprovalsScreenState extends ConsumerState<GuardApprovalsScreen> {
  Timer? _poller;

  @override
  void initState() {
    super.initState();
    // Keep statuses fresh while the guard waits at the gate.
    _poller = Timer.periodic(ref.read(appConfigProvider).approvalPollInterval, (_) {
      ref.invalidate(visitorListProvider((scope: VisitorScope.pending, search: '', status: null, from: null)));
    });
  }

  @override
  void dispose() {
    _poller?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      initialIndex: widget.initialTab == 'approved' ? 1 : 0,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Approvals'),
          actions: [
            IconButton(
              tooltip: 'Verify invite code',
              icon: const Icon(Icons.pin_outlined),
              onPressed: () => context.push(AppRoutes.guardVerifyPass),
            ),
          ],
          bottom: const TabBar(tabs: [Tab(text: 'Waiting'), Tab(text: 'Ready for entry')]),
        ),
        body: const TabBarView(
          children: [
            _ApprovalList(scope: VisitorScope.pending),
            _ApprovalList(scope: VisitorScope.expected),
          ],
        ),
      ),
    );
  }
}

class _ApprovalList extends ConsumerWidget {
  const _ApprovalList({required this.scope});

  final VisitorScope scope;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final args = (scope: scope, search: '', status: null, from: null);
    final value = ref.watch(visitorListProvider(args));
    final notifier = ref.read(visitorListProvider(args).notifier);
    final now = DateTime.now();
    return PagedListView<Visitor>(
      value: value,
      onLoadMore: notifier.loadMore,
      onRefresh: notifier.refresh,
      empty: scope == VisitorScope.pending
          ? const EmptyState(
              icon: Icons.hourglass_empty_rounded,
              title: 'Nothing waiting',
              message: 'Requests you send to residents appear here until they respond.',
              tone: StatusTone.success,
            )
          : const EmptyState(
              icon: Icons.how_to_reg_outlined,
              title: 'No one cleared yet',
              message: 'Approved and pre-invited visitors appear here, ready to mark entry.',
            ),
      padding: const EdgeInsets.all(AppSpacing.lg),
      itemBuilder: (context, visitor) => VisitorCard(
        visitor: visitor,
        highlightPending: true,
        onTap: () => context.push(AppRoutes.guardVisitor(visitor.id)),
        actions: switch (visitor.status) {
          VisitorStatus.approved => MarkEntryButton(visitor: visitor),
          VisitorStatus.preApproved when visitor.isPassValidAt(now) => MarkEntryButton(visitor: visitor),
          _ => null,
        },
      ),
    );
  }
}
