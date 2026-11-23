import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../../../core/pagination/paged_notifier.dart';
import '../../../mock/mock_providers.dart';
import '../../../shared/models/paginated.dart';
import '../../../shared/services/live_refresh.dart';
import '../../auth/application/auth_providers.dart';
import '../data/emergency_alert_remote_data_source.dart';
import '../data/emergency_alert_repository_impl.dart';
import '../data/mock_emergency_alert_repository.dart';
import '../domain/emergency_alert.dart';

final emergencyAlertRepositoryProvider = Provider<EmergencyAlertRepository>((ref) {
  return selectRepository<EmergencyAlertRepository>(
    ref,
    mock: MockEmergencyAlertRepository.new,
    real: () => EmergencyAlertRepositoryImpl(EmergencyAlertRemoteDataSource(ref.watch(apiClientProvider))),
  );
});

/// Open alerts the signed-in user can see, newest first. Shown on both
/// dashboards; screens that need them fresh poll by invalidating this.
final activeAlertsProvider = FutureProvider.autoDispose<List<EmergencyAlert>>((ref) async {
  ref.watch(liveRefreshProvider);
  ref.watch(sessionKeyProvider);
  final page = await ref.watch(emergencyAlertRepositoryProvider).getAlerts(activeOnly: true, size: 50);
  return page.items;
});

class AlertListNotifier extends PagedNotifier<EmergencyAlert> {
  @override
  Future<PagedState<EmergencyAlert>> build() {
    ref.watch(liveRefreshProvider);
    ref.watch(sessionKeyProvider);
    return super.build();
  }

  @override
  Future<Paginated<EmergencyAlert>> fetchPage(int page, int pageSize) =>
      ref.read(emergencyAlertRepositoryProvider).getAlerts(page: page, size: pageSize);
}

final alertListProvider =
    AsyncNotifierProvider.autoDispose<AlertListNotifier, PagedState<EmergencyAlert>>(AlertListNotifier.new);

final alertDetailProvider = FutureProvider.autoDispose.family<EmergencyAlert, String>((ref, id) {
  ref.watch(liveRefreshProvider);
  ref.watch(sessionKeyProvider);
  return ref.watch(emergencyAlertRepositoryProvider).getAlert(id);
});

/// Every alert mutation refreshes dashboards, lists and the open detail.
class AlertActions {
  AlertActions(this._ref);

  final Ref _ref;

  EmergencyAlertRepository get _repository => _ref.read(emergencyAlertRepositoryProvider);

  Future<EmergencyAlert> raise(NewEmergencyAlert alert) => _run(() => _repository.raise(alert));

  Future<EmergencyAlert> cancel(String id, {String? reason}) => _run(() => _repository.cancel(id, reason: reason));

  Future<EmergencyAlert> acknowledge(String id) => _run(() => _repository.acknowledge(id));

  Future<EmergencyAlert> markResponding(String id) => _run(() => _repository.markResponding(id));

  Future<EmergencyAlert> resolve(String id, {String? note}) => _run(() => _repository.resolve(id, note: note));

  Future<EmergencyAlert> _run(Future<EmergencyAlert> Function() action) async {
    final result = await action();
    _ref.read(liveRefreshProvider.notifier).bump();
    return result;
  }
}

final alertActionsProvider = Provider<AlertActions>(AlertActions.new);
