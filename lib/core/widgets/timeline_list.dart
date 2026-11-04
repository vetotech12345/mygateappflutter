import 'package:flutter/material.dart';

import '../../app/theme/app_spacing.dart';
import '../../shared/models/timeline_event.dart';
import '../utils/formatters.dart';
import 'status_tone.dart';

/// Vertical activity timeline. The newest event is highlighted.
class TimelineList extends StatelessWidget {
  const TimelineList({super.key, required this.events, this.toneFor, this.newestFirst = true});

  final List<TimelineEvent> events;
  final StatusTone Function(TimelineEvent event)? toneFor;
  final bool newestFirst;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ordered = [...events]..sort((a, b) => newestFirst ? b.at.compareTo(a.at) : a.at.compareTo(b.at));
    return Column(
      children: [
        for (var i = 0; i < ordered.length; i++)
          _TimelineTile(
            event: ordered[i],
            tone: toneFor?.call(ordered[i]) ?? (i == 0 ? StatusTone.primary : StatusTone.neutral),
            isFirst: i == 0,
            isLast: i == ordered.length - 1,
            lineColor: theme.colorScheme.outlineVariant,
          ),
      ],
    );
  }
}

class _TimelineTile extends StatelessWidget {
  const _TimelineTile({
    required this.event,
    required this.tone,
    required this.isFirst,
    required this.isLast,
    required this.lineColor,
  });

  final TimelineEvent event;
  final StatusTone tone;
  final bool isFirst;
  final bool isLast;
  final Color lineColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = tone.resolve(context);
    final subtitle = [
      Formatters.smartDateTime(event.at),
      if (event.actor != null) event.actor!,
    ].join(' · ');

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: AppSpacing.xl,
            child: Column(
              children: [
                Container(
                  width: AppSizes.timelineDot,
                  height: AppSizes.timelineDot,
                  margin: const EdgeInsets.only(top: AppSpacing.xs),
                  decoration: BoxDecoration(
                    color: isFirst ? colors.solid : theme.colorScheme.surfaceContainerLowest,
                    shape: BoxShape.circle,
                    border: Border.all(color: colors.solid, width: AppSizes.borderEmphasis + 0.5),
                  ),
                ),
                if (!isLast)
                  Expanded(
                    child: Container(width: AppSizes.borderEmphasis, color: lineColor),
                  ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: isLast ? 0 : AppSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(event.title, style: theme.textTheme.titleSmall),
                  const SizedBox(height: AppSpacing.xxs),
                  Text(subtitle, style: theme.textTheme.bodySmall),
                  if (event.description != null) ...[
                    const SizedBox(height: AppSpacing.xs),
                    Text(event.description!, style: theme.textTheme.bodyMedium),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
