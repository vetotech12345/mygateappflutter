import 'dart:math';

import '../../../core/errors/app_exception.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/json_reader.dart';
import '../../../mock/mock_backend.dart';
import '../../../shared/models/paginated.dart';
import '../../../shared/models/timeline_event.dart';
import '../../auth/domain/app_user.dart';
import '../domain/visitor.dart';
import '../domain/visitor_repository.dart';

/// DEVELOPMENT ONLY. Applies the visitor rules the backend is expected to
/// enforce: flat ownership, the approval state machine, guard permissions
/// and invite validity.
class MockVisitorRepository implements VisitorRepository {
  MockVisitorRepository(this._backend, {Random? random}) : _random = random ?? Random();

  final MockBackend _backend;
  final Random _random;

  @override
  Future<Paginated<Visitor>> getVisitors(VisitorQuery query) async {
    await _backend.simulateLatency();
    _backend.expireInvites();
    final user = _backend.requireUser();
    final now = _backend.now;
    final search = query.search?.trim().toLowerCase() ?? '';

    final results = _backend.visitors.where((v) {
      if (!_canSee(user, v)) return false;
      final inScope = switch (query.scope) {
        VisitorScope.pending => v.status == VisitorStatus.pending,
        VisitorScope.expected => v.status == VisitorStatus.approved ||
            (v.status == VisitorStatus.preApproved && (v.validUntil == null || !now.isAfter(v.validUntil!))),
        VisitorScope.inside => v.status == VisitorStatus.checkedIn,
        VisitorScope.history => true,
      };
      if (!inScope) return false;
      if (query.status != null && v.status != query.status) return false;
      if (query.typeCode != null && v.typeCode != query.typeCode) return false;
      if (query.from != null && _activityTime(v).isBefore(query.from!)) return false;
      if (search.isNotEmpty) {
        final haystack = '${v.name} ${v.mobile} ${v.flat.label} ${v.purpose} ${v.vehicleNumber ?? ''}'.toLowerCase();
        if (!haystack.contains(search)) return false;
      }
      return true;
    }).toList()
      ..sort((a, b) => switch (query.scope) {
            VisitorScope.inside => (b.entryAt ?? b.requestedAt).compareTo(a.entryAt ?? a.requestedAt),
            VisitorScope.history => _activityTime(b).compareTo(_activityTime(a)),
            _ => b.requestedAt.compareTo(a.requestedAt),
          });
    return Paginated.slice(results, page: query.page, pageSize: query.size);
  }

  @override
  Future<Visitor> getVisitor(String id) async {
    await _backend.simulateLatency();
    _backend.expireInvites();
    final user = _backend.requireUser();
    final visitor = _backend.visitorById(id);
    if (!_canSee(user, visitor)) throw const ForbiddenException('This visitor is not linked to your flat.');
    return visitor;
  }

  @override
  Future<Visitor> createRequest(NewVisitorRequest request) async {
    await _backend.simulateLatency();
    final guard = _requireOnDutyGuard();
    final flat = _backend.flatById(request.flatId);
    final gate = guard.guard!.gate;
    final now = _backend.now;
    final visitor = Visitor(
      id: _backend.nextId('vis'),
      name: request.name.trim(),
      mobile: request.mobile,
      typeCode: request.typeCode,
      flat: flat,
      purpose: request.purpose.trim(),
      requestedAt: now,
      status: VisitorStatus.pending,
      photoUrl: request.photoPath,
      gate: gate,
      vehicleNumber: request.vehicleNumber,
      createdBy: guard.displayName,
      history: [
        TimelineEvent(
          title: 'Request created at ${gate.name}',
          at: now,
          actor: guard.displayName,
          status: enumToWire(VisitorStatus.pending),
        ),
      ],
    );
    return _backend.addVisitor(visitor);
  }

  @override
  Future<Visitor> invite(VisitorInvite invite) async {
    await _backend.simulateLatency();
    final resident = _backend.requireResident();
    final flat = _backend.flatById(invite.flatId);
    if (!resident.resident!.flats.contains(flat)) {
      throw const ForbiddenException('You can only invite visitors to your own flat.');
    }
    final now = _backend.now;
    final maxValidity = _backend.referenceData.maxInviteValidity;
    if (!invite.validUntil.isAfter(invite.validFrom)) {
      throw const ValidationException('The end time must be after the start time.');
    }
    if (!invite.validUntil.isAfter(now)) {
      throw const ValidationException('The invite window has already ended.');
    }
    if (invite.validUntil.difference(invite.validFrom) > maxValidity) {
      throw ValidationException('Invites can be valid for at most ${Formatters.duration(maxValidity)}.');
    }
    final visitor = Visitor(
      id: _backend.nextId('vis'),
      name: invite.name.trim(),
      mobile: invite.mobile,
      typeCode: invite.typeCode,
      flat: flat,
      purpose: invite.purpose.trim(),
      requestedAt: now,
      status: VisitorStatus.preApproved,
      vehicleNumber: invite.vehicleNumber,
      createdBy: resident.displayName,
      passCode: _newPassCode(),
      validFrom: invite.validFrom,
      validUntil: invite.validUntil,
      guestCount: invite.guestCount,
      history: [
        TimelineEvent(title: 'Invite created', at: now, actor: resident.displayName, status: enumToWire(VisitorStatus.preApproved)),
      ],
    );
    return _backend.addVisitor(visitor);
  }

  @override
  Future<Visitor> approve(String id) async {
    await _backend.simulateLatency();
    final resident = _requireFlatResident(id);
    return _backend.decideVisitor(id, approve: true, actor: resident.displayName);
  }

  @override
  Future<Visitor> reject(String id, {String? reason}) async {
    await _backend.simulateLatency();
    final resident = _requireFlatResident(id);
    return _backend.decideVisitor(id, approve: false, actor: resident.displayName, reason: reason);
  }

  @override
  Future<Visitor> cancel(String id) async {
    await _backend.simulateLatency();
    final user = _backend.requireUser();
    final visitor = _backend.visitorById(id);
    if (user.role == UserRole.resident) {
      _requireFlatResident(id);
      if (visitor.status != VisitorStatus.preApproved) {
        throw const ConflictException('Only upcoming invites can be cancelled. Reject pending requests instead.');
      }
    } else {
      _requireOnDutyGuard();
      if (visitor.status != VisitorStatus.pending) {
        throw const ConflictException('Only requests that are still waiting can be cancelled.');
      }
    }
    return _backend.cancelVisitor(id, actor: user.displayName);
  }

  @override
  Future<Visitor> markEntry(String id) async {
    await _backend.simulateLatency();
    final guard = _requireOnDutyGuard();
    return _backend.visitorEntry(id, actor: guard.displayName);
  }

  @override
  Future<Visitor> markExit(String id) async {
    await _backend.simulateLatency();
    final guard = _requireOnDutyGuard();
    return _backend.visitorExit(id, actor: guard.displayName);
  }

  @override
  Future<Visitor> verifyPassCode(String code) async {
    await _backend.simulateLatency();
    _requireOnDutyGuard();
    _backend.expireInvites();
    final visitor = _backend.visitors.where((v) => v.passCode == code.trim()).firstOrNull;
    if (visitor == null) throw const NotFoundException('No invite matches this code. Check the code with the visitor.');
    switch (visitor.status) {
      case VisitorStatus.checkedIn:
      case VisitorStatus.checkedOut:
        throw const ConflictException('This invite has already been used.');
      case VisitorStatus.cancelled:
        throw const ValidationException('This invite was cancelled by the resident.');
      case VisitorStatus.expired:
        throw const ValidationException('This invite has expired.');
      default:
        if (!visitor.isPassValidAt(_backend.now)) {
          final from = visitor.validFrom;
          throw ValidationException(
            from == null ? 'This invite is not valid right now.' : 'This invite is valid from ${Formatters.smartDateTime(from)}.',
          );
        }
        return visitor;
    }
  }

  // ----------------------------------------------------------------- rules

  bool _canSee(AppUser user, Visitor visitor) {
    if (user.role == UserRole.resident) return user.resident?.flats.contains(visitor.flat) ?? false;
    return user.role == UserRole.guard;
  }

  AppUser _requireFlatResident(String visitorId) {
    final resident = _backend.requireResident();
    final visitor = _backend.visitorById(visitorId);
    if (!resident.resident!.flats.contains(visitor.flat)) {
      throw const ForbiddenException('You can only respond to visitors for your own flat.');
    }
    return resident;
  }

  AppUser _requireOnDutyGuard() {
    final guard = _backend.requireGuard(permission: GuardPermission.visitorEntry);
    if (!guard.guard!.isOnDuty) {
      throw const ForbiddenException('Start your shift before recording gate entries.', 'GUARD_OFF_DUTY');
    }
    return guard;
  }

  DateTime _activityTime(Visitor v) => v.exitAt ?? v.entryAt ?? v.decidedAt ?? v.requestedAt;

  String _newPassCode() {
    final existing = _backend.visitors.map((v) => v.passCode).whereType<String>().toSet();
    while (true) {
      final code = (100000 + _random.nextInt(900000)).toString();
      if (!existing.contains(code)) return code;
    }
  }
}
