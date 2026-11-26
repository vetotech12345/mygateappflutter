import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../../../core/pagination/paged_notifier.dart';
import '../../../mock/mock_providers.dart';
import '../../../shared/models/paginated.dart';
import '../../../shared/services/live_refresh.dart';
import '../../auth/application/auth_providers.dart';
import '../data/mock_poll_repository.dart';
import '../data/poll_repository_impl.dart';
import '../domain/poll.dart';

final pollRepositoryProvider = Provider<PollRepository>((ref) {
  return selectRepository<PollRepository>(
    ref,
    mock: MockPollRepository.new,
    real: () => PollRepositoryImpl(ref.watch(apiClientProvider)),
  );
});

class PollListNotifier extends PagedNotifier<Poll> {
  PollListNotifier(this.scope);

  final PollScope scope;

  @override
  Future<PagedState<Poll>> build() {
    ref.watch(liveRefreshProvider);
    ref.watch(sessionKeyProvider);
    return super.build();
  }

  @override
  Future<Paginated<Poll>> fetchPage(int page, int pageSize) =>
      ref.read(pollRepositoryProvider).getPolls(scope: scope, page: page, size: pageSize);
}

final pollListProvider = AsyncNotifierProvider.autoDispose.family<PollListNotifier, PagedState<Poll>, PollScope>(
  PollListNotifier.new,
);

final pollDetailProvider = FutureProvider.autoDispose.family<Poll, String>((ref, id) {
  ref.watch(liveRefreshProvider);
  ref.watch(sessionKeyProvider);
  return ref.watch(pollRepositoryProvider).getPoll(id);
});

class PollActions {
  PollActions(this._ref);

  final Ref _ref;

  PollRepository get _repository => _ref.read(pollRepositoryProvider);

  Future<Poll> create(NewPoll poll) => _run(() => _repository.create(poll));

  Future<Poll> vote(String pollId, String optionId) => _run(() => _repository.vote(pollId, optionId));

  Future<Poll> close(String pollId) => _run(() => _repository.close(pollId));

  Future<Poll> _run(Future<Poll> Function() action) async {
    final result = await action();
    _ref.read(liveRefreshProvider.notifier).bump();
    return result;
  }
}

final pollActionsProvider = Provider<PollActions>(PollActions.new);
