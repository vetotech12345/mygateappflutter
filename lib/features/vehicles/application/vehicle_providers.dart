import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/errors/app_exception.dart';
import '../../../core/network/api_client.dart';
import '../../../core/pagination/paged_notifier.dart';
import '../../../shared/models/paginated.dart';
import '../../../shared/services/busy_ids.dart';
import '../../../shared/services/live_refresh.dart';
import '../../auth/application/auth_providers.dart';
import '../../parking/application/parking_providers.dart';
import '../../parking/data/unavailable_repositories.dart';
import '../data/mock_vehicle_repository.dart';
import '../data/vehicle_remote_data_source.dart';
import '../data/vehicle_repository_impl.dart';
import '../domain/vehicle.dart';


final vehicleRepositoryProvider = Provider<VehicleRepository>((ref) {
  return selectParkingImplementation<VehicleRepository>(
    ref,
    mock: MockVehicleRepository.new,
    live: () => VehicleRepositoryImpl(VehicleRemoteDataSource(ref.watch(apiClientProvider))),
    unavailable: const UnavailableVehicleRepository(),
  );
  
});

class VehicleListNotifier extends PagedNotifier<Vehicle> {
  VehicleListNotifier(this.search);

  final String search;

  @override
  Future<PagedState<Vehicle>> build() {
    ref.watch(liveRefreshProvider);
    ref.watch(sessionKeyProvider);
    return super.build();
  }

  @override
  Future<Paginated<Vehicle>> fetchPage(int page, int pageSize) => ref
      .read(vehicleRepositoryProvider)
      .getVehicles(search: search.isEmpty ? null : search, page: page, size: pageSize);
}

final vehicleListProvider =
    AsyncNotifierProvider.autoDispose.family<VehicleListNotifier, PagedState<Vehicle>, String>(VehicleListNotifier.new);

/// Every vehicle of the resident's flats, for pickers and filters.
final myVehiclesProvider = FutureProvider.autoDispose<List<Vehicle>>((ref) async {
  ref.watch(liveRefreshProvider);
  ref.watch(sessionKeyProvider);
  final page = await ref.watch(vehicleRepositoryProvider).getVehicles(size: 100);
  return page.items;
});

final vehicleDetailProvider = FutureProvider.autoDispose.family<Vehicle, String>((ref, id) {
  ref.watch(liveRefreshProvider);
  ref.watch(sessionKeyProvider);
  return ref.watch(vehicleRepositoryProvider).getVehicle(id);
});

final vehicleBusyProvider = NotifierProvider<BusyIds, Set<String>>(BusyIds.new);

class VehicleActions {
  VehicleActions(this._ref);

  final Ref _ref;

  VehicleRepository get _repository => _ref.read(vehicleRepositoryProvider);

  Future<Vehicle> create(VehicleDraft draft) => _run('vehicle-new', () => _repository.create(draft));

  Future<Vehicle> update(String id, VehicleUpdate update) => _run('vehicle-$id', () => _repository.update(id, update));

  Future<Vehicle> submitForApproval(String id) => _run('vehicle-$id', () => _repository.submitForApproval(id));

  Future<Vehicle> _run(String id, Future<Vehicle> Function() action) async {
    final busy = _ref.read(vehicleBusyProvider.notifier);
    if (!busy.tryStart(id)) throw const ConflictException('This is already being saved.');
    try {
      return await action();
    } finally {
      busy.finish(id);
      _ref.read(liveRefreshProvider.notifier).bump();
    }
  }
}

final vehicleActionsProvider = Provider<VehicleActions>(VehicleActions.new);
