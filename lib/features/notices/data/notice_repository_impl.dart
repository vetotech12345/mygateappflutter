import '../../../core/network/api_client.dart';
import '../../../core/network/api_endpoints.dart';
import '../../../shared/models/paginated.dart';
import '../domain/notice.dart';
import 'notice_dto.dart';

/// Remote data source for notices.
class NoticeRemoteDataSource {
  NoticeRemoteDataSource(this._api);

  final ApiClient _api;

  Future<Map<String, dynamic>> list(Map<String, dynamic> query) => _api.getJson(ApiEndpoints.notices, query: query);

  Future<Map<String, dynamic>> get(String id) => _api.getJson(ApiEndpoints.notice(id));

  Future<void> markRead(String id) => _api.postJson(ApiEndpoints.markNoticeRead(id));
}

class NoticeRepositoryImpl implements NoticeRepository {
  NoticeRepositoryImpl(this._remote);

  final NoticeRemoteDataSource _remote;

  @override
  Future<Paginated<Notice>> getNotices({String? categoryCode, bool unreadOnly = false, int page = 0, int size = 20}) async {
    final json = await _remote.list({
      'category': categoryCode,
      'unread': unreadOnly ? true : null,
      'page': page,
      'size': size,
    });
    return Paginated.fromSpringPage(json, NoticeDto.fromJson);
  }

  @override
  Future<Notice> getNotice(String id) async => NoticeDto.fromJson(await _remote.get(id));

  @override
  Future<void> markRead(String id) => _remote.markRead(id);
}
