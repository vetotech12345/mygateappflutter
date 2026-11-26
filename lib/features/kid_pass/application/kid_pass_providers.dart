import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../../../core/pagination/paged_notifier.dart';
import '../../../mock/mock_providers.dart';
import '../../../shared/models/paginated.dart';
import '../../../shared/services/live_refresh.dart';
import '../../auth/application/auth_providers.dart';
import '../data/kid_pass_repository_impl.dart';
import '../data/mock_kid_pass_repository.dart';
import '../domain/kid_exit_pass.dart';

final kidPassRepositoryProvider = Provider<KidPassRepository>((ref) {
  return selectRepository<KidPassRepository>(
    ref,
    mock: MockKidPassRepository.new,
    real: () => KidPassRepositoryImpl(ref.watch(apiClientProvider)),
  );
});

/// Passes that are valid or in use right now (gate list, dashboards). Screens
/// that must stay fresh poll by invalidating this.
final currentKidPassesProvider = FutureProvider.autoDispose<List<KidExitPass>>((ref) async {
  ref.watch(liveRefreshProvider);
  ref.watch(sessionKeyProvider);
  final page = await ref.watch(kidPassRepositoryProvider).getPasses(scope: KidPassScope.current, size: 100);
  return page.items;
});

class KidPassListNotifier extends PagedNotifier<KidExitPass> {
  KidPassListNotifier(this.scope);

  final KidPassScope scope;

  @override
  Future<PagedState<KidExitPass>> build() {
    ref.watch(liveRefreshProvider);
    ref.watch(sessionKeyProvider);
    return super.build();
  }

  @override
  Future<Paginated<KidExitPass>> fetchPage(int page, int pageSize) =>
      ref.read(kidPassRepositoryProvider).getPasses(scope: scope, page: page, size: pageSize);
}

final kidPassListProvider =
    AsyncNotifierProvider.autoDispose.family<KidPassListNotifier, PagedState<KidExitPass>, KidPassScope>(
  KidPassListNotifier.new,
);

final kidPassDetailProvider = FutureProvider.autoDispose.family<KidExitPass, String>((ref, id) {
  ref.watch(liveRefreshProvider);
  ref.watch(sessionKeyProvider);
  return ref.watch(kidPassRepositoryProvider).getPass(id);
});

class KidPassActions {
  KidPassActions(this._ref);

  final Ref _ref;

  KidPassRepository get _repository => _ref.read(kidPassRepositoryProvider);

  Future<KidExitPass> create(NewKidExitPass pass) => _run(() => _repository.create(pass));

  Future<KidExitPass> cancel(String id) => _run(() => _repository.cancel(id));

  Future<KidExitPass> markExit(String id) => _run(() => _repository.markExit(id));

  Future<KidExitPass> markReturn(String id) => _run(() => _repository.markReturn(id));

  Future<KidExitPass> _run(Future<KidExitPass> Function() action) async {
    final result = await action();
    _ref.read(liveRefreshProvider.notifier).bump();
    return result;
  }
}

final kidPassActionsProvider = Provider<KidPassActions>(KidPassActions.new);
