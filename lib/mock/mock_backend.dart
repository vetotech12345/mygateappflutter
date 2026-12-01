// DEVELOPMENT ONLY.
//
// An in-memory stand-in for the Spring Boot backend so the app can be used
// end-to-end before the real API exists. It is only reachable when
// `AppConfig.useMockData` is true, which can never be the case in production
// builds. It enforces the same business rules the backend is expected to
// enforce (flat ownership, approval state machine, guard permissions).

import 'dart:async';

import '../core/errors/app_exception.dart';
import '../core/utils/json_reader.dart';
import '../features/alerts/domain/emergency_alert.dart';
import '../features/amenities/domain/amenity.dart';
import '../features/auth/domain/app_user.dart';
import '../features/billing/domain/maintenance_bill.dart';
import '../features/complaints/domain/complaint.dart';
import '../features/deliveries/domain/delivery.dart';
import '../features/domestic_help/domain/domestic_staff.dart';
import '../features/family/domain/household_member.dart';
import '../features/gate_pass/domain/gate_pass.dart';
import '../features/kid_pass/domain/kid_exit_pass.dart';
import '../features/events/domain/society_event.dart';
import '../features/pets/domain/pet.dart';
import '../features/polls/domain/poll.dart';
import '../features/notices/domain/notice.dart';
import '../features/notifications/domain/app_notification.dart';
import '../features/society/domain/society.dart';
import '../features/visitors/domain/visitor.dart';
import '../shared/models/activity_item.dart';
import '../shared/models/lookup_item.dart';
import '../shared/models/society_refs.dart';
import '../shared/models/timeline_event.dart';
import '../shared/services/reference_data/reference_data.dart';
import 'mock_amenities.dart';
import 'mock_billing.dart';
import 'mock_emergency_alerts.dart';
import 'mock_events.dart';
import 'mock_family.dart';
import 'mock_gate_passes.dart';
import 'mock_home_setup.dart';
import 'mock_kid_passes.dart';
import 'mock_parking_seed.dart';
import 'mock_pets.dart';
import 'mock_polls.dart';
import 'mock_parking_state.dart';
import 'mock_seed.dart';
import 'mock_society_seed.dart';

class MockAccount {
  MockAccount(this.user);

  AppUser user;
}

class MockBackend {
  MockBackend({
    this.latency = const Duration(milliseconds: 450),
    this.autoResponseDelay,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now {
    seedMockData(this);
    seedSocietyData(this);
    seedParkingData(this);
    seedEmergencyAlerts(this);
    seedFamily(this);
    seedKidPasses(this);
    seedGatePasses(this);
    seedPets(this);
    seedPolls(this);
    seedEvents(this);
    seedAmenities(this);
    seedBills(this);
  }

  /// Every demo account uses this OTP. Never valid outside mock mode.
  static const demoOtp = '123456';

  final Duration latency;
  final Duration? autoResponseDelay;
  final DateTime Function() _clock;

  DateTime get now => _clock();

  final referenceData = ReferenceData.defaults();
  final society = const SocietyRef(id: 'soc_greenwood', name: 'Greenwood Residency', city: 'Pune');
  final mainGate = const GateRef(id: 'gate_main', name: 'Main Gate');
  final serviceGate = const GateRef(id: 'gate_service', name: 'Service Gate');

  final flats = <FlatRef>[];
  final accounts = <MockAccount>[];
  final visitors = <Visitor>[];
  final deliveries = <Delivery>[];
  final staff = <DomesticStaff>[];
  final attendance = <AttendanceRecord>[];
  final complaints = <Complaint>[];
  final notices = <Notice>[];
  final emergencyAlerts = <EmergencyAlert>[];

  /// Family members by flat id (registered residents are the accounts).
  final familyMembers = <String, List<HouseholdMember>>{};
  final kidPasses = <KidExitPass>[];
  final gatePasses = <GatePass>[];

  /// Pets by flat id.
  final pets = <String, List<Pet>>{};

  /// userId → whether the resident shares their number in the directory.
  final directoryShowMobile = <String, bool>{};

  /// Polls with the votes of residents who have no demo account.
  final polls = <Poll>[];

  /// pollId → userId → optionId for demo accounts.
  final pollVotes = <String, Map<String, String>>{};

  /// Events with the head count of residents who have no demo account.
  final events = <SocietyEvent>[];

  /// eventId → userId → people coming (including the resident).
  final eventRsvps = <String, Map<String, int>>{};

  /// Bookable society amenities and every flat's bookings.
  final amenities = <Amenity>[];
  final amenityBookings = <AmenityBooking>[];

  /// `amenityId|start` of slots taken by residents without demo accounts.
  final takenAmenitySlots = <String>{};

  /// Monthly maintenance bills of every flat.
  final maintenanceBills = <MaintenanceBill>[];

  /// App feedback sent from Help & Support.
  final feedback = <({String userId, String message, DateTime at})>[];
  final noticeReads = <String, Set<String>>{};
  final notifications = <String, List<AppNotification>>{};
  final preferences = <String, NotificationPreferences>{};
  final devices = <String, Set<String>>{};
  final failedOtpAttempts = <String, int>{};

  // Societies, memberships and parking (see mock_society_seed.dart and
  // mock_parking_seed.dart).

  /// Society profiles by society id.
  final societyDirectory = <String, SocietyProfile>{};

  /// userId → societyId → the user as `/users/me` returns it in that society.
  final userSocietyProfiles = <String, Map<String, AppUser>>{};

  /// Flats of societies other than [society] (the guard flat picker keeps
  /// using [flats]).
  final extraFlats = <FlatRef>[];

  /// Tower, wing, floor and size of every flat.
  final flatDetails = <String, FlatDetails>{};

  /// "Add Home" requests (see mock_home_setup.dart).
  final homeRequests = <MockHomeRequest>[];

  final parking = MockParkingState();

  /// Simulated server-side session: the user the current tokens belong to.
  String? sessionUserId;

  final _push = StreamController<AppNotification>.broadcast();
  final _timers = <Timer>[];
  int _sequence = 5000;

  /// Notifications delivered to the signed-in device (foreground "push").
  Stream<AppNotification> get pushStream => _push.stream;

  Future<void> simulateLatency() =>
      latency == Duration.zero ? Future<void>.value() : Future<void>.delayed(latency);

  String nextId(String prefix) => '${prefix}_${_sequence++}';

  /// Runs [action] after [delay] (simulated society-office or resident
  /// responses). Timers are cancelled on [dispose].
  void schedule(Duration delay, void Function() action) => _schedule(delay, action);

  void dispose() {
    for (final timer in _timers) {
      timer.cancel();
    }
    _push.close();
  }

  // ---------------------------------------------------------------- accounts

  MockAccount? accountByMobile(String mobile) {
    for (final account in accounts) {
      if (account.user.mobile == mobile) return account;
    }
    return null;
  }

  MockAccount? accountById(String id) {
    for (final account in accounts) {
      if (account.user.id == id) return account;
    }
    return null;
  }

  AppUser requireUser() {
    final id = sessionUserId;
    final account = id == null ? null : accountById(id);
    if (account == null) throw const UnauthorizedException();
    if (!account.user.isActive) throw const ForbiddenException('Your account is inactive.');
    return account.user;
  }

  AppUser requireResident() {
    final user = requireUser();
    if (user.role != UserRole.resident || user.resident == null) {
      throw const ForbiddenException('Only residents can do this.');
    }
    return user;
  }

  AppUser requireGuard({GuardPermission? permission}) {
    final user = requireUser();
    final guard = user.guard;
    if (user.role != UserRole.guard || guard == null) {
      throw const ForbiddenException('Only security staff can do this.');
    }
    if (permission != null && !guard.can(permission)) {
      throw const ForbiddenException('You are not permitted to record this. Contact your supervisor.');
    }
    return user;
  }

  void updateAccount(AppUser user) {
    final account = accountById(user.id);
    if (account != null) account.user = user;
  }

  Iterable<MockAccount> residentsOfFlat(FlatRef flat) => accounts.where(
        (a) => a.user.role == UserRole.resident && a.user.isActive && (a.user.resident?.flats.contains(flat) ?? false),
      );

  Iterable<MockAccount> guardsAtGate(GateRef? gate) {
    final guards = accounts.where((a) => a.user.role == UserRole.guard);
    final atGate = guards.where((a) => a.user.guard?.gate == gate);
    return atGate.isEmpty ? guards : atGate;
  }

  FlatRef flatById(String id) {
    for (final flat in flats) {
      if (flat.id == id) return flat;
    }
    throw const ValidationException('Select a valid destination flat.');
  }

  String visitorTypeLabel(String code) => lookupLabel(referenceData.visitorTypes, code);
  String deliveryCategoryLabel(String code) => lookupLabel(referenceData.deliveryCategories, code);
  String staffCategoryLabel(String code) => lookupLabel(referenceData.staffCategories, code);

  // ----------------------------------------------------------- notifications

  List<AppNotification> notificationsFor(String userId) => notifications.putIfAbsent(userId, () => []);

  NotificationPreferences preferencesFor(String userId) =>
      preferences.putIfAbsent(userId, NotificationPreferences.defaults);

  void notify(
    String userId, {
    required NotificationType type,
    required String title,
    required String body,
    String? referenceId,
    String? referenceType,
    bool force = false,
  }) {
    final notification = AppNotification(
      id: nextId('ntf'),
      type: type,
      title: title,
      body: body,
      createdAt: now,
      referenceId: referenceId,
      referenceType: referenceType,
    );
    notificationsFor(userId).insert(0, notification);
    final shouldPush = force || preferencesFor(userId).isEnabled(type);
    if (shouldPush && userId == sessionUserId && !_push.isClosed) _push.add(notification);
  }

  void _notifyFlat(FlatRef flat, {required NotificationType type, required String title, required String body, String? referenceId}) {
    for (final resident in residentsOfFlat(flat)) {
      notify(resident.user.id, type: type, title: title, body: body, referenceId: referenceId);
    }
  }

  void _notifyGuards(GateRef? gate, {required NotificationType type, required String title, required String body, String? referenceId}) {
    for (final guard in guardsAtGate(gate)) {
      notify(guard.user.id, type: type, title: title, body: body, referenceId: referenceId);
    }
  }

  void _schedule(Duration delay, void Function() action) {
    _timers.add(Timer(delay, action));
  }

  // ---------------------------------------------------------------- visitors

  Visitor visitorById(String id) {
    for (final visitor in visitors) {
      if (visitor.id == id) return visitor;
    }
    throw const NotFoundException('This visitor record no longer exists.');
  }

  Visitor _saveVisitor(Visitor visitor) {
    final index = visitors.indexWhere((v) => v.id == visitor.id);
    if (index == -1) {
      visitors.insert(0, visitor);
    } else {
      visitors[index] = visitor;
    }
    return visitor;
  }

  TimelineEvent _event(String title, {String? actor, String? description, Enum? status}) => TimelineEvent(
        title: title,
        at: now,
        actor: actor,
        description: description,
        status: status == null ? null : enumToWire(status),
      );

  /// Stores a new visitor. Pending gate requests notify the flat's residents.
  Visitor addVisitor(Visitor visitor) {
    _saveVisitor(visitor);
    if (visitor.status == VisitorStatus.pending) {
      _notifyFlat(
        visitor.flat,
        type: NotificationType.visitorApprovalRequest,
        title: '${visitor.name} is at the ${visitor.gate?.name ?? 'gate'}',
        body: '${visitorTypeLabel(visitor.typeCode)} · ${visitor.purpose}. Tap to approve or reject.',
        referenceId: visitor.id,
      );
      final delay = autoResponseDelay;
      if (delay != null && residentsOfFlat(visitor.flat).isEmpty) {
        // No demo account lives here, so simulate the resident answering.
        _schedule(delay, () {
          final current = visitors.where((v) => v.id == visitor.id).firstOrNull;
          if (current?.status == VisitorStatus.pending) {
            decideVisitor(visitor.id, approve: true, actor: 'Resident of ${visitor.flat.label}');
          }
        });
      }
    }
    return visitor;
  }

  Visitor decideVisitor(String id, {required bool approve, required String actor, String? reason}) {
    final visitor = visitorById(id);
    if (visitor.status != VisitorStatus.pending) {
      throw const ConflictException('This request has already been handled.');
    }
    final status = approve ? VisitorStatus.approved : VisitorStatus.rejected;
    final updated = _saveVisitor(visitor.copyWith(
      status: status,
      decidedAt: now,
      decidedBy: actor,
      rejectionReason: approve ? null : ((reason?.isEmpty ?? true) ? null : reason),
      history: [
        ...visitor.history,
        _event(approve ? 'Approved by resident' : 'Rejected by resident', actor: actor, description: reason, status: status),
      ],
    ));
    _notifyGuards(
      visitor.gate,
      type: approve ? NotificationType.visitorApproved : NotificationType.visitorRejected,
      title: approve ? '${visitor.name} approved' : '${visitor.name} rejected',
      body: approve
          ? '${visitor.flat.label} approved entry. You can let them in.'
          : '${visitor.flat.label} declined this visitor. Do not allow entry.',
      referenceId: visitor.id,
    );
    return updated;
  }

  Visitor visitorEntry(String id, {required String actor}) {
    final visitor = visitorById(id);
    switch (visitor.status) {
      case VisitorStatus.rejected:
        throw const ForbiddenException('Entry is not allowed: the resident rejected this visitor.');
      case VisitorStatus.checkedIn:
        throw const ConflictException('Entry has already been recorded for this visitor.');
      case VisitorStatus.pending:
        throw const ConflictException('Waiting for the resident to approve this visitor.');
      case VisitorStatus.preApproved:
        if (!visitor.isPassValidAt(now)) {
          throw const ValidationException('This invite is not valid at this time.');
        }
      case VisitorStatus.approved:
        break;
      case VisitorStatus.checkedOut:
      case VisitorStatus.cancelled:
      case VisitorStatus.expired:
        throw const ConflictException('This visit is closed. Create a new entry instead.');
    }
    final updated = _saveVisitor(visitor.copyWith(
      status: VisitorStatus.checkedIn,
      entryAt: now,
      history: [...visitor.history, _event('Entered the premises', actor: actor, status: VisitorStatus.checkedIn)],
    ));
    _notifyFlat(
      visitor.flat,
      type: NotificationType.visitorCheckedIn,
      title: '${visitor.name} has entered',
      body: 'Checked in at ${visitor.gate?.name ?? 'the gate'}.',
      referenceId: visitor.id,
    );
    return updated;
  }

  Visitor visitorExit(String id, {required String actor}) {
    final visitor = visitorById(id);
    if (visitor.status == VisitorStatus.checkedOut) {
      throw const ConflictException('Exit has already been recorded for this visitor.');
    }
    if (visitor.status != VisitorStatus.checkedIn) {
      throw const ConflictException('This visitor is not inside the premises.');
    }
    return _saveVisitor(visitor.copyWith(
      status: VisitorStatus.checkedOut,
      exitAt: now,
      history: [...visitor.history, _event('Exited the premises', actor: actor, status: VisitorStatus.checkedOut)],
    ));
  }

  Visitor cancelVisitor(String id, {required String actor}) {
    final visitor = visitorById(id);
    if (visitor.status != VisitorStatus.pending && visitor.status != VisitorStatus.preApproved) {
      throw const ConflictException('Only pending requests or upcoming invites can be cancelled.');
    }
    return _saveVisitor(visitor.copyWith(
      status: VisitorStatus.cancelled,
      history: [...visitor.history, _event('Cancelled', actor: actor, status: VisitorStatus.cancelled)],
    ));
  }

  /// Invites whose window has passed become expired (server-side job).
  void expireInvites() {
    for (final visitor in [...visitors]) {
      final until = visitor.validUntil;
      if (visitor.status == VisitorStatus.preApproved && until != null && now.isAfter(until)) {
        _saveVisitor(visitor.copyWith(
          status: VisitorStatus.expired,
          history: [...visitor.history, _event('Invite expired', status: VisitorStatus.expired)],
        ));
      }
    }
  }

  // -------------------------------------------------------------- deliveries

  Delivery deliveryById(String id) {
    for (final delivery in deliveries) {
      if (delivery.id == id) return delivery;
    }
    throw const NotFoundException('This delivery record no longer exists.');
  }

  Delivery _saveDelivery(Delivery delivery) {
    final index = deliveries.indexWhere((d) => d.id == delivery.id);
    if (index == -1) {
      deliveries.insert(0, delivery);
    } else {
      deliveries[index] = delivery;
    }
    return delivery;
  }

  Delivery addDelivery(Delivery delivery) {
    _saveDelivery(delivery);
    final category = deliveryCategoryLabel(delivery.categoryCode);
    _notifyFlat(
      delivery.flat,
      type: NotificationType.deliveryArrival,
      title: delivery.status == DeliveryStatus.pending
          ? '$category delivery from ${delivery.company} needs approval'
          : '$category delivery from ${delivery.company} has arrived',
      body: '${delivery.agentName} is at the ${delivery.gate?.name ?? 'gate'}.',
      referenceId: delivery.id,
    );
    final delay = autoResponseDelay;
    if (delay != null && delivery.status == DeliveryStatus.pending && residentsOfFlat(delivery.flat).isEmpty) {
      _schedule(delay, () {
        final current = deliveries.where((d) => d.id == delivery.id).firstOrNull;
        if (current?.status == DeliveryStatus.pending) {
          decideDelivery(delivery.id, DeliveryStatus.approved, actor: 'Resident of ${delivery.flat.label}');
        }
      });
    }
    return delivery;
  }

  Delivery decideDelivery(String id, DeliveryStatus decision, {required String actor}) {
    assert(decision == DeliveryStatus.approved || decision == DeliveryStatus.rejected || decision == DeliveryStatus.leftAtGate);
    final delivery = deliveryById(id);
    if (delivery.status != DeliveryStatus.pending) {
      throw const ConflictException('This delivery has already been handled.');
    }
    final title = switch (decision) {
      DeliveryStatus.approved => 'Approved by resident',
      DeliveryStatus.rejected => 'Rejected by resident',
      _ => 'Resident asked to leave it at the gate',
    };
    final updated = _saveDelivery(delivery.copyWith(
      status: decision,
      decidedAt: now,
      history: [...delivery.history, _event(title, actor: actor, status: decision)],
    ));
    _notifyGuards(
      delivery.gate,
      type: NotificationType.deliveryArrival,
      title: '${delivery.company} delivery for ${delivery.flat.label}',
      body: switch (decision) {
        DeliveryStatus.approved => 'Approved. The agent can go up.',
        DeliveryStatus.rejected => 'Rejected. Do not allow entry.',
        _ => 'Keep the parcel at the security desk.',
      },
      referenceId: delivery.id,
    );
    return updated;
  }

  Delivery deliveryEntry(String id, {required String actor}) {
    final delivery = deliveryById(id);
    if (delivery.status == DeliveryStatus.entered) {
      throw const ConflictException('Entry has already been recorded for this delivery.');
    }
    if (delivery.status != DeliveryStatus.approved) {
      throw const ConflictException('This delivery is not approved for entry.');
    }
    return _saveDelivery(delivery.copyWith(
      status: DeliveryStatus.entered,
      entryAt: now,
      history: [...delivery.history, _event('Agent entered', actor: actor, status: DeliveryStatus.entered)],
    ));
  }

  Delivery deliveryExit(String id, {required String actor}) {
    final delivery = deliveryById(id);
    if (delivery.status == DeliveryStatus.completed) {
      throw const ConflictException('Exit has already been recorded for this delivery.');
    }
    if (delivery.status != DeliveryStatus.entered) {
      throw const ConflictException('The delivery agent is not inside.');
    }
    return _saveDelivery(delivery.copyWith(
      status: DeliveryStatus.completed,
      exitAt: now,
      history: [...delivery.history, _event('Agent exited', actor: actor, status: DeliveryStatus.completed)],
    ));
  }

  // ------------------------------------------------------------------- staff

  DomesticStaff staffById(String id) {
    for (final member in staff) {
      if (member.id == id) return member;
    }
    throw const NotFoundException('This staff member is not registered.');
  }

  void _saveStaff(DomesticStaff member) {
    final index = staff.indexWhere((s) => s.id == member.id);
    staff[index] = member;
  }

  DomesticStaff staffCheckIn(String id, {required String actor, GateRef? gate}) {
    final member = staffById(id);
    if (member.isInside) throw const ConflictException('Check-in already recorded. Check them out first.');
    final updated = member.copyWith(isInside: true, lastCheckInAt: now);
    _saveStaff(updated);
    attendance.insert(
      0,
      AttendanceRecord(
        id: nextId('att'),
        staffId: member.id,
        staffName: member.name,
        categoryCode: member.categoryCode,
        checkInAt: now,
        gate: gate,
        recordedBy: actor,
      ),
    );
    for (final flat in member.assignedFlats) {
      _notifyFlat(
        flat,
        type: NotificationType.domesticHelpArrival,
        title: '${member.name} has arrived',
        body: '${staffCategoryLabel(member.categoryCode)} checked in at ${gate?.name ?? 'the gate'}.',
        referenceId: member.id,
      );
    }
    return updated;
  }

  DomesticStaff staffCheckOut(String id, {required String actor}) {
    final member = staffById(id);
    if (!member.isInside) throw const ConflictException('Check-out already recorded.');
    final updated = member.copyWith(isInside: false, lastCheckOutAt: now);
    _saveStaff(updated);
    final index = attendance.indexWhere((r) => r.staffId == id && r.isOpen);
    if (index != -1) attendance[index] = attendance[index].copyWith(checkOutAt: now);
    return updated;
  }

  // -------------------------------------------------------------- complaints

  Complaint complaintById(String id) {
    for (final complaint in complaints) {
      if (complaint.id == id) return complaint;
    }
    throw const NotFoundException('This complaint no longer exists.');
  }

  /// Simulates the society admin moving a complaint to its next status.
  Complaint advanceComplaint(String id) {
    final complaint = complaintById(id);
    final (next, remark) = switch (complaint.status) {
      ComplaintStatus.open => (ComplaintStatus.inProgress, 'Assigned to the maintenance team. A technician will visit today.'),
      ComplaintStatus.inProgress => (ComplaintStatus.resolved, 'The issue has been fixed. Please confirm everything works.'),
      ComplaintStatus.resolved => (ComplaintStatus.closed, 'Closed after resident confirmation.'),
      ComplaintStatus.closed => throw const ConflictException('This complaint is already closed.'),
    };
    final updated = complaint.copyWith(
      status: next,
      updatedAt: now,
      adminRemarks: remark,
      history: [...complaint.history, _event(_complaintTitle(next), actor: 'Society Office', description: remark, status: next)],
    );
    complaints[complaints.indexWhere((c) => c.id == id)] = updated;
    _notifyFlat(
      complaint.flat,
      type: NotificationType.complaintUpdate,
      title: 'Complaint ${complaint.ticketNumber} is ${_complaintTitle(next).toLowerCase()}',
      body: complaint.title,
      referenceId: complaint.id,
    );
    return updated;
  }

  static String _complaintTitle(ComplaintStatus status) => switch (status) {
        ComplaintStatus.open => 'Open',
        ComplaintStatus.inProgress => 'In progress',
        ComplaintStatus.resolved => 'Resolved',
        ComplaintStatus.closed => 'Closed',
      };

  // ----------------------------------------------------------------- notices

  bool isNoticeRead(String userId, String noticeId) => noticeReads[userId]?.contains(noticeId) ?? false;

  /// Notices addressed to everyone or to one of the resident's towers, with
  /// the per-user read flag applied, newest first.
  List<Notice> noticesVisibleTo(AppUser user) {
    final towers = (user.resident?.flats ?? const []).map((f) => 'Tower ${f.tower}').toSet();
    return notices
        .where((n) => n.audienceLabel == null || n.audienceLabel == 'All residents' || towers.contains(n.audienceLabel))
        .map((n) => n.copyWith(isRead: isNoticeRead(user.id, n.id)))
        .toList()
      ..sort((a, b) => b.publishedAt.compareTo(a.publishedAt));
  }

  void markNoticeRead(String userId, String noticeId) => noticeReads.putIfAbsent(userId, () => {}).add(noticeId);

  Notice addNotice(Notice notice) {
    notices.insert(0, notice);
    for (final account in accounts.where((a) => a.user.role == UserRole.resident)) {
      notify(
        account.user.id,
        type: NotificationType.announcement,
        title: notice.isImportant ? 'Important: ${notice.title}' : notice.title,
        body: notice.body.split('\n').first,
        referenceId: notice.id,
      );
    }
    return notice;
  }

  // ---------------------------------------------------------------- activity

  /// Builds the activity feed the backend would return.
  List<ActivityItem> buildActivity({
    required bool Function(FlatRef flat) includeFlat,
    bool includeComplaints = false,
    ActivityKind? kind,
  }) {
    final items = <ActivityItem>[];
    if (kind == null || kind == ActivityKind.visitor) {
      for (final v in visitors.where((v) => includeFlat(v.flat))) {
        final (title, at) = switch (v.status) {
          VisitorStatus.checkedOut => ('${v.name} left', v.exitAt ?? v.requestedAt),
          VisitorStatus.checkedIn => ('${v.name} entered', v.entryAt ?? v.requestedAt),
          VisitorStatus.approved => ('${v.name} was approved', v.decidedAt ?? v.requestedAt),
          VisitorStatus.rejected => ('${v.name} was rejected', v.decidedAt ?? v.requestedAt),
          VisitorStatus.preApproved => ('${v.name} was invited', v.requestedAt),
          VisitorStatus.pending => ('${v.name} is waiting at the gate', v.requestedAt),
          VisitorStatus.cancelled => ('${v.name}\'s visit was cancelled', v.requestedAt),
          VisitorStatus.expired => ('Invite for ${v.name} expired', v.validUntil ?? v.requestedAt),
        };
        items.add(ActivityItem(
          id: 'act_${v.id}',
          kind: ActivityKind.visitor,
          title: title,
          subtitle: '${visitorTypeLabel(v.typeCode)} · ${v.flat.label}',
          at: at,
          referenceId: v.id,
          status: enumToWire(v.status),
        ));
      }
    }
    if (kind == null || kind == ActivityKind.delivery) {
      for (final d in deliveries.where((d) => includeFlat(d.flat))) {
        final at = d.exitAt ?? d.entryAt ?? d.decidedAt ?? d.requestedAt;
        final title = switch (d.status) {
          DeliveryStatus.pending => '${d.company} delivery is waiting',
          DeliveryStatus.leftAtGate => '${d.company} parcel kept at the gate',
          DeliveryStatus.completed => '${d.company} delivery completed',
          DeliveryStatus.rejected => '${d.company} delivery was rejected',
          _ => '${d.company} delivery ${d.status == DeliveryStatus.entered ? 'is inside' : 'approved'}',
        };
        items.add(ActivityItem(
          id: 'act_${d.id}',
          kind: ActivityKind.delivery,
          title: title,
          subtitle: '${deliveryCategoryLabel(d.categoryCode)} · ${d.flat.label}',
          at: at,
          referenceId: d.id,
          status: enumToWire(d.status),
        ));
      }
    }
    if (kind == null || kind == ActivityKind.staff) {
      for (final record in attendance) {
        final member = staff.where((s) => s.id == record.staffId).firstOrNull;
        if (member == null || !member.assignedFlats.any(includeFlat)) continue;
        final out = record.checkOutAt;
        items.add(ActivityItem(
          id: 'act_${record.id}',
          kind: ActivityKind.staff,
          title: out == null ? '${record.staffName} checked in' : '${record.staffName} checked out',
          subtitle: staffCategoryLabel(record.categoryCode),
          at: out ?? record.checkInAt,
          referenceId: record.staffId,
          status: out == null ? 'INSIDE' : 'OUTSIDE',
        ));
      }
    }
    if (includeComplaints && (kind == null || kind == ActivityKind.complaint)) {
      for (final c in complaints.where((c) => includeFlat(c.flat))) {
        items.add(ActivityItem(
          id: 'act_${c.id}',
          kind: ActivityKind.complaint,
          title: c.status == ComplaintStatus.open ? 'Complaint raised: ${c.title}' : 'Complaint ${_complaintTitle(c.status).toLowerCase()}: ${c.title}',
          subtitle: c.ticketNumber,
          at: c.updatedAt,
          referenceId: c.id,
          status: enumToWire(c.status),
        ));
      }
    }
    items.sort((a, b) => b.at.compareTo(a.at));
    return items;
  }
}
