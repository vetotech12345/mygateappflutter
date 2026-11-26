// DEVELOPMENT ONLY. Society polls of the mock backend. Seeded vote counts
// stand for residents without demo accounts; demo accounts' votes are kept
// per user so each viewer sees their own choice.

import '../core/errors/app_exception.dart';
import '../core/utils/formatters.dart';
import '../features/auth/domain/app_user.dart';
import '../features/notifications/domain/app_notification.dart';
import '../features/polls/domain/poll.dart';
import 'mock_backend.dart';

void seedPolls(MockBackend b) {
  final now = b.now;
  b.polls.addAll([
    Poll(
      id: 'poll_1',
      question: 'Should we install EV charging points in the basement parking?',
      options: const [
        PollOption(id: 'poll_1_a', text: 'Yes, in all towers', votes: 18),
        PollOption(id: 'poll_1_b', text: 'Yes, in Tower A first as a trial', votes: 6),
        PollOption(id: 'poll_1_c', text: 'Not needed right now', votes: 5),
        PollOption(id: 'poll_1_d', text: 'I need more information', votes: 4),
      ],
      createdByName: 'Meera Joshi (Secretary)',
      createdAt: now.subtract(const Duration(days: 1)),
      closesAt: now.add(const Duration(days: 5)),
    ),
    Poll(
      id: 'poll_2',
      question: 'Which day suits you for the monthly clean-up drive?',
      options: const [
        PollOption(id: 'poll_2_a', text: 'Saturday morning', votes: 9),
        PollOption(id: 'poll_2_b', text: 'Sunday morning', votes: 14),
        PollOption(id: 'poll_2_c', text: 'Sunday evening', votes: 3),
      ],
      createdByName: 'Sunil Deshpande',
      createdAt: now.subtract(const Duration(hours: 3)),
      closesAt: now.add(const Duration(days: 2)),
    ),
    Poll(
      id: 'poll_3',
      question: 'Preferred time for the Sunday yoga sessions?',
      options: const [
        PollOption(id: 'poll_3_a', text: '6:30 AM', votes: 12),
        PollOption(id: 'poll_3_b', text: '7:30 AM', votes: 20),
        PollOption(id: 'poll_3_c', text: '8:30 AM', votes: 7),
      ],
      createdByName: 'Lakshmi Iyer',
      createdAt: now.subtract(const Duration(days: 10)),
      closesAt: now.subtract(const Duration(days: 3)),
    ),
  ]);
  b.pollVotes['poll_3'] = {'usr_res_aarav': 'poll_3_b'};
}

extension MockPolls on MockBackend {
  /// [poll] as [user] sees it: account votes added, their own choice marked.
  Poll pollFor(AppUser user, Poll poll) {
    final votes = pollVotes[poll.id] ?? const <String, String>{};
    return Poll(
      id: poll.id,
      question: poll.question,
      options: [
        for (final option in poll.options)
          PollOption(id: option.id, text: option.text, votes: option.votes + votes.values.where((v) => v == option.id).length),
      ],
      createdByName: poll.createdByName,
      createdById: poll.createdById,
      createdAt: poll.createdAt,
      closesAt: poll.closesAt,
      closedEarlyAt: poll.closedEarlyAt,
      myOptionId: votes[user.id],
    );
  }

  Poll _stored(String id) {
    for (final poll in polls) {
      if (poll.id == id) return poll;
    }
    throw const NotFoundException('This poll no longer exists.');
  }

  /// Open polls closing soonest first; closed polls most recent first.
  List<Poll> pollsFor(AppUser user, PollScope scope) {
    final now = this.now;
    final list = polls.where((p) => p.isOpenAt(now) == (scope == PollScope.open)).map((p) => pollFor(user, p)).toList();
    return scope == PollScope.open
        ? (list..sort((a, b) => a.closesAt.compareTo(b.closesAt)))
        : (list..sort((a, b) => b.closedAt.compareTo(a.closedAt)));
  }

  Poll pollById(AppUser user, String id) => pollFor(user, _stored(id));

  Poll createPoll(AppUser creator, NewPoll draft) {
    final question = draft.question.trim();
    final options = [for (final o in draft.options) o.trim()].where((o) => o.isNotEmpty).toList();
    final unique = options.map((o) => o.toLowerCase()).toSet();
    final now = this.now;
    final errors = <String, String>{
      if (question.length < pollQuestionMinLength || question.length > pollQuestionMaxLength)
        'question': 'Write a question of $pollQuestionMinLength to $pollQuestionMaxLength characters',
      if (options.length < pollMinOptions || options.length > pollMaxOptions)
        'options': 'Give $pollMinOptions to $pollMaxOptions options'
      else if (unique.length != options.length)
        'options': 'Each option must be different'
      else if (options.any((o) => o.length > pollOptionMaxLength))
        'options': 'Keep each option under $pollOptionMaxLength characters',
      if (draft.closesAt.isBefore(now.add(pollMinDuration)) || draft.closesAt.isAfter(now.add(pollMaxDuration)))
        'closesAt': 'A poll can run from 1 hour to 30 days',
    };
    if (errors.isNotEmpty) throw ValidationException('Please check the highlighted fields.', errors);

    final id = nextId('poll');
    final poll = Poll(
      id: id,
      question: question,
      options: [for (final (i, text) in options.indexed) PollOption(id: '${id}_$i', text: text)],
      createdByName: creator.displayName,
      createdById: creator.id,
      createdAt: now,
      closesAt: draft.closesAt,
    );
    polls.insert(0, poll);
    for (final account in accounts.where((a) => a.user.role == UserRole.resident && a.user.id != creator.id)) {
      notify(
        account.user.id,
        type: NotificationType.poll,
        title: 'New poll: $question',
        body: 'Asked by ${creator.displayName}. Closes ${Formatters.smartDateTime(draft.closesAt)}.',
        referenceId: id,
      );
    }
    return pollFor(creator, poll);
  }

  Poll votePoll(AppUser voter, String pollId, String optionId) {
    final poll = _stored(pollId);
    if (!poll.isOpenAt(now)) throw const ConflictException('This poll is closed.');
    if (!poll.options.any((o) => o.id == optionId)) throw const ValidationException('Choose one of the options.');
    pollVotes.putIfAbsent(pollId, () => {})[voter.id] = optionId;
    return pollFor(voter, poll);
  }

  Poll closePoll(AppUser user, String pollId) {
    final poll = _stored(pollId);
    if (poll.createdById != user.id) throw const ForbiddenException('Only the person who created the poll can close it.');
    if (!poll.isOpenAt(now)) throw const ConflictException('This poll is already closed.');
    final closed = Poll(
      id: poll.id,
      question: poll.question,
      options: poll.options,
      createdByName: poll.createdByName,
      createdById: poll.createdById,
      createdAt: poll.createdAt,
      closesAt: poll.closesAt,
      closedEarlyAt: now,
    );
    polls[polls.indexOf(poll)] = closed;
    return pollFor(user, closed);
  }
}
