// DEVELOPMENT ONLY. Simulates events that would normally come from other
// people (a visitor at the gate, the society office updating a complaint...)
// so notification and approval flows can be tried on a single device.

import 'dart:math';

import '../core/errors/app_exception.dart';
import '../core/utils/json_reader.dart';
import '../features/complaints/domain/complaint.dart';
import '../features/deliveries/domain/delivery.dart';
import '../features/domestic_help/domain/domestic_staff.dart';
import '../features/notices/domain/notice.dart';
import '../features/visitors/domain/visitor.dart';
import '../shared/models/society_refs.dart';
import '../shared/models/timeline_event.dart';
import 'mock_backend.dart';

extension MockSimulator on MockBackend {
  static final _random = Random();

  static const _visitorNames = ['Rohan Kapoor', 'Sneha Joshi', 'Amit Verma', 'Neelam Shah', 'Karthik Rao', 'Fatima Khan'];
  static const _companies = [('FOOD', 'QuickBite'), ('GROCERY', 'FreshCart'), ('COURIER', 'ParcelGo'), ('ECOMMERCE', 'ShopKart')];

  /// A guard registers a visitor for [flat]; residents get an approval request.
  Visitor simulateVisitorAtGate(FlatRef flat) {
    final name = _visitorNames[_random.nextInt(_visitorNames.length)];
    final guardName = accounts.where((a) => a.user.guard?.gate == mainGate).firstOrNull?.user.displayName ?? 'Security';
    return addVisitor(Visitor(
      id: nextId('vis'),
      name: name,
      mobile: '98${10000000 + _random.nextInt(89999999)}',
      typeCode: 'GUEST',
      flat: flat,
      purpose: 'Personal visit',
      requestedAt: now,
      status: VisitorStatus.pending,
      gate: mainGate,
      createdBy: guardName,
      history: [
        TimelineEvent(title: 'Request created at ${mainGate.name}', at: now, actor: guardName, status: enumToWire(VisitorStatus.pending)),
      ],
    ));
  }

  /// A delivery arrives for [flat]. Food deliveries need approval.
  Delivery simulateDeliveryAtGate(FlatRef flat, {bool needsApproval = true}) {
    final (category, company) = needsApproval ? _companies.first : _companies[2 + _random.nextInt(2)];
    final requiresApproval = referenceData.deliveryCategories.firstWhere((c) => c.code == category).requiresApproval ?? true;
    return addDelivery(Delivery(
      id: nextId('dlv'),
      categoryCode: category,
      company: company,
      agentName: 'Agent ${_random.nextInt(90) + 10}',
      flat: flat,
      gate: mainGate,
      status: requiresApproval ? DeliveryStatus.pending : DeliveryStatus.approved,
      requestedAt: now,
      requiresApproval: requiresApproval,
      history: [
        TimelineEvent(title: 'Arrived at ${mainGate.name}', at: now, status: enumToWire(DeliveryStatus.pending)),
      ],
    ));
  }

  /// One of [flat]'s staff checks in at the gate.
  DomesticStaff simulateStaffArrival(FlatRef flat) {
    final member = staff.where((s) => !s.isInside && s.assignedFlats.contains(flat)).firstOrNull;
    if (member == null) throw const ConflictException('All of your staff are already inside.');
    return staffCheckIn(member.id, actor: 'Security', gate: mainGate);
  }

  /// The society office moves the most recent open complaint forward.
  Complaint simulateComplaintUpdate(FlatRef flat) {
    final complaint = complaints.where((c) => c.flat == flat && c.status != ComplaintStatus.closed).firstOrNull;
    if (complaint == null) throw const ConflictException('No open complaints to update. Raise one first.');
    return advanceComplaint(complaint.id);
  }

  /// The society office publishes a notice.
  Notice simulateNotice() {
    return addNotice(Notice(
      id: nextId('ntc'),
      title: 'Parking stickers renewal',
      body: 'Please collect the new parking stickers for 2027 from the security office by the end of this month. Old stickers will not be valid from 1 January.',
      categoryCode: 'GENERAL',
      publishedAt: now,
      postedBy: 'Society Office',
      isImportant: _random.nextBool(),
      audienceLabel: 'All residents',
    ));
  }

  /// A resident responds to the oldest pending request at [gate].
  Visitor simulateResidentResponse(GateRef gate, {bool approve = true}) {
    final pending = visitors.where((v) => v.status == VisitorStatus.pending && v.gate == gate).toList()
      ..sort((a, b) => a.requestedAt.compareTo(b.requestedAt));
    if (pending.isEmpty) throw const ConflictException('No visitors are waiting for approval at your gate.');
    final visitor = pending.first;
    return decideVisitor(visitor.id, approve: approve, actor: 'Resident of ${visitor.flat.label}', reason: approve ? null : 'Not expecting anyone');
  }
}
