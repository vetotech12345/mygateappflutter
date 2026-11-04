import '../../../core/errors/app_exception.dart';
import '../../../mock/mock_backend.dart';
import '../../../shared/models/paginated.dart';
import '../../auth/domain/app_user.dart';
import '../domain/domestic_staff.dart';

/// DEVELOPMENT ONLY. Only guards with the staff-attendance permission can
/// record movements; residents only see staff assigned to their flats.
class MockDomesticHelpRepository implements DomesticHelpRepository {
  MockDomesticHelpRepository(this._backend);

  final MockBackend _backend;

  @override
  Future<Paginated<DomesticStaff>> getStaff(StaffQuery query) async {
    await _backend.simulateLatency();
    final user = _backend.requireUser();
    final search = query.search?.trim().toLowerCase() ?? '';
    final results = _backend.staff.where((s) {
      if (!_canSee(user, s)) return false;
      if (query.presence == StaffPresence.inside && !s.isInside) return false;
      if (query.presence == StaffPresence.outside && s.isInside) return false;
      if (query.categoryCode != null && s.categoryCode != query.categoryCode) return false;
      if (search.isNotEmpty) {
        final haystack = '${s.name} ${s.mobile} ${s.passNumber ?? ''} ${s.assignedFlats.map((f) => f.label).join(' ')}'.toLowerCase();
        if (!haystack.contains(search)) return false;
      }
      return true;
    }).toList()
      ..sort((a, b) {
        if (a.isInside != b.isInside) return a.isInside ? -1 : 1;
        return a.name.compareTo(b.name);
      });
    return Paginated.slice(results, page: query.page, pageSize: query.size);
  }

  @override
  Future<DomesticStaff> getStaffMember(String id) async {
    await _backend.simulateLatency();
    final user = _backend.requireUser();
    final member = _backend.staffById(id);
    if (!_canSee(user, member)) throw const ForbiddenException('This staff member is not assigned to your flat.');
    return member;
  }

  @override
  Future<Paginated<AttendanceRecord>> getAttendance({String? staffId, DateTime? from, int page = 0, int size = 20}) async {
    await _backend.simulateLatency();
    final user = _backend.requireUser();
    final visibleIds = _backend.staff.where((s) => _canSee(user, s)).map((s) => s.id).toSet();
    final records = _backend.attendance.where((r) {
      if (!visibleIds.contains(r.staffId)) return false;
      if (staffId != null && r.staffId != staffId) return false;
      if (from != null && r.checkInAt.isBefore(from)) return false;
      return true;
    }).toList()
      ..sort((a, b) => (b.checkOutAt ?? b.checkInAt).compareTo(a.checkOutAt ?? a.checkInAt));
    return Paginated.slice(records, page: page, pageSize: size);
  }

  @override
  Future<DomesticStaff> checkIn(String staffId) async {
    await _backend.simulateLatency();
    final guard = _requireAttendanceGuard();
    return _backend.staffCheckIn(staffId, actor: guard.displayName, gate: guard.guard!.gate);
  }

  @override
  Future<DomesticStaff> checkOut(String staffId) async {
    await _backend.simulateLatency();
    final guard = _requireAttendanceGuard();
    return _backend.staffCheckOut(staffId, actor: guard.displayName);
  }

  bool _canSee(AppUser user, DomesticStaff staff) {
    if (user.role == UserRole.resident) {
      final flats = user.resident?.flats ?? const [];
      return staff.assignedFlats.any(flats.contains);
    }
    return user.role == UserRole.guard;
  }

  AppUser _requireAttendanceGuard() {
    final guard = _backend.requireGuard(permission: GuardPermission.staffAttendance);
    if (!guard.guard!.isOnDuty) {
      throw const ForbiddenException('Start your shift before recording gate entries.', 'GUARD_OFF_DUTY');
    }
    return guard;
  }
}
