import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/app_spacing.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../core/widgets/async_value_view.dart';
import '../../../../core/widgets/dialogs.dart';
import '../../../../core/widgets/inline_banner.dart';
import '../../../../core/widgets/layout.dart';
import '../../../../core/widgets/status_tone.dart';
import '../../../auth/application/auth_providers.dart';
import '../../application/poll_providers.dart';
import '../../domain/poll.dart';
import '../poll_ui.dart';

/// Vote on a poll. Results show after voting (so early numbers do not sway
/// anyone) and once the poll closes. The vote can be changed while open.
class PollDetailScreen extends ConsumerStatefulWidget {
  const PollDetailScreen({super.key, required this.pollId});

  final String pollId;

  @override
  ConsumerState<PollDetailScreen> createState() => _PollDetailScreenState();
}

class _PollDetailScreenState extends ConsumerState<PollDetailScreen> {
  String? _choice;
  bool _changing = false;
  bool _busy = false;

  Future<void> _vote(Poll poll) async {
    final choice = _choice;
    if (choice == null) return;
    setState(() => _busy = true);
    try {
      await ref.read(pollActionsProvider).vote(poll.id, choice);
      if (!mounted) return;
      setState(() => _changing = false);
      context.showMessage(poll.hasVoted ? 'Vote changed.' : 'Thanks for voting.');
    } catch (error) {
      if (mounted) context.showError(error);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _close(Poll poll) async {
    final confirmed = await showConfirmDialog(
      context,
      title: 'Close this poll?',
      message: 'Nobody will be able to vote or change their vote after this.',
      confirmLabel: 'Close poll',
      destructive: true,
    );
    if (!confirmed || !mounted) return;
    try {
      await ref.read(pollActionsProvider).close(poll.id);
      if (mounted) context.showMessage('Poll closed.');
    } catch (error) {
      if (mounted) context.showError(error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final value = ref.watch(pollDetailProvider(widget.pollId));
    final me = ref.watch(currentUserProvider)?.id;
    final poll = value.value;
    final now = DateTime.now();
    final open = poll?.isOpenAt(now) ?? false;
    final canClose = poll != null && open && poll.createdById != null && poll.createdById == me;
    final voting = poll != null && open && (!poll.hasVoted || _changing);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Poll'),
        actions: [
          if (canClose)
            TextButton(key: const ValueKey('close-poll'), onPressed: () => _close(poll), child: const Text('Close poll')),
        ],
      ),
      body: AsyncValueView<Poll>(
        value: value,
        onRetry: () => ref.invalidate(pollDetailProvider(widget.pollId)),
        data: (poll) => RefreshIndicator(
          onRefresh: () => ref.refresh(pollDetailProvider(widget.pollId).future),
          child: ContentContainer(child: _body(context, poll, now: now, voting: voting)),
        ),
      ),
      bottomNavigationBar: poll == null || !open
          ? null
          : SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.sm, AppSpacing.lg, AppSpacing.md),
                child: voting
                    ? AppButton(
                        key: const ValueKey('submit-vote'),
                        label: poll.hasVoted ? 'Save my new vote' : 'Vote',
                        icon: Icons.how_to_vote_outlined,
                        isLoading: _busy,
                        onPressed: _choice == null ? null : () => _vote(poll),
                      )
                    : AppButton.outlined(
                        key: const ValueKey('change-vote'),
                        label: 'Change my vote',
                        onPressed: () => setState(() {
                          _changing = true;
                          _choice = poll.myOptionId;
                        }),
                      ),
              ),
            ),
    );
  }

  Widget _body(BuildContext context, Poll poll, {required DateTime now, required bool voting}) {
    final theme = Theme.of(context);
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: AppSpacing.screenPadding,
      children: [
        Text(poll.question, style: theme.textTheme.titleLarge),
        Gaps.sm,
        Text(
          'Asked by ${poll.createdByName} · ${Formatters.smartDateTime(poll.createdAt)}',
          style: theme.textTheme.bodySmall,
        ),
        Text(poll.statusLabelAt(now), style: theme.textTheme.bodySmall),
        Gaps.xl,
        if (voting) ...[
          Card(
            child: RadioGroup<String>(
              groupValue: _choice,
              onChanged: (value) => setState(() => _choice = value),
              child: Column(
                children: [
                  for (final option in poll.options)
                    RadioListTile<String>(
                      key: ValueKey('option-${option.id}'),
                      value: option.id,
                      title: Text(option.text),
                    ),
                ],
              ),
            ),
          ),
          Gaps.md,
          Text(
            poll.hasVoted ? 'Pick your new answer.' : 'Results appear after you vote.',
            style: theme.textTheme.bodySmall,
          ),
        ] else ...[
          if (!poll.isOpenAt(now))
            const InlineBanner(
              tone: StatusTone.neutral,
              icon: Icons.lock_outline_rounded,
              message: 'This poll is closed. These are the final results.',
            ),
          if (!poll.isOpenAt(now)) Gaps.lg,
          Card(
            child: Padding(
              padding: AppSpacing.cardPadding,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(Formatters.plural(poll.totalVotes, 'vote'), style: theme.textTheme.titleSmall),
                  Gaps.md,
                  for (final option in poll.options)
                    PollResultBar(option: option, total: poll.totalVotes, isMine: option.id == poll.myOptionId),
                ],
              ),
            ),
          ),
        ],
        Gaps.xl,
      ],
    );
  }
}
