import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/network/api_client.dart';
import '../../../core/pagination/paged_notifier.dart';
import '../../../mock/mock_providers.dart';
import '../../../shared/models/paginated.dart';
import '../../../shared/services/busy_ids.dart';
import '../../../shared/services/live_refresh.dart';
import '../../auth/application/auth_providers.dart';
import '../data/mock_visitor_repository.dart';
import '../data/visitor_remote_data_source.dart';
import '../data/visitor_repository_impl.dart';
import '../domain/visitor.dart';
import '../domain/visitor_repository.dart';

final visitorRepositoryProvider = Provider<VisitorRepository>((ref) {
  return selectRepository<VisitorRepository>(
    ref,
    mock: MockVisitorRepository.new,
    real: () => VisitorRepositoryImpl(VisitorRemoteDataSource(ref.watch(apiClientProvider))),
  );
});

typedef VisitorListArgs = ({VisitorScope scope, String search, VisitorStatus? status, DateTime? from});

class VisitorListNotifier extends PagedNotifier<Visitor> {
  VisitorListNotifier(this.args);

  final VisitorListArgs args;

  @override
  Future<PagedState<Visitor>> build() {
    ref.watch(liveRefreshProvider);
    ref.watch(sessionKeyProvider);
    return super.build();
  }

  @override
  Future<Paginated<Visitor>> fetchPage(int page, int pageSize) {
    return ref.read(visitorRepositoryProvider).getVisitors(VisitorQuery(
          scope: args.scope,
          search: args.search.isEmpty ? null : args.search,
          status: args.status,
          from: args.from,
          page: page,
          size: pageSize,
        ));
  }
}

final visitorListProvider =
    AsyncNotifierProvider.autoDispose.family<VisitorListNotifier, PagedState<Visitor>, VisitorListArgs>(
  VisitorListNotifier.new,
);

final visitorDetailProvider = FutureProvider.autoDispose.family<Visitor, String>((ref, id) {
  ref.watch(liveRefreshProvider);
  ref.watch(sessionKeyProvider);
  return ref.watch(visitorRepositoryProvider).getVisitor(id);
});

final visitorBusyProvider = NotifierProvider<BusyIds, Set<String>>(BusyIds.new);

/// Visitor mutations. Every action refreshes server-backed data afterwards so
/// lists, dashboards and detail screens show the backend's latest state.
class VisitorActions {
  VisitorActions(this._ref);

  final Ref _ref;

  VisitorRepository get _repository => _ref.read(visitorRepositoryProvider);

  Future<Visitor> approve(String id) => _run(id, () => _repository.approve(id));

  Future<Visitor> reject(String id, {String? reason}) => _run(id, () => _repository.reject(id, reason: reason));

  Future<Visitor> cancel(String id) => _run(id, () => _repository.cancel(id));

  Future<Visitor> markEntry(String id) => _run(id, () => _repository.markEntry(id));

  Future<Visitor> markExit(String id) => _run(id, () => _repository.markExit(id));

  Future<Visitor> createRequest(NewVisitorRequest request) => _run('new-request', () => _repository.createRequest(request));

  Future<Visitor> invite(VisitorInvite invite) => _run('new-invite', () => _repository.invite(invite));

  Future<Visitor> verifyPassCode(String code) => _repository.verifyPassCode(code);

  Future<Visitor> _run(String id, Future<Visitor> Function() action) async {
    final busy = _ref.read(visitorBusyProvider.notifier);
    if (!busy.tryStart(id)) throw const ConflictException('This request is already being processed.');
    try {
      return await action();
    } finally {
      busy.finish(id);
      _ref.read(liveRefreshProvider.notifier).bump();
    }
  }
}

final visitorActionsProvider = Provider<VisitorActions>(VisitorActions.new);
