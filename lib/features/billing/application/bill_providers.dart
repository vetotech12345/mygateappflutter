import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/config/app_config.dart';
import '../../../core/network/api_client.dart';
import '../../../core/pagination/paged_notifier.dart';
import '../../../mock/mock_providers.dart';
import '../../../shared/models/paginated.dart';
import '../../../shared/services/feature_backend.dart';
import '../../../shared/services/live_refresh.dart';
import '../../auth/application/auth_providers.dart';
import '../data/bill_repository_impl.dart';
import '../data/mock_bill_repository.dart';
import '../domain/maintenance_bill.dart';

final billBackendProvider = Provider<FeatureBackend>((ref) {
  final config = ref.watch(appConfigProvider);
  return FeatureBackend.resolve(config, serverHasIt: config.billingApiEnabled);
});

/// Whether maintenance bill entry points are shown.
final billsAvailableProvider = Provider<bool>((ref) => ref.watch(billBackendProvider) != FeatureBackend.unavailable);

final billRepositoryProvider = Provider<BillRepository>((ref) {
  return switch (ref.watch(billBackendProvider)) {
    FeatureBackend.mock => MockBillRepository(ref.watch(mockBackendProvider)),
    FeatureBackend.live => BillRepositoryImpl(ref.watch(apiClientProvider)),
    FeatureBackend.unavailable => const UnavailableBillRepository(),
  };
});

void _watchSession(Ref ref) {
  ref.watch(liveRefreshProvider);
  ref.watch(sessionKeyProvider);
}

final billSummaryProvider = FutureProvider.autoDispose<BillSummary>((ref) {
  _watchSession(ref);
  return ref.watch(billRepositoryProvider).getSummary();
});

class BillListNotifier extends PagedNotifier<MaintenanceBill> {
  BillListNotifier(this.scope);

  final BillScope scope;

  @override
  Future<PagedState<MaintenanceBill>> build() {
    _watchSession(ref);
    return super.build();
  }

  @override
  Future<Paginated<MaintenanceBill>> fetchPage(int page, int pageSize) =>
      ref.read(billRepositoryProvider).getBills(scope: scope, page: page, size: pageSize);
}

final billListProvider =
    AsyncNotifierProvider.autoDispose.family<BillListNotifier, PagedState<MaintenanceBill>, BillScope>(BillListNotifier.new);

final billProvider = FutureProvider.autoDispose.family<MaintenanceBill, String>((ref, id) {
  _watchSession(ref);
  return ref.watch(billRepositoryProvider).getBill(id);
});
