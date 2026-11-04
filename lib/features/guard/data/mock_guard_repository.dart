import '../../../core/utils/formatters.dart';
import '../../../mock/mock_backend.dart';
import '../../../shared/models/activity_item.dart';
import '../../../shared/models/paginated.dart';
import '../../auth/domain/app_user.dart';
import '../../visitors/domain/visitor.dart';
import '../domain/guard_dashboard.dart';

/// DEVELOPMENT ONLY.
class MockGuardRepository implements GuardRepository {
  MockGuardRepository(this._backend);

  final MockBackend _backend;

  @override
  Future<GuardDashboard> getDashboard() async {
    await _backend.simulateLatency();
    _backend.expireInvites();
    _backend.requireGuard();
    final now = _backend.now;
    bool today(DateTime? value) => value != null && Formatters.isSameDay(value, now);
    final visitors = _backend.visitors;
    return GuardDashboard(
      todayVisitorCount: visitors.where((v) => today(v.entryAt) || (today(v.requestedAt) && !v.isInvite)).length,
      pendingApprovalCount: visitors.where((v) => v.status == VisitorStatus.pending).length,
      approvedWaitingCount: visitors
          .where((v) => v.status == VisitorStatus.approved || (v.status == VisitorStatus.preApproved && v.isPassValidAt(now)))
          .length,
      insideNowCount: visitors.where((v) => v.status == VisitorStatus.checkedIn).length,
      deliveriesTodayCount: _backend.deliveries.where((d) => today(d.requestedAt)).length,
      staffInsideCount: _backend.staff.where((s) => s.isInside).length,
      recentActivity: _backend.buildActivity(includeFlat: (_) => true).take(8).toList(),
    );
  }

  @override
  Future<AppUser> setDuty({required bool onDuty}) async {
    await _backend.simulateLatency();
    final user = _backend.requireGuard();
    final updated = user.copyWith(guard: user.guard!.copyWith(isOnDuty: onDuty));
    _backend.updateAccount(updated);
    return updated;
  }

  @override
  Future<Paginated<ActivityItem>> getActivity({ActivityKind? kind, int page = 0, int size = 20}) async {
    await _backend.simulateLatency();
    _backend.requireGuard();
    return Paginated.slice(_backend.buildActivity(includeFlat: (_) => true, kind: kind), page: page, pageSize: size);
  }
}
