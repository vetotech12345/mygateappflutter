import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/config/app_config.dart';
import '../../../core/errors/app_exception.dart';
import '../../../core/network/api_client.dart';
import '../../../core/pagination/paged_notifier.dart';
import '../../../core/utils/idempotency.dart';
import '../../../mock/mock_backend.dart';
import '../../../mock/mock_providers.dart';
import '../../../shared/models/paginated.dart';
import '../../../shared/services/busy_ids.dart';
import '../../../shared/services/live_refresh.dart';
import '../../auth/application/auth_providers.dart';
import '../../vehicles/domain/vehicle_type.dart';
import '../data/mock_parking_repository.dart';
import '../data/parking_remote_data_source.dart';
import '../data/parking_repository_impl.dart';
import '../data/unavailable_repositories.dart';
import '../domain/guard_parking.dart';
import '../domain/parking_common.dart';
import '../domain/parking_models.dart';
import '../domain/parking_repository.dart';

/// Where society, vehicle and parking data comes from in this build.
enum ParkingBackendMode {
  /// In-memory simulation (development builds with `USE_MOCK=true`).
  mock,

  /// Real backend that implements docs/PARKING_API_REQUIREMENTS.md.
  live,

  /// Real backend without parking APIs: features are shown as unavailable.
  unavailable,
}

final parkingBackendModeProvider = Provider<ParkingBackendMode>((ref) {
  final config = ref.watch(appConfigProvider);
  if (config.useMockData) return ParkingBackendMode.mock;
  return config.parkingApiEnabled ? ParkingBackendMode.live : ParkingBackendMode.unavailable;
});

/// Whether parking entry points should be shown at all.
final parkingAvailableProvider =
    Provider<bool>((ref) => ref.watch(parkingBackendModeProvider) != ParkingBackendMode.unavailable);

/// Picks the mock, real or "unavailable" implementation for this build.
T selectParkingImplementation<T>(
  Ref ref, {
  required T Function(MockBackend backend) mock,
  required T Function() live,
  required T unavailable,
}) {
  return switch (ref.watch(parkingBackendModeProvider)) {
    ParkingBackendMode.mock => mock(ref.watch(mockBackendProvider)),
    ParkingBackendMode.live => live(),
    ParkingBackendMode.unavailable => unavailable,
  };
}

final parkingRepositoryProvider = Provider<ParkingRepository>((ref) {
  return selectParkingImplementation<ParkingRepository>(
    ref,
    mock: MockParkingRepository.new,
    live: () => ParkingRepositoryImpl(ParkingRemoteDataSource(ref.watch(apiClientProvider))),
    unavailable: const UnavailableParkingRepository(),
  );
});

/// Shared refresh triggers for every server-backed parking query.
void _watchSession(Ref ref) {
  ref.watch(liveRefreshProvider);
  ref.watch(sessionKeyProvider);
}

// ------------------------------------------------------------------ queries

final parkingConfigProvider = FutureProvider.autoDispose<ParkingConfig>((ref) {
  _watchSession(ref);
  return ref.watch(parkingRepositoryProvider).getConfig();
});

final parkingSummaryProvider = FutureProvider.autoDispose<ParkingSummary>((ref) {
  _watchSession(ref);
  return ref.watch(parkingRepositoryProvider).getSummary();
});

final myParkingAllocationsProvider = FutureProvider.autoDispose<List<ParkingAllocation>>((ref) {
  _watchSession(ref);
  return ref.watch(parkingRepositoryProvider).getMyAllocations();
});

final myParkingPermitsProvider = FutureProvider.autoDispose<List<ParkingPermit>>((ref) {
  _watchSession(ref);
  return ref.watch(parkingRepositoryProvider).getMyPermits();
});

final parkingRatesProvider = FutureProvider.autoDispose.family<List<ParkingRate>, VehicleType?>((ref, type) {
  _watchSession(ref);
  return ref.watch(parkingRepositoryProvider).getRates(vehicleType: type);
});

final parkingSessionProvider = FutureProvider.autoDispose.family<ParkingSession, String>((ref, id) {
  _watchSession(ref);
  return ref.watch(parkingRepositoryProvider).getSession(id);
});

final parkingPaymentProvider = FutureProvider.autoDispose.family<ParkingPayment, String>((ref, id) {
  _watchSession(ref);
  return ref.watch(parkingRepositoryProvider).getPayment(id);
});

final guardParkingDashboardProvider = FutureProvider.autoDispose<GuardParkingDashboard>((ref) {
  _watchSession(ref);
  return ref.watch(parkingRepositoryProvider).getGuardDashboard();
});

final parkingSlotsProvider = FutureProvider.autoDispose.family<List<ParkingSlot>, String>((ref, areaId) {
  _watchSession(ref);
  return ref.watch(parkingRepositoryProvider).getSlots(areaId: areaId);
});

typedef VehicleSearchArgs = ({String query, VehicleSearchField by, VehicleCategory? category});

final vehicleSearchProvider =
    FutureProvider.autoDispose.family<List<VehicleSearchResult>, VehicleSearchArgs>((ref, args) async {
  _watchSession(ref);
  if (args.query.trim().length < 2) return const [];
  return ref.watch(parkingRepositoryProvider).searchVehicles(query: args.query, by: args.by, category: args.category);
});

typedef ParkingRequestFilter = ({ParkingRequestStatus? status, ParkingRequestType? type});

class ParkingRequestsNotifier extends PagedNotifier<ParkingRequest> {
  ParkingRequestsNotifier(this.filter);

  final ParkingRequestFilter filter;

  @override
  Future<PagedState<ParkingRequest>> build() {
    _watchSession(ref);
    return super.build();
  }

  @override
  Future<Paginated<ParkingRequest>> fetchPage(int page, int pageSize) => ref
      .read(parkingRepositoryProvider)
      .getMyRequests(ParkingRequestQuery(status: filter.status, type: filter.type, page: page, size: pageSize));
}

final parkingRequestsProvider = AsyncNotifierProvider.autoDispose
    .family<ParkingRequestsNotifier, PagedState<ParkingRequest>, ParkingRequestFilter>(ParkingRequestsNotifier.new);

typedef ParkingSessionFilter = ({
  SessionScope scope,
  String? vehicleId,
  VehicleCategory? category,
  String search,
  bool paidOnly,
  DateTime? from,
  DateTime? to,
});

class ParkingSessionsNotifier extends PagedNotifier<ParkingSession> {
  ParkingSessionsNotifier(this.filter);

  final ParkingSessionFilter filter;

  @override
  Future<PagedState<ParkingSession>> build() {
    _watchSession(ref);
    return super.build();
  }

  @override
  Future<Paginated<ParkingSession>> fetchPage(int page, int pageSize) =>
      ref.read(parkingRepositoryProvider).getSessions(ParkingSessionQuery(
            scope: filter.scope,
            vehicleId: filter.vehicleId,
            category: filter.category,
            search: filter.search.isEmpty ? null : filter.search,
            paidOnly: filter.paidOnly,
            from: filter.from,
            to: filter.to,
            page: page,
            size: pageSize,
          ));
}

final parkingSessionsProvider = AsyncNotifierProvider.autoDispose
    .family<ParkingSessionsNotifier, PagedState<ParkingSession>, ParkingSessionFilter>(ParkingSessionsNotifier.new);

class ParkingPaymentsNotifier extends PagedNotifier<ParkingPayment> {
  @override
  Future<PagedState<ParkingPayment>> build() {
    _watchSession(ref);
    return super.build();
  }

  @override
  Future<Paginated<ParkingPayment>> fetchPage(int page, int pageSize) =>
      ref.read(parkingRepositoryProvider).getPayments(page: page, size: pageSize);
}

final parkingPaymentsProvider =
    AsyncNotifierProvider.autoDispose<ParkingPaymentsNotifier, PagedState<ParkingPayment>>(ParkingPaymentsNotifier.new);

// ------------------------------------------------------------------ actions

final parkingBusyProvider = NotifierProvider<BusyIds, Set<String>>(BusyIds.new);

/// Parking mutations. Each action can only run once at a time per item (a
/// second tap is rejected instead of sending a duplicate), and gate actions
/// reuse their idempotency key when a retry follows a network failure so the
/// backend applies them at most once.
class ParkingActions {
  ParkingActions(this._ref);

  final Ref _ref;
  final _pendingKeys = <String, String>{};

  ParkingRepository get _repository => _ref.read(parkingRepositoryProvider);

  Future<ParkingRequest> createRequest(NewParkingRequest request) =>
      _run('request-new', () => _repository.createRequest(request));

  Future<ParkingRequest> cancelRequest(String id) => _run('request-$id', () => _repository.cancelRequest(id));

  Future<ParkingRequest> createVisitorRequest(NewVisitorParkingRequest request) =>
      _run('visitor-parking-new', () => _repository.createVisitorRequest(request));

  /// Read-only server calculations: no refresh needed afterwards.
  Future<ParkingQuote> quote(QuoteRequest request) => _repository.createQuote(request);

  Future<ParkingAvailability> availability({
    required ParkingUsage usage,
    required VehicleType vehicleType,
    required DateTime from,
    required DateTime until,
  }) =>
      _repository.checkAvailability(usage: usage, vehicleType: vehicleType, from: from, until: until);

  Future<VehicleVerification> verify(String vehicleNumber) =>
      _run('verify', () => _repository.verifyVehicle(vehicleNumber), refresh: false);

  Future<ParkingSession> recordEntry(VehicleEntryRequest request) {
    final operation = 'entry-${request.verificationId}';
    return _run(operation, () => _withKey(operation, (key) => _repository.recordEntry(request, idempotencyKey: key)));
  }

  Future<ParkingPayment> recordGatePayment(String sessionId, GatePaymentRequest request) {
    final operation = 'payment-$sessionId-${request.quoteId}';
    return _run(
      'payment-$sessionId',
      () => _withKey(operation, (key) => _repository.recordGatePayment(sessionId, request, idempotencyKey: key)),
    );
  }

  Future<ParkingSession> closeSession(String sessionId) {
    final operation = 'exit-$sessionId';
    return _run(operation, () => _withKey(operation, (key) => _repository.closeSession(sessionId, idempotencyKey: key)));
  }

  /// Keeps the key while the outcome is unknown (network / timeout) so a
  /// retry is recognised by the backend; a definite answer clears it.
  Future<T> _withKey<T>(String operation, Future<T> Function(String key) action) async {
    final key = _pendingKeys.putIfAbsent(operation, newIdempotencyKey);
    try {
      final result = await action(key);
      _pendingKeys.remove(operation);
      return result;
    } on NetworkException {
      rethrow;
    } on RequestTimeoutException {
      rethrow;
    } catch (_) {
      _pendingKeys.remove(operation);
      rethrow;
    }
  }

  Future<T> _run<T>(String id, Future<T> Function() action, {bool refresh = true}) async {
    final busy = _ref.read(parkingBusyProvider.notifier);
    if (!busy.tryStart(id)) throw const ConflictException('This is already being processed.');
    try {
      return await action();
    } finally {
      busy.finish(id);
      if (refresh) _ref.read(liveRefreshProvider.notifier).bump();
    }
  }
}

final parkingActionsProvider = Provider<ParkingActions>(ParkingActions.new);
