import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../../../core/pagination/paged_notifier.dart';
import '../../../mock/mock_providers.dart';
import '../../../shared/models/paginated.dart';
import '../../../shared/services/live_refresh.dart';
import '../../auth/application/auth_providers.dart';
import '../data/gate_pass_repository_impl.dart';
import '../data/mock_gate_pass_repository.dart';
import '../domain/gate_pass.dart';

final gatePassRepositoryProvider = Provider<GatePassRepository>((ref) {
  return selectRepository<GatePassRepository>(
    ref,
    mock: MockGatePassRepository.new,
    real: () => GatePassRepositoryImpl(ref.watch(apiClientProvider)),
  );
});

/// Unused passes (gate list, guard tile). Screens that must stay fresh poll
/// by invalidating this.
final currentGatePassesProvider = FutureProvider.autoDispose<List<GatePass>>((ref) async {
  ref.watch(liveRefreshProvider);
  ref.watch(sessionKeyProvider);
  final page = await ref.watch(gatePassRepositoryProvider).getPasses(scope: GatePassScope.current, size: 100);
  return page.items;
});

class GatePassListNotifier extends PagedNotifier<GatePass> {
  GatePassListNotifier(this.scope);

  final GatePassScope scope;

  @override
  Future<PagedState<GatePass>> build() {
    ref.watch(liveRefreshProvider);
    ref.watch(sessionKeyProvider);
    return super.build();
  }

  @override
  Future<Paginated<GatePass>> fetchPage(int page, int pageSize) =>
      ref.read(gatePassRepositoryProvider).getPasses(scope: scope, page: page, size: pageSize);
}

final gatePassListProvider =
    AsyncNotifierProvider.autoDispose.family<GatePassListNotifier, PagedState<GatePass>, GatePassScope>(
  GatePassListNotifier.new,
);

final gatePassDetailProvider = FutureProvider.autoDispose.family<GatePass, String>((ref, id) {
  ref.watch(liveRefreshProvider);
  ref.watch(sessionKeyProvider);
  return ref.watch(gatePassRepositoryProvider).getPass(id);
});

class GatePassActions {
  GatePassActions(this._ref);

  final Ref _ref;

  GatePassRepository get _repository => _ref.read(gatePassRepositoryProvider);

  /// Read-only lookup; nothing to refresh.
  Future<GatePass> findByCode(String code) => _repository.findByCode(code);

  Future<GatePass> create(NewGatePass pass) => _run(() => _repository.create(pass));

  Future<GatePass> cancel(String id) => _run(() => _repository.cancel(id));

  Future<GatePass> allowExit(String id) => _run(() => _repository.allowExit(id));

  Future<GatePass> reject(String id, {required String reason}) => _run(() => _repository.reject(id, reason: reason));

  Future<GatePass> _run(Future<GatePass> Function() action) async {
    final result = await action();
    _ref.read(liveRefreshProvider.notifier).bump();
    return result;
  }
}

final gatePassActionsProvider = Provider<GatePassActions>(GatePassActions.new);
