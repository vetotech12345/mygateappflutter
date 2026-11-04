import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/network/api_client.dart';
import '../../../core/pagination/paged_notifier.dart';
import '../../../mock/mock_providers.dart';
import '../../../shared/models/paginated.dart';
import '../../../shared/services/busy_ids.dart';
import '../../../shared/services/live_refresh.dart';
import '../../auth/application/auth_providers.dart';
import '../data/delivery_remote_data_source.dart';
import '../data/delivery_repository_impl.dart';
import '../data/mock_delivery_repository.dart';
import '../domain/delivery.dart';

final deliveryRepositoryProvider = Provider<DeliveryRepository>((ref) {
  return selectRepository<DeliveryRepository>(
    ref,
    mock: MockDeliveryRepository.new,
    real: () => DeliveryRepositoryImpl(DeliveryRemoteDataSource(ref.watch(apiClientProvider))),
  );
});

typedef DeliveryListArgs = ({DeliveryScope scope, String search, DateTime? from});

class DeliveryListNotifier extends PagedNotifier<Delivery> {
  DeliveryListNotifier(this.args);

  final DeliveryListArgs args;

  @override
  Future<PagedState<Delivery>> build() {
    ref.watch(liveRefreshProvider);
    ref.watch(sessionKeyProvider);
    return super.build();
  }

  @override
  Future<Paginated<Delivery>> fetchPage(int page, int pageSize) {
    return ref.read(deliveryRepositoryProvider).getDeliveries(DeliveryQuery(
          scope: args.scope,
          search: args.search.isEmpty ? null : args.search,
          from: args.from,
          page: page,
          size: pageSize,
        ));
  }
}

final deliveryListProvider =
    AsyncNotifierProvider.autoDispose.family<DeliveryListNotifier, PagedState<Delivery>, DeliveryListArgs>(
  DeliveryListNotifier.new,
);

final deliveryDetailProvider = FutureProvider.autoDispose.family<Delivery, String>((ref, id) {
  ref.watch(liveRefreshProvider);
  ref.watch(sessionKeyProvider);
  return ref.watch(deliveryRepositoryProvider).getDelivery(id);
});

final deliveryBusyProvider = NotifierProvider<BusyIds, Set<String>>(BusyIds.new);

class DeliveryActions {
  DeliveryActions(this._ref);

  final Ref _ref;

  DeliveryRepository get _repository => _ref.read(deliveryRepositoryProvider);

  Future<Delivery> approve(String id) => _run(id, () => _repository.approve(id));
  Future<Delivery> reject(String id) => _run(id, () => _repository.reject(id));
  Future<Delivery> leaveAtGate(String id) => _run(id, () => _repository.leaveAtGate(id));
  Future<Delivery> markEntry(String id) => _run(id, () => _repository.markEntry(id));
  Future<Delivery> markExit(String id) => _run(id, () => _repository.markExit(id));
  Future<Delivery> create(NewDeliveryRequest request) => _run('new-delivery', () => _repository.create(request));

  Future<Delivery> _run(String id, Future<Delivery> Function() action) async {
    final busy = _ref.read(deliveryBusyProvider.notifier);
    if (!busy.tryStart(id)) throw const ConflictException('This delivery is already being processed.');
    try {
      return await action();
    } finally {
      busy.finish(id);
      _ref.read(liveRefreshProvider.notifier).bump();
    }
  }
}

final deliveryActionsProvider = Provider<DeliveryActions>(DeliveryActions.new);
