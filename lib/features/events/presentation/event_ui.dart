import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../app/theme/app_spacing.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/layout.dart';
import '../../../core/widgets/status_chip.dart';
import '../../../core/widgets/status_tone.dart';
import '../domain/society_event.dart';

extension EventCategoryUi on EventCategory {
  IconData get icon => switch (this) {
        EventCategory.festival => Icons.celebration_outlined,
        EventCategory.meeting => Icons.groups_outlined,
        EventCategory.sports => Icons.sports_gymnastics_rounded,
        EventCategory.kids => Icons.child_friendly_outlined,
        EventCategory.workshop => Icons.school_outlined,
        EventCategory.other => Icons.event_outlined,
      };
}

extension SocietyEventUi on SocietyEvent {
  /// "Today, 6:30 PM – 10:00 PM" (end date shown when it differs).
  String get whenLabel {
    final end = Formatters.isSameDay(startsAt, endsAt) ? Formatters.time(endsAt) : Formatters.smartDateTime(endsAt);
    return '${Formatters.smartDateTime(startsAt)} – $end';
  }
}

/// Calendar-style day badge.
class EventDateBadge extends StatelessWidget {
  const EventDateBadge({super.key, required this.date, this.dimmed = false});

  final DateTime date;
  final bool dimmed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = (dimmed ? StatusTone.neutral : StatusTone.primary).resolve(context);
    return Container(
      width: AppSizes.avatarLg,
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      decoration: BoxDecoration(color: colors.background, borderRadius: AppRadius.mdAll),
      child: Column(
        children: [
          Text(DateFormat('MMM').format(date).toUpperCase(), style: theme.textTheme.labelSmall?.copyWith(color: colors.foreground)),
          Text('${date.day}', style: theme.textTheme.titleLarge?.copyWith(color: colors.foreground)),
        ],
      ),
    );
  }
}

class EventCard extends StatelessWidget {
  const EventCard({super.key, required this.event, required this.now, this.onTap});

  final SocietyEvent event;
  final DateTime now;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final over = event.isOverAt(now);
    return AppCard(
      key: ValueKey('event-${event.id}'),
      onTap: onTap,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          EventDateBadge(date: event.startsAt, dimmed: over || event.isCancelled),
          Gaps.hMd,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(event.title, style: theme.textTheme.titleSmall, maxLines: 2, overflow: TextOverflow.ellipsis),
                const SizedBox(height: AppSpacing.xxs),
                Text('${Formatters.time(event.startsAt)} · ${event.venue}', style: theme.textTheme.bodySmall, maxLines: 1, overflow: TextOverflow.ellipsis),
                Gaps.sm,
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.xs,
                  children: [
                    if (event.isCancelled)
                      const StatusChip(label: 'Cancelled', tone: StatusTone.danger, icon: Icons.event_busy_outlined, dense: true)
                    else if (event.isHappeningAt(now))
                      const StatusChip(label: 'Happening now', tone: StatusTone.success, icon: Icons.circle, dense: true),
                    StatusChip(
                      label: '${event.goingCount} going',
                      tone: StatusTone.neutral,
                      icon: Icons.people_outline_rounded,
                      dense: true,
                    ),
                    if (event.isGoing && !event.isCancelled)
                      StatusChip(
                        label: over ? 'You went' : "You're going",
                        tone: StatusTone.primary,
                        icon: Icons.check_rounded,
                        dense: true,
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
