// DEVELOPMENT ONLY. Demo data for the mock backend. All timestamps are
// relative to "now" so the app always looks alive.

import '../core/utils/formatters.dart';
import '../core/utils/json_reader.dart';
import '../features/auth/domain/app_user.dart';
import '../features/complaints/domain/complaint.dart';
import '../features/deliveries/domain/delivery.dart';
import '../features/domestic_help/domain/domestic_staff.dart';
import '../features/notices/domain/notice.dart';
import '../features/notifications/domain/app_notification.dart';
import '../features/visitors/domain/visitor.dart';
import '../shared/models/society_refs.dart';
import '../shared/models/timeline_event.dart';
import 'mock_backend.dart';

/// Demo accounts shown on the login screen in mock mode.
class DemoAccount {
  const DemoAccount({required this.mobile, required this.label, required this.description});

  final String mobile;
  final String label;
  final String description;
}

const demoAccounts = [
  DemoAccount(mobile: '9876543210', label: 'Resident', description: 'Aarav Mehta · Tower A, Flat 1204'),
  DemoAccount(mobile: '9876500001', label: 'Security guard', description: 'Ramesh Yadav · Main Gate'),
  DemoAccount(mobile: '9876500002', label: 'New resident', description: 'First login · shows profile setup'),
  DemoAccount(mobile: '9876500003', label: 'Guard (limited)', description: 'Suresh Patil · no staff attendance access'),
  DemoAccount(mobile: '9876500009', label: 'Inactive account', description: 'Shows how blocked accounts are handled'),
];

void seedMockData(MockBackend b) {
  final now = b.now;
  final today = DateTime(now.year, now.month, now.day);
  DateTime ago({int days = 0, int hours = 0, int minutes = 0}) =>
      now.subtract(Duration(days: days, hours: hours, minutes: minutes));
  DateTime on(int daysAgo, int hour, [int minute = 0]) =>
      today.subtract(Duration(days: daysAgo)).add(Duration(hours: hour, minutes: minute));
  TimelineEvent ev(String title, DateTime at, {String? actor, String? description, Enum? status}) => TimelineEvent(
        title: title,
        at: at,
        actor: actor,
        description: description,
        status: status == null ? null : enumToWire(status),
      );

  // ------------------------------------------------------------------ flats
  for (final tower in ['A', 'B', 'C']) {
    for (var floor = 1; floor <= 14; floor++) {
      for (var unit = 1; unit <= 4; unit++) {
        final number = '${floor * 100 + unit}';
        b.flats.add(FlatRef(id: 'flat_${tower}_$number', tower: tower, number: number));
      }
    }
  }
  FlatRef flat(String tower, String number) => b.flats.firstWhere((f) => f.tower == tower && f.number == number);

  final a1204 = flat('A', '1204');
  final b402 = flat('B', '402');
  final b703 = flat('B', '703');
  final b904 = flat('B', '904');
  final c1101 = flat('C', '1101');
  final c201 = flat('C', '201');
  final c302 = flat('C', '302');
  final a603 = flat('A', '603');

  // --------------------------------------------------------------- accounts
  const guardName = 'Ramesh Yadav';
  b.accounts.addAll([
    MockAccount(AppUser(
      id: 'usr_res_aarav',
      name: 'Aarav Mehta',
      mobile: '9876543210',
      email: 'aarav.mehta@example.com',
      role: UserRole.resident,
      resident: ResidentProfile(
        society: b.society,
        flats: [a1204],
        primaryFlat: a1204,
        occupancy: OccupancyType.owner,
        familyMembers: const [
          FamilyMember(id: 'fm_1', name: 'Priya Mehta', relation: 'Spouse', mobile: '9876543211'),
          FamilyMember(id: 'fm_2', name: 'Kabir Mehta', relation: 'Son'),
          FamilyMember(id: 'fm_3', name: 'Lata Mehta', relation: 'Mother', mobile: '9876543212'),
        ],
      ),
    )),
    MockAccount(AppUser(
      id: 'usr_grd_ramesh',
      name: guardName,
      mobile: '9876500001',
      role: UserRole.guard,
      guard: GuardProfile(
        society: b.society,
        gate: b.mainGate,
        isOnDuty: true,
        shiftLabel: 'Day shift · 8:00 AM – 8:00 PM',
        permissions: GuardPermission.values.toSet(),
      ),
    )),
    MockAccount(AppUser(
      id: 'usr_res_new',
      name: '',
      mobile: '9876500002',
      role: UserRole.resident,
      isProfileComplete: false,
      resident: ResidentProfile(
        society: b.society,
        flats: [b703],
        primaryFlat: b703,
        occupancy: OccupancyType.tenant,
      ),
    )),
    MockAccount(AppUser(
      id: 'usr_grd_suresh',
      name: 'Suresh Patil',
      mobile: '9876500003',
      role: UserRole.guard,
      guard: GuardProfile(
        society: b.society,
        gate: b.serviceGate,
        isOnDuty: false,
        shiftLabel: 'Night shift · 8:00 PM – 8:00 AM',
        permissions: const {GuardPermission.visitorEntry, GuardPermission.deliveryEntry},
      ),
    )),
    MockAccount(AppUser(
      id: 'usr_res_inactive',
      name: 'Vikas Rao',
      mobile: '9876500009',
      role: UserRole.resident,
      isActive: false,
      resident: ResidentProfile(
        society: b.society,
        flats: [c302],
        primaryFlat: c302,
        occupancy: OccupancyType.tenant,
      ),
    )),
  ]);

  // --------------------------------------------------------------- visitors
  Visitor visitor({
    required String id,
    required String name,
    required String mobile,
    required String type,
    required FlatRef flat,
    required String purpose,
    required DateTime requestedAt,
    required VisitorStatus status,
    GateRef? gate,
    DateTime? decidedAt,
    String? decidedBy,
    String? reason,
    DateTime? entryAt,
    DateTime? exitAt,
    String? vehicle,
    String? createdBy,
    String? passCode,
    DateTime? validFrom,
    DateTime? validUntil,
    int guests = 1,
  }) {
    final isInvite = passCode != null;
    final history = <TimelineEvent>[
      isInvite
          ? ev('Invite created', requestedAt, actor: createdBy, status: VisitorStatus.preApproved)
          : ev('Request created at ${(gate ?? b.mainGate).name}', requestedAt, actor: createdBy ?? guardName, status: VisitorStatus.pending),
      if (decidedAt != null)
        ev(status == VisitorStatus.rejected ? 'Rejected by resident' : 'Approved by resident', decidedAt,
            actor: decidedBy, description: reason, status: status == VisitorStatus.rejected ? VisitorStatus.rejected : VisitorStatus.approved),
      if (entryAt != null) ev('Entered the premises', entryAt, actor: guardName, status: VisitorStatus.checkedIn),
      if (exitAt != null) ev('Exited the premises', exitAt, actor: guardName, status: VisitorStatus.checkedOut),
      if (status == VisitorStatus.cancelled) ev('Cancelled', requestedAt.add(const Duration(minutes: 5)), actor: createdBy, status: VisitorStatus.cancelled),
    ];
    return Visitor(
      id: id,
      name: name,
      mobile: mobile,
      typeCode: type,
      flat: flat,
      purpose: purpose,
      requestedAt: requestedAt,
      status: status,
      gate: gate ?? (isInvite ? null : b.mainGate),
      decidedAt: decidedAt,
      decidedBy: decidedBy,
      rejectionReason: reason,
      entryAt: entryAt,
      exitAt: exitAt,
      vehicleNumber: vehicle,
      createdBy: createdBy ?? (isInvite ? null : guardName),
      passCode: passCode,
      validFrom: validFrom,
      validUntil: validUntil,
      guestCount: guests,
      history: history,
    );
  }

  b.visitors.addAll([
    // Demo resident (A-1204)
    visitor(id: 'vis_1001', name: 'Vikram Iyer', mobile: '9822011122', type: 'GUEST', flat: a1204, purpose: 'Family visit', requestedAt: ago(minutes: 4), status: VisitorStatus.pending),
    visitor(id: 'vis_1002', name: 'Manoj Pillai', mobile: '9811122233', type: 'SERVICE', flat: a1204, purpose: 'AC servicing · CoolAir Services', requestedAt: ago(minutes: 12), status: VisitorStatus.pending, vehicle: 'MH12 KD 4521'),
    visitor(id: 'vis_1003', name: 'Ananya Rao', mobile: '9890011223', type: 'GUEST', flat: a1204, purpose: 'Dinner', requestedAt: ago(hours: 2), status: VisitorStatus.preApproved, createdBy: 'Aarav Mehta', passCode: '482913', validFrom: today, validUntil: today.add(const Duration(hours: 23, minutes: 59)), guests: 2),
    visitor(id: 'vis_1004', name: 'Deepak Nair', mobile: '9765432109', type: 'SERVICE', flat: a1204, purpose: 'Plumbing repair', requestedAt: ago(minutes: 50), status: VisitorStatus.checkedIn, decidedAt: ago(minutes: 48), decidedBy: 'Aarav Mehta', entryAt: ago(minutes: 45)),
    visitor(id: 'vis_1005', name: 'Sneha Kulkarni', mobile: '9850012345', type: 'GUEST', flat: a1204, purpose: 'Personal visit', requestedAt: on(1, 18, 2), status: VisitorStatus.checkedOut, decidedAt: on(1, 18, 4), decidedBy: 'Priya Mehta', entryAt: on(1, 18, 6), exitAt: on(1, 21, 15)),
    visitor(id: 'vis_1006', name: 'Rahul Verma', mobile: '9811987654', type: 'OTHER', flat: a1204, purpose: 'Product demo', requestedAt: on(2, 11, 20), status: VisitorStatus.rejected, decidedAt: on(2, 11, 22), decidedBy: 'Aarav Mehta', reason: 'Not expecting anyone'),
    visitor(id: 'vis_1007', name: 'Arjun Singh', mobile: '9900112233', type: 'CAB', flat: a1204, purpose: 'Airport pickup', requestedAt: on(3, 5, 40), status: VisitorStatus.checkedOut, decidedAt: on(3, 5, 41), decidedBy: 'Aarav Mehta', entryAt: on(3, 5, 42), exitAt: on(3, 5, 55), vehicle: 'MH14 GT 9087'),
    visitor(id: 'vis_1008', name: 'Pooja Shah', mobile: '9822334455', type: 'GUEST', flat: a1204, purpose: 'Birthday party', requestedAt: on(5, 9), status: VisitorStatus.expired, createdBy: 'Aarav Mehta', passCode: '650274', validFrom: on(5, 9), validUntil: on(4, 23, 59)),
    visitor(id: 'vis_1009', name: 'Harish Bhat', mobile: '9765001122', type: 'SERVICE', flat: a1204, purpose: 'Internet installation', requestedAt: on(6, 14), status: VisitorStatus.cancelled, createdBy: guardName),

    // Other flats at the main gate (guard view)
    visitor(id: 'vis_2001', name: 'Farhan Sheikh', mobile: '9833445566', type: 'GUEST', flat: b402, purpose: 'Meeting', requestedAt: ago(minutes: 2), status: VisitorStatus.pending),
    visitor(id: 'vis_2002', name: 'Kavya Menon', mobile: '9844556677', type: 'GUEST', flat: c1101, purpose: 'Personal visit', requestedAt: ago(minutes: 9), status: VisitorStatus.approved, decidedAt: ago(minutes: 3), decidedBy: 'Resident of C-1101'),
    visitor(id: 'vis_2003', name: 'Rohan Desai', mobile: '9855667788', type: 'FAMILY', flat: b904, purpose: 'Family visit', requestedAt: ago(hours: 1, minutes: 10), status: VisitorStatus.checkedIn, decidedAt: ago(hours: 1, minutes: 8), decidedBy: 'Resident of B-904', entryAt: ago(hours: 1, minutes: 5)),
    visitor(id: 'vis_2004', name: 'Nikhil Joshi', mobile: '9866778899', type: 'SERVICE', flat: c201, purpose: 'Electrician', requestedAt: ago(minutes: 25), status: VisitorStatus.checkedIn, decidedAt: ago(minutes: 23), decidedBy: 'Resident of C-201', entryAt: ago(minutes: 20)),
    visitor(id: 'vis_2005', name: 'Meera Pillai', mobile: '9877889900', type: 'GUEST', flat: c1101, purpose: 'Lunch', requestedAt: ago(hours: 5), status: VisitorStatus.preApproved, createdBy: 'Resident of C-1101', passCode: '731846', validFrom: today, validUntil: today.add(const Duration(hours: 23, minutes: 59))),
    visitor(id: 'vis_2006', name: 'Suraj Patel', mobile: '9888990011', type: 'CAB', flat: a603, purpose: 'Cab pickup', requestedAt: ago(hours: 2), status: VisitorStatus.checkedOut, decidedAt: ago(hours: 2), decidedBy: 'Resident of A-603', entryAt: ago(hours: 1, minutes: 58), exitAt: ago(hours: 1, minutes: 50), vehicle: 'MH12 PQ 1188'),
    visitor(id: 'vis_2007', name: 'Anil Gupta', mobile: '9899001122', type: 'OTHER', flat: b402, purpose: 'Sales visit', requestedAt: ago(hours: 3), status: VisitorStatus.rejected, decidedAt: ago(hours: 3), decidedBy: 'Resident of B-402', reason: 'Not interested'),
  ]);

  // Older history so lists paginate.
  const names = [
    'Kiran Rao', 'Tanvi Joshi', 'Sameer Kulkarni', 'Neha Bansal', 'Aditya Kapoor', 'Ritu Malhotra',
    'Varun Chawla', 'Isha Agarwal', 'Gaurav Saxena', 'Divya Nair', 'Karan Bhatia', 'Shreya Ghosh',
    'Mohit Arora', 'Anjali Das', 'Prakash Reddy', 'Nisha Pandey', 'Rajiv Menon', 'Sunil Thakur',
  ];
  const types = ['GUEST', 'SERVICE', 'CAB', 'FAMILY', 'GUEST', 'SERVICE'];
  const purposes = ['Personal visit', 'Repair / service', 'Cab pickup', 'Family visit', 'Meeting', 'Appliance repair'];
  for (var i = 0; i < names.length; i++) {
    final dayOffset = 4 + i;
    final entry = on(dayOffset, 10 + (i % 8), (i * 7) % 60);
    b.visitors.add(visitor(
      id: 'vis_h${3000 + i}',
      name: names[i],
      mobile: '98${(70000000 + i * 1371).toString().padLeft(8, '0')}',
      type: types[i % types.length],
      flat: i.isEven ? a1204 : [b402, c1101, b904, c201][i % 4],
      purpose: purposes[i % purposes.length],
      requestedAt: entry.subtract(const Duration(minutes: 3)),
      status: VisitorStatus.checkedOut,
      decidedAt: entry.subtract(const Duration(minutes: 2)),
      decidedBy: i.isEven ? 'Aarav Mehta' : 'Resident',
      entryAt: entry,
      exitAt: entry.add(Duration(minutes: 25 + i * 9)),
    ));
  }

  // ------------------------------------------------------------- deliveries
  Delivery delivery({
    required String id,
    required String category,
    required String company,
    required String agent,
    required FlatRef flat,
    required DeliveryStatus status,
    required DateTime requestedAt,
    String? mobile,
    DateTime? decidedAt,
    DateTime? entryAt,
    DateTime? exitAt,
    int packages = 1,
    String? notes,
  }) {
    final requiresApproval = b.referenceData.deliveryCategories.firstWhere((c) => c.code == category).requiresApproval ?? true;
    return Delivery(
      id: id,
      categoryCode: category,
      company: company,
      agentName: agent,
      agentMobile: mobile,
      flat: flat,
      gate: b.mainGate,
      status: status,
      requestedAt: requestedAt,
      requiresApproval: requiresApproval,
      decidedAt: decidedAt,
      entryAt: entryAt,
      exitAt: exitAt,
      packageCount: packages,
      notes: notes,
      history: [
        ev('Arrived at Main Gate', requestedAt, actor: guardName, status: requiresApproval ? DeliveryStatus.pending : DeliveryStatus.approved),
        if (decidedAt != null)
          ev(
            switch (status) {
              DeliveryStatus.rejected => 'Rejected by resident',
              DeliveryStatus.leftAtGate => 'Resident asked to leave it at the gate',
              _ => 'Approved by resident',
            },
            decidedAt,
            actor: 'Resident',
            status: status == DeliveryStatus.rejected || status == DeliveryStatus.leftAtGate ? status : DeliveryStatus.approved,
          ),
        if (entryAt != null) ev('Agent entered', entryAt, actor: guardName, status: DeliveryStatus.entered),
        if (exitAt != null) ev('Agent exited', exitAt, actor: guardName, status: DeliveryStatus.completed),
      ],
    );
  }

  b.deliveries.addAll([
    delivery(id: 'dlv_1001', category: 'FOOD', company: 'QuickBite', agent: 'Arjun', mobile: '9000011111', flat: a1204, status: DeliveryStatus.pending, requestedAt: ago(minutes: 2)),
    delivery(id: 'dlv_1002', category: 'GROCERY', company: 'FreshCart', agent: 'Salim', mobile: '9000022222', flat: a1204, status: DeliveryStatus.leftAtGate, requestedAt: on(0, 8, 40), decidedAt: on(0, 8, 42), packages: 2, notes: 'Two bags kept at the security desk'),
    delivery(id: 'dlv_1003', category: 'COURIER', company: 'ParcelGo', agent: 'Vinod', flat: a1204, status: DeliveryStatus.completed, requestedAt: on(1, 15, 10), entryAt: on(1, 15, 12), exitAt: on(1, 15, 20)),
    delivery(id: 'dlv_1004', category: 'ECOMMERCE', company: 'ShopKart', agent: 'Ravi', flat: a1204, status: DeliveryStatus.completed, requestedAt: on(2, 12, 30), entryAt: on(2, 12, 31), exitAt: on(2, 12, 40), packages: 3),
    delivery(id: 'dlv_1005', category: 'FOOD', company: 'QuickBite', agent: 'Imtiaz', flat: a1204, status: DeliveryStatus.rejected, requestedAt: on(3, 21, 5), decidedAt: on(3, 21, 6)),
    delivery(id: 'dlv_2001', category: 'FOOD', company: 'DailyBasket', agent: 'Sunny', mobile: '9000033333', flat: b402, status: DeliveryStatus.pending, requestedAt: ago(minutes: 1)),
    delivery(id: 'dlv_2002', category: 'ECOMMERCE', company: 'ShopKart', agent: 'Ravi', flat: c1101, status: DeliveryStatus.entered, requestedAt: ago(minutes: 11), entryAt: ago(minutes: 10)),
    delivery(id: 'dlv_2003', category: 'GROCERY', company: 'FreshCart', agent: 'Salim', flat: b904, status: DeliveryStatus.approved, requestedAt: ago(minutes: 6), decidedAt: ago(minutes: 4)),
    delivery(id: 'dlv_2004', category: 'COURIER', company: 'ParcelGo', agent: 'Vinod', flat: c201, status: DeliveryStatus.completed, requestedAt: ago(hours: 2), entryAt: ago(hours: 2), exitAt: ago(hours: 1, minutes: 50)),
  ]);

  // ------------------------------------------------------------------ staff
  b.staff.addAll([
    DomesticStaff(id: 'stf_1', name: 'Sunita Devi', mobile: '9123456780', categoryCode: 'MAID', assignedFlats: [a1204, b402], isInside: true, lastCheckInAt: on(0, 8, 5), lastCheckOutAt: on(1, 11, 30), workingSince: DateTime(2023, 4, 1), passNumber: 'GR-S-1021'),
    DomesticStaff(id: 'stf_2', name: 'Rajesh Kumar', mobile: '9123456781', categoryCode: 'DRIVER', assignedFlats: [a1204], isInside: false, lastCheckInAt: on(1, 8, 30), lastCheckOutAt: on(1, 20, 10), workingSince: DateTime(2022, 11, 15), passNumber: 'GR-S-1034'),
    DomesticStaff(id: 'stf_3', name: 'Meena Bai', mobile: '9123456782', categoryCode: 'COOK', assignedFlats: [a1204, c1101], isInside: false, lastCheckInAt: on(0, 7), lastCheckOutAt: on(0, 9, 15), workingSince: DateTime(2024, 1, 10), passNumber: 'GR-S-1102'),
    DomesticStaff(id: 'stf_4', name: 'Kamla Shinde', mobile: '9123456783', categoryCode: 'CLEANER', assignedFlats: [b904, c201], isInside: true, lastCheckInAt: on(0, 9, 30), workingSince: DateTime(2021, 6, 1), passNumber: 'GR-S-0987'),
    DomesticStaff(id: 'stf_5', name: 'Ganesh Pawar', mobile: '9123456784', categoryCode: 'DRIVER', assignedFlats: [c1101], isInside: false, lastCheckInAt: on(1, 9), lastCheckOutAt: on(1, 19), workingSince: DateTime(2023, 9, 20), passNumber: 'GR-S-1066'),
    DomesticStaff(id: 'stf_6', name: 'Lakshmi Iyer', mobile: '9123456785', categoryCode: 'MAID', assignedFlats: [b703], isInside: false, lastCheckInAt: on(1, 10), lastCheckOutAt: on(1, 12), workingSince: DateTime(2025, 2, 1), passNumber: 'GR-S-1150'),
    DomesticStaff(id: 'stf_7', name: 'Bablu Yadav', mobile: '9123456786', categoryCode: 'OTHER', assignedFlats: [a603, b402], isInside: false, lastCheckInAt: on(2, 16), lastCheckOutAt: on(2, 17), workingSince: DateTime(2024, 7, 5), passNumber: 'GR-S-1120'),
  ]);

  final shifts = <String, (int, int, int, int)>{
    'stf_1': (8, 5, 11, 30),
    'stf_2': (8, 30, 20, 10),
    'stf_3': (7, 0, 9, 15),
    'stf_4': (9, 30, 13, 0),
    'stf_5': (9, 0, 19, 0),
  };
  for (final member in b.staff) {
    final shift = shifts[member.id];
    if (shift == null) continue;
    for (var day = 0; day <= 12; day++) {
      if (day % 7 == 6) continue; // weekly off
      final checkIn = on(day, shift.$1, shift.$2);
      if (checkIn.isAfter(now)) continue;
      final checkOut = on(day, shift.$3, shift.$4);
      final open = day == 0 && member.isInside;
      if (day == 0 && !member.isInside && member.lastCheckOutAt != null && !Formatters.isSameDay(member.lastCheckOutAt!, now)) continue;
      b.attendance.add(AttendanceRecord(
        id: 'att_${member.id}_$day',
        staffId: member.id,
        staffName: member.name,
        categoryCode: member.categoryCode,
        checkInAt: checkIn,
        checkOutAt: open || checkOut.isAfter(now) ? null : checkOut,
        gate: b.mainGate,
        recordedBy: guardName,
      ));
    }
  }
  b.attendance.sort((x, y) => y.checkInAt.compareTo(x.checkInAt));

  // ------------------------------------------------------------- complaints
  b.complaints.addAll([
    Complaint(
      id: 'cmp_1001',
      ticketNumber: 'CMP-1042',
      categoryCode: 'LIFT',
      title: 'Lift in Tower A making a grinding noise',
      description: 'The left lift in Tower A has been making a loud grinding noise between floors 8 and 12 since this morning. It also stops with a jerk.',
      createdAt: ago(hours: 5),
      updatedAt: ago(hours: 5),
      status: ComplaintStatus.open,
      flat: a1204,
      history: [ev('Complaint raised', ago(hours: 5), actor: 'Aarav Mehta', status: ComplaintStatus.open)],
    ),
    Complaint(
      id: 'cmp_1002',
      ticketNumber: 'CMP-1037',
      categoryCode: 'PLUMBING',
      title: 'Water leakage in bathroom ceiling',
      description: 'Water is dripping from the ceiling of the master bathroom, probably from the flat above. The false ceiling panel is getting damaged.',
      createdAt: ago(days: 2, hours: 3),
      updatedAt: ago(days: 1, hours: 2),
      status: ComplaintStatus.inProgress,
      flat: a1204,
      adminRemarks: 'Plumber scheduled for tomorrow at 11 AM. Flat 1304 has been informed.',
      history: [
        ev('Complaint raised', ago(days: 2, hours: 3), actor: 'Aarav Mehta', status: ComplaintStatus.open),
        ev('In progress', ago(days: 1, hours: 2), actor: 'Society Office', description: 'Plumber scheduled for tomorrow at 11 AM. Flat 1304 has been informed.', status: ComplaintStatus.inProgress),
      ],
    ),
    Complaint(
      id: 'cmp_1003',
      ticketNumber: 'CMP-1021',
      categoryCode: 'ELECTRICAL',
      title: 'Street light near Gate 2 not working',
      description: 'The street light next to the service gate has been off for three nights. The path is very dark.',
      createdAt: ago(days: 8),
      updatedAt: ago(days: 6),
      status: ComplaintStatus.resolved,
      flat: a1204,
      adminRemarks: 'Replaced the LED fixture and the timer switch.',
      history: [
        ev('Complaint raised', ago(days: 8), actor: 'Aarav Mehta', status: ComplaintStatus.open),
        ev('In progress', ago(days: 7), actor: 'Society Office', description: 'Electrician assigned.', status: ComplaintStatus.inProgress),
        ev('Resolved', ago(days: 6), actor: 'Society Office', description: 'Replaced the LED fixture and the timer switch.', status: ComplaintStatus.resolved),
      ],
    ),
    Complaint(
      id: 'cmp_1004',
      ticketNumber: 'CMP-0998',
      categoryCode: 'AMENITIES',
      title: 'Gym treadmill belt slipping',
      description: 'The second treadmill in the gym slips at speeds above 8 km/h.',
      createdAt: ago(days: 18),
      updatedAt: ago(days: 15),
      status: ComplaintStatus.closed,
      flat: a1204,
      adminRemarks: 'Belt replaced by the vendor. Closed after confirmation.',
      history: [
        ev('Complaint raised', ago(days: 18), actor: 'Aarav Mehta', status: ComplaintStatus.open),
        ev('In progress', ago(days: 17), actor: 'Society Office', status: ComplaintStatus.inProgress),
        ev('Resolved', ago(days: 16), actor: 'Society Office', description: 'Belt replaced by the vendor.', status: ComplaintStatus.resolved),
        ev('Closed', ago(days: 15), actor: 'Society Office', status: ComplaintStatus.closed),
      ],
    ),
  ]);

  // ---------------------------------------------------------------- notices
  b.notices.addAll([
    Notice(
      id: 'ntc_1001',
      title: 'Water supply interruption on Saturday',
      body: 'Dear residents,\n\nDue to cleaning of the overhead water tanks, water supply will be interrupted on Saturday from 10:00 AM to 4:00 PM in all towers.\n\nPlease store sufficient water in advance. We regret the inconvenience.\n\n— Managing Committee',
      categoryCode: 'MAINTENANCE',
      publishedAt: ago(days: 1, hours: 2),
      postedBy: 'Society Office',
      isImportant: true,
      audienceLabel: 'All residents',
    ),
    Notice(
      id: 'ntc_1002',
      title: 'Tower A lift maintenance on Thursday',
      body: 'The left lift in Tower A will be under scheduled maintenance on Thursday between 2:00 PM and 5:00 PM. Please use the right lift during this time.',
      categoryCode: 'MAINTENANCE',
      publishedAt: ago(days: 2),
      postedBy: 'Facility Manager',
      audienceLabel: 'Tower A',
    ),
    Notice(
      id: 'ntc_1003',
      title: 'Diwali celebration at the clubhouse',
      body: 'Join us for the Diwali get-together this Sunday from 6:30 PM at the clubhouse lawn. Rangoli competition for kids at 5:00 PM, followed by dinner.\n\nPlease register your family at the society office by Friday.',
      categoryCode: 'EVENT',
      publishedAt: ago(days: 3),
      postedBy: 'Cultural Committee',
      audienceLabel: 'All residents',
      attachments: const [
        NoticeAttachment(name: 'Event schedule.pdf', url: 'https://example.com/safegate/diwali-schedule.pdf', sizeLabel: '240 KB'),
      ],
    ),
    Notice(
      id: 'ntc_1004',
      title: 'Fire safety drill on 10 November',
      body: 'A mandatory fire safety drill will be conducted on 10 November at 11:00 AM. When the alarm sounds, please use the staircase and assemble at the main lawn.',
      categoryCode: 'SAFETY',
      publishedAt: ago(days: 4),
      postedBy: 'Security Office',
      audienceLabel: 'All residents',
    ),
    Notice(
      id: 'ntc_1005',
      title: 'Revised maintenance charges for FY 2026-27',
      body: 'The General Body has approved revised maintenance charges effective 1 December. The detailed breakup per flat type is attached.\n\nPayments can be made through the society office.',
      categoryCode: 'FINANCE',
      publishedAt: ago(days: 6),
      postedBy: 'Treasurer',
      isImportant: true,
      audienceLabel: 'All residents',
      attachments: const [
        NoticeAttachment(name: 'Maintenance charges 2026-27.pdf', url: 'https://example.com/safegate/maintenance-2026.pdf', sizeLabel: '180 KB'),
        NoticeAttachment(name: 'AGM minutes.pdf', url: 'https://example.com/safegate/agm-minutes.pdf', sizeLabel: '1.2 MB'),
      ],
    ),
    Notice(
      id: 'ntc_1006',
      title: 'Swimming pool closed for cleaning',
      body: 'The swimming pool will remain closed for deep cleaning and water treatment until Wednesday.',
      categoryCode: 'GENERAL',
      publishedAt: ago(days: 9),
      postedBy: 'Facility Manager',
      audienceLabel: 'All residents',
    ),
  ]);
  b.noticeReads['usr_res_aarav'] = {'ntc_1004', 'ntc_1005', 'ntc_1006'};

  // ---------------------------------------------------------- notifications
  AppNotification n(String id, NotificationType type, String title, String body, DateTime at, {bool read = false, String? ref}) =>
      AppNotification(id: id, type: type, title: title, body: body, createdAt: at, isRead: read, referenceId: ref);

  b.notifications['usr_res_aarav'] = [
    n('ntf_1', NotificationType.deliveryArrival, 'Food delivery from QuickBite needs approval', 'Arjun is at the Main Gate.', ago(minutes: 2), ref: 'dlv_1001'),
    n('ntf_2', NotificationType.visitorApprovalRequest, 'Vikram Iyer is at the Main Gate', 'Guest · Family visit. Tap to approve or reject.', ago(minutes: 4), ref: 'vis_1001'),
    n('ntf_3', NotificationType.visitorApprovalRequest, 'Manoj Pillai is at the Main Gate', 'Service · AC servicing. Tap to approve or reject.', ago(minutes: 12), ref: 'vis_1002'),
    n('ntf_4', NotificationType.domesticHelpArrival, 'Sunita Devi has arrived', 'Maid checked in at Main Gate.', on(0, 8, 5), read: true, ref: 'stf_1'),
    n('ntf_5', NotificationType.announcement, 'Important: Water supply interruption on Saturday', 'Dear residents,', ago(days: 1, hours: 2), ref: 'ntc_1001'),
    n('ntf_6', NotificationType.complaintUpdate, 'Complaint CMP-1037 is in progress', 'Water leakage in bathroom ceiling', ago(days: 1, hours: 2), read: true, ref: 'cmp_1002'),
  ];
  b.notifications['usr_grd_ramesh'] = [
    n('ntf_g1', NotificationType.visitorApproved, 'Kavya Menon approved', 'C-1101 approved entry. You can let them in.', ago(minutes: 3), ref: 'vis_2002'),
    n('ntf_g2', NotificationType.deliveryArrival, 'FreshCart delivery for B-904', 'Approved. The agent can go up.', ago(minutes: 4), ref: 'dlv_2003'),
    n('ntf_g3', NotificationType.visitorRejected, 'Anil Gupta rejected', 'B-402 declined this visitor. Do not allow entry.', ago(hours: 3), read: true, ref: 'vis_2007'),
  ];
}
