import '../../../mock/mock_backend.dart';
import '../../../mock/mock_polls.dart';
import '../../../shared/models/paginated.dart';
import '../domain/poll.dart';

/// DEVELOPMENT ONLY. Polls are for residents.
class MockPollRepository implements PollRepository {
  MockPollRepository(this._backend);

  final MockBackend _backend;

  @override
  Future<Paginated<Poll>> getPolls({required PollScope scope, int page = 0, int size = 20}) async {
    await _backend.simulateLatency();
    return Paginated.slice(_backend.pollsFor(_backend.requireResident(), scope), page: page, pageSize: size);
  }

  @override
  Future<Poll> getPoll(String id) async {
    await _backend.simulateLatency();
    return _backend.pollById(_backend.requireResident(), id);
  }

  @override
  Future<Poll> create(NewPoll poll) async {
    await _backend.simulateLatency();
    return _backend.createPoll(_backend.requireResident(), poll);
  }

  @override
  Future<Poll> vote(String pollId, String optionId) async {
    await _backend.simulateLatency();
    return _backend.votePoll(_backend.requireResident(), pollId, optionId);
  }

  @override
  Future<Poll> close(String pollId) async {
    await _backend.simulateLatency();
    return _backend.closePoll(_backend.requireResident(), pollId);
  }
}
