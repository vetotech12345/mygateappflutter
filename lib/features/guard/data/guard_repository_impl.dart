import '../../../core/network/api_client.dart';
import '../../../core/network/api_endpoints.dart';
import '../../../core/utils/json_reader.dart';
import '../../../shared/models/activity_item.dart';
import '../../../shared/models/paginated.dart';
import '../../auth/data/app_user_dto.dart';
import '../../auth/domain/app_user.dart';
import '../domain/guard_dashboard.dart';

class GuardRemoteDataSource {
  GuardRemoteDataSource(this._api);

  final ApiClient _api;

  Future<Map<String, dynamic>> dashboard() => _api.getJson(ApiEndpoints.guardDashboard);

  /// Returns the updated user (same shape as `/users/me`).
  Future<Map<String, dynamic>> setDuty(bool onDuty) => _api.postJson(ApiEndpoints.guardDuty, body: {'onDuty': onDuty});

  Future<Map<String, dynamic>> activity(Map<String, dynamic> query) => _api.getJson(ApiEndpoints.guardActivity, query: query);
}

/// `GET /guards/dashboard`:
/// ```json
/// { "todayVisitorCount": 18, "pendingApprovalCount": 2, "approvedWaitingCount": 3,
///   "insideNowCount": 5, "deliveriesTodayCount": 9, "staffInsideCount": 4, "recentActivity": [...] }
/// ```
class GuardRepositoryImpl implements GuardRepository {
  GuardRepositoryImpl(this._remote);

  final GuardRemoteDataSource _remote;

  @override
  Future<GuardDashboard> getDashboard() async {
    final json = await _remote.dashboard();
    return GuardDashboard(
      todayVisitorCount: json.intOr('todayVisitorCount', 0),
      pendingApprovalCount: json.intOr('pendingApprovalCount', 0),
      approvedWaitingCount: json.intOr('approvedWaitingCount', 0),
      insideNowCount: json.intOr('insideNowCount', 0),
      deliveriesTodayCount: json.intOr('deliveriesTodayCount', 0),
      staffInsideCount: json.intOr('staffInsideCount', 0),
      recentActivity: json.objectList('recentActivity').map(ActivityItem.fromJson).toList(),
    );
  }

  @override
  Future<AppUser> setDuty({required bool onDuty}) async => AppUserDto.fromJson(await _remote.setDuty(onDuty));

  @override
  Future<Paginated<ActivityItem>> getActivity({ActivityKind? kind, int page = 0, int size = 20}) async {
    final json = await _remote.activity({'kind': kind == null ? null : enumToWire(kind), 'page': page, 'size': size});
    return Paginated.fromSpringPage(json, ActivityItem.fromJson);
  }
}
