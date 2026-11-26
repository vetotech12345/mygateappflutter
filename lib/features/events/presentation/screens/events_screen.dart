import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/widgets/choice_chip_bar.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/paged_list_view.dart';
import '../../application/event_providers.dart';
import '../../domain/society_event.dart';
import '../event_ui.dart';

class EventsScreen extends ConsumerStatefulWidget {
  const EventsScreen({super.key});

  @override
  ConsumerState<EventsScreen> createState() => _EventsScreenState();
}

class _EventsScreenState extends ConsumerState<EventsScreen> {
  EventScope _scope = EventScope.upcoming;

  @override
  Widget build(BuildContext context) {
    final value = ref.watch(eventListProvider(_scope));
    final notifier = ref.read(eventListProvider(_scope).notifier);
    final now = DateTime.now();
    void create() => context.push(AppRoutes.residentNewEvent);

    return Scaffold(
      appBar: AppBar(title: const Text('Events')),
      floatingActionButton: FloatingActionButton.extended(
        key: const ValueKey('new-event'),
        heroTag: 'new-event',
        onPressed: create,
        icon: const Icon(Icons.add_rounded),
        label: const Text('New event'),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.sm),
            child: ChoiceChipBar<EventScope>(
              padding: AppSpacing.screenHorizontal,
              options: const [
                ChipOption(value: EventScope.upcoming, label: 'Upcoming'),
                ChipOption(value: EventScope.past, label: 'Past'),
              ],
              selected: _scope,
              onSelected: (scope) => setState(() => _scope = scope),
            ),
          ),
          Expanded(
            child: PagedListView<SocietyEvent>(
              value: value,
              onLoadMore: notifier.loadMore,
              onRefresh: notifier.refresh,
              padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.lg, AppSpacing.fabClearance),
              empty: EmptyState(
                icon: Icons.event_outlined,
                title: _scope == EventScope.upcoming ? 'No upcoming events' : 'No past events',
                message: 'Festivals, meetings, sports or a workshop: plan it here and see who is coming.',
                actionLabel: _scope == EventScope.upcoming ? 'Plan an event' : null,
                onAction: _scope == EventScope.upcoming ? create : null,
              ),
              itemBuilder: (context, event) => EventCard(
                event: event,
                now: now,
                onTap: () => context.push(AppRoutes.residentEvent(event.id)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
