import 'package:flutter/foundation.dart';

import '../../../shared/models/paginated.dart';

const pollMinOptions = 2;
const pollMaxOptions = 5;
const pollQuestionMinLength = 10;
const pollQuestionMaxLength = 200;
const pollOptionMaxLength = 80;
const pollMinDuration = Duration(hours: 1);
const pollMaxDuration = Duration(days: 30);

@immutable
class PollOption {
  const PollOption({required this.id, required this.text, this.votes = 0});

  final String id;
  final String text;
  final int votes;
}

/// A society poll. Each resident has one vote, which they can change until
/// the poll closes. The creator can close it early.
@immutable
class Poll {
  const Poll({
    required this.id,
    required this.question,
    required this.options,
    required this.createdByName,
    required this.createdAt,
    required this.closesAt,
    this.createdById,
    this.closedEarlyAt,
    this.myOptionId,
  });

  final String id;
  final String question;
  final List<PollOption> options;
  final String createdByName;

  /// Account id of the creator; only they can close the poll early.
  final String? createdById;
  final DateTime createdAt;
  final DateTime closesAt;
  final DateTime? closedEarlyAt;

  /// The caller's vote, if any.
  final String? myOptionId;

  bool isOpenAt(DateTime now) => closedEarlyAt == null && now.isBefore(closesAt);

  DateTime get closedAt => closedEarlyAt ?? closesAt;

  int get totalVotes => options.fold(0, (sum, option) => sum + option.votes);

  bool get hasVoted => myOptionId != null;
}

@immutable
class NewPoll {
  const NewPoll({required this.question, required this.options, required this.closesAt});

  final String question;
  final List<String> options;
  final DateTime closesAt;
}

enum PollScope { open, closed }

abstract interface class PollRepository {
  Future<Paginated<Poll>> getPolls({required PollScope scope, int page = 0, int size = 20});
  Future<Poll> getPoll(String id);
  Future<Poll> create(NewPoll poll);

  /// Casts or changes the caller's vote.
  Future<Poll> vote(String pollId, String optionId);

  /// Creator only.
  Future<Poll> close(String pollId);
}
