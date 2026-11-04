import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/network/api_client.dart';
import '../../../core/pagination/paged_notifier.dart';
import '../../../mock/mock_providers.dart';
import '../../../shared/models/paginated.dart';
import '../../../shared/services/busy_ids.dart';
import '../../../shared/services/live_refresh.dart';
import '../../auth/application/auth_providers.dart';
import '../data/domestic_help_remote_data_source.dart';
import '../data/domestic_help_repository_impl.dart';
import '../data/mock_domestic_help_repository.dart';
import '../domain/domestic_staff.dart';

final domesticHelpRepositoryProvider = Provider<DomesticHelpRepository>((ref) {
  return selectRepository<DomesticHelpRepository>(
    ref,
    mock: MockDomesticHelpRepository.new,
    real: () => DomesticHelpRepositoryImpl(DomesticHelpRemoteDataSource(ref.watch(apiClientProvider))),
  );
});

typedef StaffListArgs = ({String search, StaffPresence presence});

class StaffListNotifier extends PagedNotifier<DomesticStaff> {
  StaffListNotifier(this.args);

  final StaffListArgs args;

  @override
  Future<PagedState<DomesticStaff>> build() {
    ref.watch(liveRefreshProvider);
    ref.watch(sessionKeyProvider);
    return super.build();
  }

  @override
  Future<Paginated<DomesticStaff>> fetchPage(int page, int pageSize) {
    return ref.read(domesticHelpRepositoryProvider).getStaff(StaffQuery(
          search: args.search.isEmpty ? null : args.search,
          presence: args.presence,
          page: page,
          size: pageSize,
        ));
  }
}

final staffListProvider =
    AsyncNotifierProvider.autoDispose.family<StaffListNotifier, PagedState<DomesticStaff>, StaffListArgs>(
  StaffListNotifier.new,
);

final staffDetailProvider = FutureProvider.autoDispose.family<DomesticStaff, String>((ref, id) {
  ref.watch(liveRefreshProvider);
  ref.watch(sessionKeyProvider);
  return ref.watch(domesticHelpRepositoryProvider).getStaffMember(id);
});

typedef AttendanceArgs = ({String? staffId, DateTime? from});

class AttendanceNotifier extends PagedNotifier<AttendanceRecord> {
  AttendanceNotifier(this.args);

  final AttendanceArgs args;

  @override
  Future<PagedState<AttendanceRecord>> build() {
    ref.watch(liveRefreshProvider);
    ref.watch(sessionKeyProvider);
    return super.build();
  }

  @override
  Future<Paginated<AttendanceRecord>> fetchPage(int page, int pageSize) => ref
      .read(domesticHelpRepositoryProvider)
      .getAttendance(staffId: args.staffId, from: args.from, page: page, size: pageSize);
}

final attendanceProvider =
    AsyncNotifierProvider.autoDispose.family<AttendanceNotifier, PagedState<AttendanceRecord>, AttendanceArgs>(
  AttendanceNotifier.new,
);

final staffBusyProvider = NotifierProvider<BusyIds, Set<String>>(BusyIds.new);

class StaffActions {
  StaffActions(this._ref);

  final Ref _ref;

  Future<DomesticStaff> checkIn(String id) => _run(id, () => _ref.read(domesticHelpRepositoryProvider).checkIn(id));

  Future<DomesticStaff> checkOut(String id) => _run(id, () => _ref.read(domesticHelpRepositoryProvider).checkOut(id));

  Future<DomesticStaff> _run(String id, Future<DomesticStaff> Function() action) async {
    final busy = _ref.read(staffBusyProvider.notifier);
    if (!busy.tryStart(id)) throw const ConflictException('Already recording this movement.');
    try {
      return await action();
    } finally {
      busy.finish(id);
      _ref.read(liveRefreshProvider.notifier).bump();
    }
  }
}

final staffActionsProvider = Provider<StaffActions>(StaffActions.new);
