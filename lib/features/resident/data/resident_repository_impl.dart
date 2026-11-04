import '../../../core/network/api_client.dart';
import '../../../core/network/api_endpoints.dart';
import '../../../core/utils/json_reader.dart';
import '../../../shared/models/activity_item.dart';
import '../../../shared/models/paginated.dart';
import '../../deliveries/data/delivery_dto.dart';
import '../../notices/data/notice_dto.dart';
import '../../visitors/data/visitor_dto.dart';
import '../domain/resident_dashboard.dart';

class ResidentRemoteDataSource {
  ResidentRemoteDataSource(this._api);

  final ApiClient _api;

  Future<Map<String, dynamic>> dashboard() => _api.getJson(ApiEndpoints.residentDashboard);

  Future<Map<String, dynamic>> activity(Map<String, dynamic> query) =>
      _api.getJson(ApiEndpoints.residentActivity, query: query);
}

/// `GET /residents/dashboard`:
/// ```json
/// { "pendingVisitors": [...], "pendingDeliveries": [...], "todayVisitorCount": 4,
///   "insideNowCount": 1, "todayDeliveryCount": 2, "staffInsideCount": 1,
///   "openComplaintCount": 2, "unreadNoticeCount": 3, "latestNotices": [...],
///   "recentActivity": [...] }
/// ```
class ResidentRepositoryImpl implements ResidentRepository {
  ResidentRepositoryImpl(this._remote);

  final ResidentRemoteDataSource _remote;

  @override
  Future<ResidentDashboard> getDashboard() async {
    final json = await _remote.dashboard();
    return ResidentDashboard(
      pendingVisitors: json.objectList('pendingVisitors').map(VisitorDto.fromJson).toList(),
      pendingDeliveries: json.objectList('pendingDeliveries').map(DeliveryDto.fromJson).toList(),
      todayVisitorCount: json.intOr('todayVisitorCount', 0),
      insideNowCount: json.intOr('insideNowCount', 0),
      todayDeliveryCount: json.intOr('todayDeliveryCount', 0),
      staffInsideCount: json.intOr('staffInsideCount', 0),
      openComplaintCount: json.intOr('openComplaintCount', 0),
      unreadNoticeCount: json.intOr('unreadNoticeCount', 0),
      latestNotices: json.objectList('latestNotices').map(NoticeDto.fromJson).toList(),
      recentActivity: json.objectList('recentActivity').map(ActivityItem.fromJson).toList(),
    );
  }

  @override
  Future<Paginated<ActivityItem>> getActivity({ActivityKind? kind, int page = 0, int size = 20}) async {
    final json = await _remote.activity({'kind': kind == null ? null : enumToWire(kind), 'page': page, 'size': size});
    return Paginated.fromSpringPage(json, ActivityItem.fromJson);
  }
}
