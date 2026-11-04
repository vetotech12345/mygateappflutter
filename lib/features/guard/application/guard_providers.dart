import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../../../mock/mock_providers.dart';
import '../../../shared/services/live_refresh.dart';
import '../../auth/application/auth_providers.dart';
import '../data/guard_repository_impl.dart';
import '../data/mock_guard_repository.dart';
import '../domain/guard_dashboard.dart';

final guardRepositoryProvider = Provider<GuardRepository>((ref) {
  return selectRepository<GuardRepository>(
    ref,
    mock: MockGuardRepository.new,
    real: () => GuardRepositoryImpl(GuardRemoteDataSource(ref.watch(apiClientProvider))),
  );
});

final guardDashboardProvider = FutureProvider.autoDispose<GuardDashboard>((ref) {
  ref.watch(liveRefreshProvider);
  ref.watch(sessionKeyProvider);
  return ref.watch(guardRepositoryProvider).getDashboard();
});

/// Starts / ends the guard's shift and publishes the updated user.
class DutyController extends Notifier<bool> {
  /// `true` while a duty change is in flight.
  @override
  bool build() => false;

  Future<void> setOnDuty(bool onDuty) async {
    if (state) return;
    state = true;
    try {
      final user = await ref.read(guardRepositoryProvider).setDuty(onDuty: onDuty);
      ref.read(authControllerProvider.notifier).updateUser(user);
      ref.read(liveRefreshProvider.notifier).bump();
    } finally {
      state = false;
    }
  }
}

final dutyControllerProvider = NotifierProvider<DutyController, bool>(DutyController.new);
