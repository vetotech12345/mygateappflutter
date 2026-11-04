import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../../../core/pagination/paged_notifier.dart';
import '../../../mock/mock_providers.dart';
import '../../../shared/models/activity_item.dart';
import '../../../shared/models/paginated.dart';
import '../../../shared/services/live_refresh.dart';
import '../../auth/application/auth_providers.dart';
import '../data/mock_resident_repository.dart';
import '../data/resident_repository_impl.dart';
import '../domain/resident_dashboard.dart';

final residentRepositoryProvider = Provider<ResidentRepository>((ref) {
  return selectRepository<ResidentRepository>(
    ref,
    mock: MockResidentRepository.new,
    real: () => ResidentRepositoryImpl(ResidentRemoteDataSource(ref.watch(apiClientProvider))),
  );
});

final residentDashboardProvider = FutureProvider.autoDispose<ResidentDashboard>((ref) {
  ref.watch(liveRefreshProvider);
  ref.watch(sessionKeyProvider);
  return ref.watch(residentRepositoryProvider).getDashboard();
});

class ResidentActivityNotifier extends PagedNotifier<ActivityItem> {
  ResidentActivityNotifier(this.kind);

  final ActivityKind? kind;

  @override
  Future<PagedState<ActivityItem>> build() {
    ref.watch(liveRefreshProvider);
    ref.watch(sessionKeyProvider);
    return super.build();
  }

  @override
  Future<Paginated<ActivityItem>> fetchPage(int page, int pageSize) =>
      ref.read(residentRepositoryProvider).getActivity(kind: kind, page: page, size: pageSize);
}

final residentActivityProvider =
    AsyncNotifierProvider.autoDispose.family<ResidentActivityNotifier, PagedState<ActivityItem>, ActivityKind?>(
  ResidentActivityNotifier.new,
);
