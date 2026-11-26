import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/widgets/choice_chip_bar.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/paged_list_view.dart';
import '../../application/poll_providers.dart';
import '../../domain/poll.dart';
import '../poll_ui.dart';

class PollsScreen extends ConsumerStatefulWidget {
  const PollsScreen({super.key});

  @override
  ConsumerState<PollsScreen> createState() => _PollsScreenState();
}

class _PollsScreenState extends ConsumerState<PollsScreen> {
  PollScope _scope = PollScope.open;

  @override
  Widget build(BuildContext context) {
    final value = ref.watch(pollListProvider(_scope));
    final notifier = ref.read(pollListProvider(_scope).notifier);
    final now = DateTime.now();
    void create() => context.push(AppRoutes.residentNewPoll);

    return Scaffold(
      appBar: AppBar(title: const Text('Polls')),
      floatingActionButton: FloatingActionButton.extended(
        key: const ValueKey('new-poll'),
        heroTag: 'new-poll',
        onPressed: create,
        icon: const Icon(Icons.add_rounded),
        label: const Text('New poll'),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.sm),
            child: ChoiceChipBar<PollScope>(
              padding: AppSpacing.screenHorizontal,
              options: const [
                ChipOption(value: PollScope.open, label: 'Open'),
                ChipOption(value: PollScope.closed, label: 'Closed'),
              ],
              selected: _scope,
              onSelected: (scope) => setState(() => _scope = scope),
            ),
          ),
          Expanded(
            child: PagedListView<Poll>(
              value: value,
              onLoadMore: notifier.loadMore,
              onRefresh: notifier.refresh,
              padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.lg, AppSpacing.fabClearance),
              empty: EmptyState(
                icon: Icons.poll_outlined,
                title: _scope == PollScope.open ? 'No open polls' : 'No closed polls yet',
                message: 'Ask your neighbours anything: timings, new facilities, events.',
                actionLabel: _scope == PollScope.open ? 'Start a poll' : null,
                onAction: _scope == PollScope.open ? create : null,
              ),
              itemBuilder: (context, poll) => PollCard(
                poll: poll,
                now: now,
                onTap: () => context.push(AppRoutes.residentPoll(poll.id)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
