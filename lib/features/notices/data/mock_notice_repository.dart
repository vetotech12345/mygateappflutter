import '../../../core/errors/app_exception.dart';
import '../../../mock/mock_backend.dart';
import '../../../shared/models/paginated.dart';
import '../domain/notice.dart';

/// DEVELOPMENT ONLY. Residents only receive notices for their society and
/// audience (e.g. "Tower A" notices go to Tower A residents only).
class MockNoticeRepository implements NoticeRepository {
  MockNoticeRepository(this._backend);

  final MockBackend _backend;

  @override
  Future<Paginated<Notice>> getNotices({String? categoryCode, bool unreadOnly = false, int page = 0, int size = 20}) async {
    await _backend.simulateLatency();
    final user = _backend.requireResident();
    final results = _backend
        .noticesVisibleTo(user)
        .where((n) => categoryCode == null || n.categoryCode == categoryCode)
        .where((n) => !unreadOnly || !n.isRead)
        .toList();
    return Paginated.slice(results, page: page, pageSize: size);
  }

  @override
  Future<Notice> getNotice(String id) async {
    await _backend.simulateLatency();
    final user = _backend.requireResident();
    final notice = _backend.noticesVisibleTo(user).where((n) => n.id == id).firstOrNull;
    if (notice == null) throw const NotFoundException('This notice is no longer available.');
    return notice;
  }

  @override
  Future<void> markRead(String id) async {
    final user = _backend.requireResident();
    _backend.markNoticeRead(user.id, id);
  }
}
