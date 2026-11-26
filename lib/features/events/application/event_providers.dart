import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../../../core/pagination/paged_notifier.dart';
import '../../../mock/mock_providers.dart';
import '../../../shared/models/paginated.dart';
import '../../../shared/services/live_refresh.dart';
import '../../auth/application/auth_providers.dart';
import '../data/event_repository_impl.dart';
import '../data/mock_event_repository.dart';
import '../domain/society_event.dart';

final eventRepositoryProvider = Provider<EventRepository>((ref) {
  return selectRepository<EventRepository>(
    ref,
    mock: MockEventRepository.new,
    real: () => EventRepositoryImpl(ref.watch(apiClientProvider)),
  );
});

class EventListNotifier extends PagedNotifier<SocietyEvent> {
  EventListNotifier(this.scope);

  final EventScope scope;

  @override
  Future<PagedState<SocietyEvent>> build() {
    ref.watch(liveRefreshProvider);
    ref.watch(sessionKeyProvider);
    return super.build();
  }

  @override
  Future<Paginated<SocietyEvent>> fetchPage(int page, int pageSize) =>
      ref.read(eventRepositoryProvider).getEvents(scope: scope, page: page, size: pageSize);
}

final eventListProvider =
    AsyncNotifierProvider.autoDispose.family<EventListNotifier, PagedState<SocietyEvent>, EventScope>(
  EventListNotifier.new,
);

final eventDetailProvider = FutureProvider.autoDispose.family<SocietyEvent, String>((ref, id) {
  ref.watch(liveRefreshProvider);
  ref.watch(sessionKeyProvider);
  return ref.watch(eventRepositoryProvider).getEvent(id);
});

class EventActions {
  EventActions(this._ref);

  final Ref _ref;

  EventRepository get _repository => _ref.read(eventRepositoryProvider);

  Future<SocietyEvent> create(NewSocietyEvent event) => _run(() => _repository.create(event));

  Future<SocietyEvent> rsvp(String eventId, {required int people}) => _run(() => _repository.rsvp(eventId, people: people));

  Future<SocietyEvent> cancel(String eventId) => _run(() => _repository.cancel(eventId));

  Future<SocietyEvent> _run(Future<SocietyEvent> Function() action) async {
    final result = await action();
    _ref.read(liveRefreshProvider.notifier).bump();
    return result;
  }
}

final eventActionsProvider = Provider<EventActions>(EventActions.new);
