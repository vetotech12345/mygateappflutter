import 'package:flutter/material.dart';

import '../../../app/theme/app_spacing.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/layout.dart';
import '../../../core/widgets/status_chip.dart';
import '../../../core/widgets/status_tone.dart';
import '../domain/poll.dart';

extension PollUi on Poll {
  /// "Closes Tomorrow, 6:00 PM" / "Closed 3 Nov, 9:00 AM"
  String statusLabelAt(DateTime now) =>
      isOpenAt(now) ? 'Closes ${Formatters.smartDateTime(closesAt)}' : 'Closed ${Formatters.smartDateTime(closedAt)}';
}

class PollCard extends StatelessWidget {
  const PollCard({super.key, required this.poll, required this.now, this.onTap});

  final Poll poll;
  final DateTime now;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final open = poll.isOpenAt(now);
    return AppCard(
      key: ValueKey('poll-${poll.id}'),
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(poll.question, style: theme.textTheme.titleSmall),
          const SizedBox(height: AppSpacing.xxs),
          Text('By ${poll.createdByName} · ${Formatters.plural(poll.totalVotes, 'vote')}', style: theme.textTheme.bodySmall),
          Gaps.md,
          Row(
            children: [
              StatusChip(
                label: open ? 'Open' : 'Closed',
                tone: open ? StatusTone.success : StatusTone.neutral,
                icon: open ? Icons.how_to_vote_outlined : Icons.lock_outline_rounded,
                dense: true,
              ),
              if (poll.hasVoted) ...[
                Gaps.hSm,
                const StatusChip(label: 'You voted', tone: StatusTone.primary, icon: Icons.check_rounded, dense: true),
              ],
              Gaps.hSm,
              Expanded(
                child: Text(
                  poll.statusLabelAt(now),
                  style: theme.textTheme.bodySmall,
                  textAlign: TextAlign.end,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// One option's share of the votes, with the caller's choice marked.
class PollResultBar extends StatelessWidget {
  const PollResultBar({super.key, required this.option, required this.total, required this.isMine});

  final PollOption option;
  final int total;
  final bool isMine;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final share = total == 0 ? 0.0 : option.votes / total;
    final colors = (isMine ? StatusTone.primary : StatusTone.neutral).resolve(context);
    return Semantics(
      label: '${option.text}: ${(share * 100).round()} percent, ${Formatters.plural(option.votes, 'vote')}${isMine ? ', your vote' : ''}',
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsets.only(bottom: AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                if (isMine) ...[Icon(Icons.check_circle_rounded, size: AppSizes.iconSm, color: colors.solid), Gaps.hSm],
                Expanded(child: Text(option.text, style: theme.textTheme.bodyMedium)),
                Text('${(share * 100).round()}%', style: theme.textTheme.labelLarge),
              ],
            ),
            const SizedBox(height: AppSpacing.xs),
            ClipRRect(
              borderRadius: AppRadius.pillAll,
              child: LinearProgressIndicator(
                value: share,
                minHeight: AppSpacing.sm,
                color: colors.solid,
                backgroundColor: theme.colorScheme.surfaceContainerHighest,
              ),
            ),
            const SizedBox(height: AppSpacing.xxs),
            Text(Formatters.plural(option.votes, 'vote'), style: theme.textTheme.bodySmall),
          ],
        ),
      ),
    );
  }
}
