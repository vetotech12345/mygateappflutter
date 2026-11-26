import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/app_spacing.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../core/widgets/async_value_view.dart';
import '../../../../core/widgets/dialogs.dart';
import '../../../../core/widgets/info_row.dart';
import '../../../../core/widgets/inline_banner.dart';
import '../../../../core/widgets/layout.dart';
import '../../../../core/widgets/section_header.dart';
import '../../../../core/widgets/status_tone.dart';
import '../../../auth/application/auth_providers.dart';
import '../../application/event_providers.dart';
import '../../domain/society_event.dart';
import '../event_ui.dart';

/// An event with its details and the resident's RSVP. The organizer can
/// cancel it.
class EventDetailScreen extends ConsumerStatefulWidget {
  const EventDetailScreen({super.key, required this.eventId});

  final String eventId;

  @override
  ConsumerState<EventDetailScreen> createState() => _EventDetailScreenState();
}

class _EventDetailScreenState extends ConsumerState<EventDetailScreen> {
  bool _busy = false;

  Future<void> _rsvp(SocietyEvent event, int people, String done) async {
    setState(() => _busy = true);
    try {
      await ref.read(eventActionsProvider).rsvp(event.id, people: people);
      if (mounted) context.showMessage(done);
    } catch (error) {
      if (mounted) context.showError(error);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _cancel(SocietyEvent event) async {
    final confirmed = await showConfirmDialog(
      context,
      title: 'Cancel this event?',
      message: 'Everyone who said they are coming will be told.',
      confirmLabel: 'Cancel event',
      cancelLabel: 'Keep it',
      destructive: true,
    );
    if (!confirmed || !mounted) return;
    try {
      await ref.read(eventActionsProvider).cancel(event.id);
      if (mounted) context.showMessage('Event cancelled. Attendees have been notified.');
    } catch (error) {
      if (mounted) context.showError(error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final value = ref.watch(eventDetailProvider(widget.eventId));
    final me = ref.watch(currentUserProvider)?.id;
    final event = value.value;
    final now = DateTime.now();
    final canCancel = event != null && event.acceptsRsvpAt(now) && event.organizerId != null && event.organizerId == me;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Event'),
        actions: [
          if (canCancel)
            TextButton(key: const ValueKey('cancel-event'), onPressed: () => _cancel(event), child: const Text('Cancel event')),
        ],
      ),
      body: AsyncValueView<SocietyEvent>(
        value: value,
        onRetry: () => ref.invalidate(eventDetailProvider(widget.eventId)),
        data: (event) => RefreshIndicator(
          onRefresh: () => ref.refresh(eventDetailProvider(widget.eventId).future),
          child: ContentContainer(child: _body(context, event, now)),
        ),
      ),
    );
  }

  Widget _body(BuildContext context, SocietyEvent event, DateTime now) {
    final theme = Theme.of(context);
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: AppSpacing.screenPadding,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            EventDateBadge(date: event.startsAt, dimmed: event.isCancelled || event.isOverAt(now)),
            Gaps.hLg,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(event.title, style: theme.textTheme.titleLarge),
                  Gaps.xs,
                  Row(
                    children: [
                      Icon(event.category.icon, size: AppSizes.iconSm, color: theme.colorScheme.onSurfaceVariant),
                      Gaps.hSm,
                      Text(event.category.label, style: theme.textTheme.bodyMedium),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
        Gaps.lg,
        if (event.isCancelled) ...[
          const InlineBanner(
            tone: StatusTone.danger,
            icon: Icons.event_busy_outlined,
            title: 'Cancelled',
            message: 'The organizer cancelled this event.',
          ),
          Gaps.lg,
        ],
        _RsvpCard(event: event, now: now, busy: _busy, onRsvp: (people, done) => _rsvp(event, people, done)),
        Gaps.xl,
        const SectionHeader(title: 'Details'),
        InfoGroup(
          children: [
            InfoRow(icon: Icons.schedule_rounded, label: 'When', value: event.whenLabel),
            InfoRow(icon: Icons.place_outlined, label: 'Where', value: event.venue),
            InfoRow(icon: Icons.person_outline_rounded, label: 'Organized by', value: event.organizerName),
            InfoRow(icon: Icons.people_outline_rounded, label: 'Going', value: Formatters.plural(event.goingCount, 'person', 'people')),
          ],
        ),
        if (event.description.isNotEmpty) ...[
          Gaps.xl,
          const SectionHeader(title: 'About'),
          Card(child: Padding(padding: AppSpacing.cardPadding, child: Text(event.description, style: theme.textTheme.bodyMedium))),
        ],
        Gaps.xl,
      ],
    );
  }
}

class _RsvpCard extends StatelessWidget {
  const _RsvpCard({required this.event, required this.now, required this.busy, required this.onRsvp});

  final SocietyEvent event;
  final DateTime now;
  final bool busy;
  final void Function(int people, String done) onRsvp;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    if (!event.acceptsRsvpAt(now)) {
      if (event.isCancelled) return const SizedBox.shrink();
      return InlineBanner(
        tone: StatusTone.neutral,
        icon: Icons.event_available_outlined,
        message: event.isGoing ? 'This event is over. You said you were going.' : 'This event is over.',
      );
    }
    final people = event.myPeople;
    if (people == null) {
      return Card(
        child: Padding(
          padding: AppSpacing.cardPadding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Are you coming?', style: theme.textTheme.titleSmall),
              Gaps.md,
              AppButton(
                key: const ValueKey('rsvp-going'),
                label: "I'm going",
                icon: Icons.check_rounded,
                isLoading: busy,
                onPressed: () => onRsvp(1, 'See you there!'),
              ),
            ],
          ),
        ),
      );
    }
    return Card(
      child: Padding(
        padding: AppSpacing.cardPadding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(Icons.check_circle_rounded, color: StatusTone.success.resolve(context).solid),
                Gaps.hSm,
                Expanded(child: Text("You're going", style: theme.textTheme.titleSmall)),
              ],
            ),
            Gaps.md,
            Row(
              children: [
                Expanded(child: Text('People coming with you, you included', style: theme.textTheme.bodyMedium)),
                IconButton(
                  tooltip: 'Fewer people',
                  onPressed: busy || people <= 1 ? null : () => onRsvp(people - 1, 'Updated to ${Formatters.plural(people - 1, 'person', 'people')}.'),
                  icon: const Icon(Icons.remove_circle_outline_rounded),
                ),
                Text('$people', key: const ValueKey('rsvp-people'), style: theme.textTheme.titleMedium),
                IconButton(
                  key: const ValueKey('rsvp-more'),
                  tooltip: 'More people',
                  onPressed: busy || people >= eventMaxPeople
                      ? null
                      : () => onRsvp(people + 1, 'Updated to ${Formatters.plural(people + 1, 'person', 'people')}.'),
                  icon: const Icon(Icons.add_circle_outline_rounded),
                ),
              ],
            ),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton(
                key: const ValueKey('rsvp-not-going'),
                onPressed: busy ? null : () => onRsvp(0, 'Okay, we have marked you as not coming.'),
                child: const Text("I can't make it"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
