import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../../../core/pagination/paged_notifier.dart';
import '../../../mock/mock_providers.dart';
import '../../../shared/models/paginated.dart';
import '../../../shared/services/live_refresh.dart';
import '../../auth/application/auth_providers.dart';
import '../data/mock_notice_repository.dart';
import '../data/notice_repository_impl.dart';
import '../domain/notice.dart';

final noticeRepositoryProvider = Provider<NoticeRepository>((ref) {
  return selectRepository<NoticeRepository>(
    ref,
    mock: MockNoticeRepository.new,
    real: () => NoticeRepositoryImpl(NoticeRemoteDataSource(ref.watch(apiClientProvider))),
  );
});

/// `category == null` loads all categories; `unreadOnly` filters read notices.
typedef NoticeListArgs = ({String? category, bool unreadOnly});

class NoticeListNotifier extends PagedNotifier<Notice> {
  NoticeListNotifier(this.args);

  final NoticeListArgs args;

  @override
  Future<PagedState<Notice>> build() {
    ref.watch(liveRefreshProvider);
    ref.watch(sessionKeyProvider);
    return super.build();
  }

  @override
  Future<Paginated<Notice>> fetchPage(int page, int pageSize) => ref
      .read(noticeRepositoryProvider)
      .getNotices(categoryCode: args.category, unreadOnly: args.unreadOnly, page: page, size: pageSize);

  void markReadLocally(String id) {
    final current = state.value;
    if (current == null) return;
    replaceWhere((n) => n.id == id, current.items.firstWhere((n) => n.id == id).copyWith(isRead: true));
  }
}

final noticeListProvider =
    AsyncNotifierProvider.autoDispose.family<NoticeListNotifier, PagedState<Notice>, NoticeListArgs>(
  NoticeListNotifier.new,
);

final noticeDetailProvider = FutureProvider.autoDispose.family<Notice, String>((ref, id) {
  ref.watch(sessionKeyProvider);
  return ref.watch(noticeRepositoryProvider).getNotice(id);
});
