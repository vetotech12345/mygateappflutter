import '../../../core/utils/formatters.dart';
import '../../../mock/mock_backend.dart';
import '../../../shared/models/activity_item.dart';
import '../../../shared/models/paginated.dart';
import '../../complaints/domain/complaint.dart';
import '../../deliveries/domain/delivery.dart';
import '../../visitors/domain/visitor.dart';
import '../domain/resident_dashboard.dart';

/// DEVELOPMENT ONLY. Computes what `/residents/dashboard` would return.
class MockResidentRepository implements ResidentRepository {
  MockResidentRepository(this._backend);

  final MockBackend _backend;

  @override
  Future<ResidentDashboard> getDashboard() async {
    await _backend.simulateLatency();
    _backend.expireInvites();
    final user = _backend.requireResident();
    final flats = user.resident!.flats;
    final now = _backend.now;
    bool today(DateTime? value) => value != null && Formatters.isSameDay(value, now);

    final visitors = _backend.visitors.where((v) => flats.contains(v.flat)).toList();
    final deliveries = _backend.deliveries.where((d) => flats.contains(d.flat)).toList();
    final notices = _backend.noticesVisibleTo(user);

    return ResidentDashboard(
      pendingVisitors: visitors.where((v) => v.status == VisitorStatus.pending).toList()
        ..sort((a, b) => b.requestedAt.compareTo(a.requestedAt)),
      pendingDeliveries: deliveries.where((d) => d.status == DeliveryStatus.pending).toList()
        ..sort((a, b) => b.requestedAt.compareTo(a.requestedAt)),
      todayVisitorCount: visitors.where((v) => today(v.entryAt) || (today(v.requestedAt) && !v.isInvite)).length,
      insideNowCount: visitors.where((v) => v.status == VisitorStatus.checkedIn).length,
      todayDeliveryCount: deliveries.where((d) => today(d.requestedAt)).length,
      staffInsideCount: _backend.staff.where((s) => s.isInside && s.assignedFlats.any(flats.contains)).length,
      openComplaintCount: _backend.complaints
          .where((c) => flats.contains(c.flat) && (c.status == ComplaintStatus.open || c.status == ComplaintStatus.inProgress))
          .length,
      unreadNoticeCount: notices.where((n) => !n.isRead).length,
      latestNotices: notices.take(3).toList(),
      recentActivity: _backend.buildActivity(includeFlat: flats.contains, includeComplaints: true).take(6).toList(),
    );
  }

  @override
  Future<Paginated<ActivityItem>> getActivity({ActivityKind? kind, int page = 0, int size = 20}) async {
    await _backend.simulateLatency();
    final flats = _backend.requireResident().resident!.flats;
    final items = _backend.buildActivity(includeFlat: flats.contains, includeComplaints: true, kind: kind);
    return Paginated.slice(items, page: page, pageSize: size);
  }
}
