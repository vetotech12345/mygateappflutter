import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../../../core/pagination/paged_notifier.dart';
import '../../../mock/mock_providers.dart';
import '../../../shared/models/paginated.dart';
import '../../../shared/services/live_refresh.dart';
import '../../auth/application/auth_providers.dart';
import '../data/complaint_remote_data_source.dart';
import '../data/complaint_repository_impl.dart';
import '../data/mock_complaint_repository.dart';
import '../domain/complaint.dart';

final complaintRepositoryProvider = Provider<ComplaintRepository>((ref) {
  return selectRepository<ComplaintRepository>(
    ref,
    mock: MockComplaintRepository.new,
    real: () => ComplaintRepositoryImpl(ComplaintRemoteDataSource(ref.watch(apiClientProvider))),
  );
});

class ComplaintListNotifier extends PagedNotifier<Complaint> {
  ComplaintListNotifier(this.status);

  /// `null` loads every status.
  final ComplaintStatus? status;

  @override
  Future<PagedState<Complaint>> build() {
    ref.watch(liveRefreshProvider);
    ref.watch(sessionKeyProvider);
    return super.build();
  }

  @override
  Future<Paginated<Complaint>> fetchPage(int page, int pageSize) =>
      ref.read(complaintRepositoryProvider).getComplaints(status: status, page: page, size: pageSize);
}

final complaintListProvider =
    AsyncNotifierProvider.autoDispose.family<ComplaintListNotifier, PagedState<Complaint>, ComplaintStatus?>(
  ComplaintListNotifier.new,
);

final complaintDetailProvider = FutureProvider.autoDispose.family<Complaint, String>((ref, id) {
  ref.watch(liveRefreshProvider);
  ref.watch(sessionKeyProvider);
  return ref.watch(complaintRepositoryProvider).getComplaint(id);
});

class ComplaintActions {
  ComplaintActions(this._ref);

  final Ref _ref;

  Future<Complaint> create(NewComplaint complaint) async {
    final created = await _ref.read(complaintRepositoryProvider).create(complaint);
    _ref.read(liveRefreshProvider.notifier).bump();
    return created;
  }
}

final complaintActionsProvider = Provider<ComplaintActions>(ComplaintActions.new);
