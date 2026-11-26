import '../../../core/network/api_client.dart';
import '../../../core/network/api_endpoints.dart';
import '../../../core/utils/json_reader.dart';
import '../../../shared/models/paginated.dart';
import '../domain/poll.dart';

/// ```json
/// { "id": "poll_1", "question": "...", "options": [ { "id": "o1", "text": "Yes", "votes": 18 } ],
///   "createdBy": { "id": "u_1", "name": "Meera Joshi" }, "createdAt": "...", "closesAt": "...",
///   "closedEarlyAt": null, "myOptionId": "o1" }
/// ```
abstract final class PollDto {
  static Poll fromJson(Map<String, dynamic> json) {
    final createdBy = json.optObject('createdBy') ?? const {};
    return Poll(
      id: json.reqString('id'),
      question: json.reqString('question'),
      options: json
          .objectList('options')
          .map((o) => PollOption(id: o.reqString('id'), text: o.reqString('text'), votes: o.intOr('votes', 0)))
          .toList(),
      createdByName: createdBy.optString('name') ?? 'Resident',
      createdById: createdBy.optString('id'),
      createdAt: json.reqDate('createdAt'),
      closesAt: json.reqDate('closesAt'),
      closedEarlyAt: json.optDate('closedEarlyAt'),
      myOptionId: json.optString('myOptionId'),
    );
  }

  static Map<String, dynamic> toJson(NewPoll poll) => {
        'question': poll.question.trim(),
        'options': [for (final option in poll.options) option.trim()],
        'closesAt': poll.closesAt.toUtc().toIso8601String(),
      };
}

class PollRepositoryImpl implements PollRepository {
  PollRepositoryImpl(this._api);

  final ApiClient _api;

  @override
  Future<Paginated<Poll>> getPolls({required PollScope scope, int page = 0, int size = 20}) async {
    final json = await _api.getJson(ApiEndpoints.polls, query: {'scope': enumToWire(scope), 'page': page, 'size': size});
    return Paginated.fromSpringPage(json, PollDto.fromJson);
  }

  @override
  Future<Poll> getPoll(String id) async => PollDto.fromJson(await _api.getJson(ApiEndpoints.poll(id)));

  @override
  Future<Poll> create(NewPoll poll) async => PollDto.fromJson(await _api.postJson(ApiEndpoints.polls, body: PollDto.toJson(poll)));

  @override
  Future<Poll> vote(String pollId, String optionId) async =>
      PollDto.fromJson(await _api.postJson(ApiEndpoints.pollVote(pollId), body: {'optionId': optionId}));

  @override
  Future<Poll> close(String pollId) async => PollDto.fromJson(await _api.postJson(ApiEndpoints.closePoll(pollId)));
}
