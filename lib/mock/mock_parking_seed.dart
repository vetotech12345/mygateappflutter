// DEVELOPMENT ONLY. Parking demo data. All times are relative to "now" so the
// demo always has vehicles inside, an overstay, an expiring permit and a
// visitor booking due shortly.

import '../features/parking/domain/parking_common.dart';
import '../features/parking/domain/parking_models.dart';
import '../features/vehicles/domain/vehicle.dart';
import '../features/vehicles/domain/vehicle_number.dart';
import '../features/vehicles/domain/vehicle_type.dart';
import '../shared/models/society_refs.dart';
import 'mock_backend.dart';
import 'mock_parking_state.dart';
import 'mock_society_seed.dart';

const _car = {VehicleType.car};
const _twoWheeler = {VehicleType.bike, VehicleType.scooter};

void seedParkingData(MockBackend b) {
  _seedGreenwood(b);
  _seedLakeview(b);
}

/// Adds an area and its slots (`ps_<area>_<number>`).
ParkingArea _area(
  MockParkingSociety p, {
  required String id,
  required String code,
  required String name,
  required String level,
  required ParkingUsage usage,
  required Map<String, Set<VehicleType>> slots,
  bool reserved = false,
  String? notes,
  Set<String> blocked = const {},
}) {
  final types = slots.values.expand((t) => t).toSet();
  final area = ParkingArea(
    id: id,
    code: code,
    name: name,
    level: level,
    usage: usage,
    vehicleTypes: types,
    totalSlots: slots.length,
    availableSlots: slots.length,
    isReserved: reserved,
    notes: notes,
  );
  p.areas.add(area);
  for (final entry in slots.entries) {
    p.slots.add(ParkingSlot(
      id: 'ps_${id}_${entry.key}',
      number: entry.key,
      area: area.toRef(),
      usage: usage,
      status: blocked.contains(entry.key) ? ParkingSlotStatus.blocked : ParkingSlotStatus.available,
      vehicleTypes: entry.value,
    ));
  }
  return area;
}

Map<String, Set<VehicleType>> _numbered(String prefix, int from, int to, Set<VehicleType> types, {int pad = 2}) => {
      for (var i = from; i <= to; i++) '$prefix${i.toString().padLeft(pad, '0')}': types,
    };

void _seedGreenwood(MockBackend b) {
  final now = b.now;
  final today = DateTime(now.year, now.month, now.day);
  DateTime ago({int days = 0, int hours = 0, int minutes = 0}) =>
      now.subtract(Duration(days: days, hours: hours, minutes: minutes));
  DateTime ahead({int days = 0, int hours = 0, int minutes = 0}) =>
      now.add(Duration(days: days, hours: hours, minutes: minutes));
  DateTime on(int daysAgo, int hour, [int minute = 0]) =>
      today.subtract(Duration(days: daysAgo)).add(Duration(hours: hour, minutes: minute));
  FlatRef flat(String tower, String number) => b.flats.firstWhere((f) => f.tower == tower && f.number == number);

  final p = MockParkingSociety(
    society: b.society,
    codePrefix: 'GW',
    policy: const ParkingConfig(
      areas: [],
      rules: [
        'Park only in your allotted slot. A second car needs a permit for the open common parking.',
        'Visitor vehicles need a resident-approved booking or gate approval. The first 2 hours are free.',
        'Visitor vehicles staying beyond the booked time pay the visitor hourly rate at the gate.',
        'Keep the emergency lane (E-01, E-02) clear at all times.',
        'Society, staff and service bays are only for vehicles with a valid permit.',
        'Speed limit inside the premises is 10 km/h. No honking after 10 PM.',
      ],
      visitorParkingEnabled: true,
      paidParkingEnabled: true,
      onlinePaymentEnabled: false,
      visitorParkingAutoApprove: true,
      maxVisitorParkingHours: 12,
      maxVehiclesPerFlat: 6,
      maxTemporaryPermitDays: 30,
    ),
  );
  b.parking.societies[b.society.id] = p;

  // ------------------------------------------------------------------ areas
  final basement = _area(p,
      id: 'pa_gw_b1', code: 'B1', name: 'Basement 1', level: 'B1', usage: ParkingUsage.resident,
      slots: _numbered('B1-', 1, 24, _car, pad: 3), blocked: {'B1-024'},
      notes: 'Allotted resident car parking. B1-024 closed for pillar repair.');
  _area(p,
      id: 'pa_gw_tw', code: 'TW', name: 'Two-wheeler bay', level: 'B1', usage: ParkingUsage.resident,
      slots: _numbered('TW-', 1, 16, _twoWheeler), notes: 'Allotted resident two-wheeler parking');
  _area(p,
      id: 'pa_gw_vis', code: 'V', name: 'Visitor parking', level: 'Ground', usage: ParkingUsage.visitor,
      slots: {..._numbered('V-', 1, 6, _car), ..._numbered('V-', 7, 10, _twoWheeler)},
      notes: 'Bookable by residents for their visitors');
  _area(p,
      id: 'pa_gw_paid', code: 'P', name: 'Podium paid parking', level: 'P1', usage: ParkingUsage.paid,
      slots: {..._numbered('P-', 1, 8, _car), ..._numbered('P-', 9, 10, _twoWheeler)},
      notes: 'Hourly, daily and monthly paid parking');
  final open = _area(p,
      id: 'pa_gw_open', code: 'C', name: 'Open common parking', level: 'Ground', usage: ParkingUsage.common,
      slots: _numbered('C-', 1, 6, _car), notes: 'Authorised common use with a temporary permit');
  _area(p,
      id: 'pa_gw_soc', code: 'S', name: 'Society vehicles bay', level: 'Ground', usage: ParkingUsage.society,
      slots: _numbered('S-', 1, 3, {VehicleType.car, VehicleType.other}), reserved: true,
      notes: 'Society-owned vehicles only');
  final staffArea = _area(p,
      id: 'pa_gw_staff', code: 'M', name: 'Management staff', level: 'Ground', usage: ParkingUsage.staff,
      slots: _numbered('M-', 1, 4, {VehicleType.car, VehicleType.bike, VehicleType.scooter}),
      notes: 'Society office and facility staff');
  final serviceArea = _area(p,
      id: 'pa_gw_svc', code: 'SV', name: 'Service & maintenance', level: 'Ground', usage: ParkingUsage.service,
      slots: _numbered('SV-', 1, 3, {VehicleType.car, VehicleType.other}),
      notes: 'Contractor and maintenance vehicles with a service permit');
  final emergencyArea = _area(p,
      id: 'pa_gw_emg', code: 'E', name: 'Emergency lane', level: 'Ground', usage: ParkingUsage.emergency,
      slots: _numbered('E-', 1, 2, {VehicleType.car, VehicleType.other}), reserved: true,
      notes: 'Keep clear: ambulance and fire tender only');

  ParkingSlotRef slot(String number) => p.slots.firstWhere((s) => s.number == number).toRef();

  // ------------------------------------------------------------------ rates
  p.rates.addAll(const [
    ParkingRate(
      id: 'rate_gw_vis_car_hr',
      code: 'VIS-CAR-HR',
      name: 'Visitor car · hourly',
      billingUnit: BillingUnit.hourly,
      vehicleType: VehicleType.car,
      appliesTo: RateAppliesTo.visitor,
      amount: Money(3000),
      freeMinutes: 120,
      gracePeriodMinutes: 10,
      maxPerDay: Money(30000),
      description: 'First 2 hours free for visitors; also used for overstays',
    ),
    ParkingRate(
      id: 'rate_gw_vis_tw_hr',
      code: 'VIS-TW-HR',
      name: 'Visitor two-wheeler · hourly',
      billingUnit: BillingUnit.hourly,
      vehicleType: VehicleType.bike,
      appliesTo: RateAppliesTo.visitor,
      amount: Money(1000),
      freeMinutes: 120,
      gracePeriodMinutes: 10,
      maxPerDay: Money(10000),
      description: 'First 2 hours free for visitors',
    ),
    ParkingRate(
      id: 'rate_gw_pub_car_hr',
      code: 'POD-CAR-HR',
      name: 'Podium car · hourly',
      billingUnit: BillingUnit.hourly,
      vehicleType: VehicleType.car,
      appliesTo: RateAppliesTo.public,
      amount: Money(4000),
      gracePeriodMinutes: 15,
      maxPerDay: Money(40000),
      description: 'Paid parking on the podium, capped per day',
    ),
    ParkingRate(
      id: 'rate_gw_pub_tw_hr',
      code: 'POD-TW-HR',
      name: 'Podium two-wheeler · hourly',
      billingUnit: BillingUnit.hourly,
      vehicleType: VehicleType.bike,
      appliesTo: RateAppliesTo.public,
      amount: Money(1500),
      gracePeriodMinutes: 15,
      maxPerDay: Money(15000),
    ),
    ParkingRate(
      id: 'rate_gw_pub_car_day',
      code: 'POD-CAR-DAY',
      name: 'Podium car · day pass',
      billingUnit: BillingUnit.daily,
      vehicleType: VehicleType.car,
      appliesTo: RateAppliesTo.all,
      amount: Money(35000),
      gracePeriodMinutes: 15,
    ),
    ParkingRate(
      id: 'rate_gw_res_car_month',
      code: 'POD-CAR-MON',
      name: 'Monthly podium permit · car',
      billingUnit: BillingUnit.monthly,
      vehicleType: VehicleType.car,
      appliesTo: RateAppliesTo.resident,
      amount: Money(150000),
      description: 'For residents who need an extra car slot',
    ),
    ParkingRate(
      id: 'rate_gw_res_tw_month',
      code: 'POD-TW-MON',
      name: 'Monthly podium permit · two-wheeler',
      billingUnit: BillingUnit.monthly,
      vehicleType: VehicleType.bike,
      appliesTo: RateAppliesTo.resident,
      amount: Money(50000),
    ),
  ]);
  final visitorCarRate = p.rateById('rate_gw_vis_car_hr')!;
  final podiumCarRate = p.rateById('rate_gw_pub_car_hr')!;
  final monthlyCarRate = p.rateById('rate_gw_res_car_month')!;

  // --------------------------------------------------------------- vehicles
  final a1204 = flat('A', '1204');
  final b402 = flat('B', '402');
  final c1101 = flat('C', '1101');
  final b904 = flat('B', '904');
  final a603 = flat('A', '603');
  final c201 = flat('C', '201');
  final c302 = flat('C', '302');

  Vehicle vehicle(
    String id,
    FlatRef flat,
    String number,
    VehicleType type,
    String make,
    String model,
    String color,
    VehicleRegistrationStatus status, {
    String? owner,
    String? slotNumber,
    String? remarks,
    int submittedDaysAgo = 300,
  }) {
    final submitted = status == VehicleRegistrationStatus.notSubmitted ? null : ago(days: submittedDaysAgo);
    final reviewed = status == VehicleRegistrationStatus.pending || submitted == null
        ? null
        : submitted.add(const Duration(hours: 20));
    return Vehicle(
      id: id,
      registrationNumber: VehicleNumber.normalize(number),
      vehicleType: type,
      make: make,
      model: model,
      color: color,
      society: b.society,
      flat: flat,
      ownerName: owner,
      registration: VehicleRegistration(
        status: status,
        submittedAt: submitted,
        reviewedAt: reviewed,
        reviewedBy: reviewed == null ? null : 'Society Office',
        remarks: remarks,
      ),
      isActive: status != VehicleRegistrationStatus.suspended,
      assignedSlot: slotNumber == null ? null : slot(slotNumber),
      createdAt: submitted ?? ago(days: 2),
      updatedAt: reviewed,
    );
  }

  p.vehicles.addAll([
    vehicle('veh_1001', a1204, 'MH12AB1234', VehicleType.car, 'Hyundai', 'Creta', 'White',
        VehicleRegistrationStatus.approved, owner: 'Aarav Mehta', slotNumber: 'B1-012'),
    vehicle('veh_1002', a1204, 'MH12CD5678', VehicleType.scooter, 'Honda', 'Activa 6G', 'Grey',
        VehicleRegistrationStatus.approved, owner: 'Priya Mehta', slotNumber: 'TW-07'),
    vehicle('veh_1003', a1204, 'MH14EF9012', VehicleType.car, 'Maruti Suzuki', 'Swift', 'Red',
        VehicleRegistrationStatus.pending, owner: 'Aarav Mehta', submittedDaysAgo: 1),
    vehicle('veh_1004', a1204, 'MH12GH0007', VehicleType.bike, 'Bajaj', 'Pulsar 150', 'Black',
        VehicleRegistrationStatus.rejected, owner: 'Kabir Mehta', submittedDaysAgo: 5,
        remarks: 'The RC copy is not legible. Please resubmit with a clear copy.'),
    vehicle('veh_2001', b402, 'MH12JK3456', VehicleType.car, 'Honda', 'City', 'Blue',
        VehicleRegistrationStatus.approved, slotNumber: 'B1-003'),
    vehicle('veh_2002', c1101, 'MH12LM7890', VehicleType.car, 'Tata', 'Nexon', 'Grey',
        VehicleRegistrationStatus.approved, slotNumber: 'B1-017'),
    vehicle('veh_2003', b904, 'MH12NP2468', VehicleType.bike, 'Royal Enfield', 'Classic 350', 'Maroon',
        VehicleRegistrationStatus.approved, slotNumber: 'TW-02'),
    vehicle('veh_2004', a603, 'MH12QR1357', VehicleType.car, 'Kia', 'Sonet', 'White',
        VehicleRegistrationStatus.pending, submittedDaysAgo: 2),
    vehicle('veh_2005', c201, 'DL3CAF0012', VehicleType.car, 'Skoda', 'Slavia', 'Silver',
        VehicleRegistrationStatus.approved, slotNumber: 'B1-020'),
    vehicle('veh_2006', c302, 'MH12ZZ9999', VehicleType.car, 'Mahindra', 'XUV700', 'Black',
        VehicleRegistrationStatus.suspended, submittedDaysAgo: 120,
        remarks: 'Suspended after repeated parking in the emergency lane.'),
  ]);
  Vehicle v(String id) => p.vehicles.firstWhere((x) => x.id == id);

  // ------------------------------------------------------------ allocations
  for (final (index, id) in ['veh_1001', 'veh_1002', 'veh_2001', 'veh_2002', 'veh_2003', 'veh_2005'].indexed) {
    final owned = v(id);
    p.allocations.add(ParkingAllocation(
      id: 'alc_${1001 + index}',
      slot: owned.assignedSlot!,
      type: AllocationType.permanent,
      status: AllocationStatus.active,
      flat: owned.flat,
      vehicle: owned.toRef(),
      validFrom: ago(days: 300),
    ));
  }
  p.allocations.add(ParkingAllocation(
    id: 'alc_1007',
    slot: slot('C-02'),
    type: AllocationType.temporary,
    status: AllocationStatus.active,
    flat: a1204,
    validFrom: ago(days: 2),
    validUntil: ahead(days: 5),
  ));

  // ---------------------------------------------------------------- permits
  ParkingPermit residentPermit(String id, String number, Vehicle owned, String holder) => ParkingPermit(
        id: id,
        permitNumber: number,
        type: PermitType.resident,
        status: PermitStatus.active,
        holderName: holder,
        vehicleNumber: owned.registrationNumber,
        vehicleType: owned.vehicleType,
        flat: owned.flat,
        slot: owned.assignedSlot,
        area: owned.assignedSlot?.area,
        validFrom: ago(days: 200),
        validUntil: ahead(days: 140),
        issuedBy: 'Society Office',
        conditions: [
          'Valid only for slot ${owned.assignedSlot?.number}',
          'Keep the permit visible on the windscreen',
        ],
      );

  p.permits.addAll([
    residentPermit('pmt_1001', 'GW-RES-0142', v('veh_1001'), 'Aarav Mehta'),
    residentPermit('pmt_1002', 'GW-RES-0143', v('veh_1002'), 'Priya Mehta'),
    ParkingPermit(
      id: 'pmt_1003',
      permitNumber: 'GW-TMP-0007',
      type: PermitType.temporary,
      status: PermitStatus.active,
      holderName: 'Rohan Mehta (guest of A-1204)',
      vehicleNumber: 'KA05MN4455',
      vehicleType: VehicleType.car,
      flat: a1204,
      slot: slot('C-02'),
      area: open.toRef(),
      validFrom: ago(days: 2),
      validUntil: ahead(days: 5),
      issuedBy: 'Society Office',
      conditions: const ['Open common parking slot C-02 only', 'Not valid in resident basements'],
    ),
    ParkingPermit(
      id: 'pmt_0990',
      permitNumber: 'GW-PMT-0090',
      type: PermitType.paidMonthly,
      status: PermitStatus.expired,
      holderName: 'Priya Mehta',
      vehicleNumber: 'MH12CD5678',
      vehicleType: VehicleType.scooter,
      flat: a1204,
      area: const ParkingAreaRef(id: 'pa_gw_paid', name: 'Podium paid parking', level: 'P1'),
      validFrom: ago(days: 95),
      validUntil: ago(days: 65),
      issuedBy: 'Society Office',
    ),
    residentPermit('pmt_1010', 'GW-RES-0108', v('veh_2001'), 'Resident of B-402'),
    residentPermit('pmt_1011', 'GW-RES-0131', v('veh_2002'), 'Resident of C-1101'),
    residentPermit('pmt_1012', 'GW-RES-0137', v('veh_2003'), 'Resident of B-904'),
    residentPermit('pmt_1013', 'GW-RES-0119', v('veh_2005'), 'Resident of C-201'),
    ParkingPermit(
      id: 'pmt_s001',
      permitNumber: 'GW-SOC-0001',
      type: PermitType.society,
      status: PermitStatus.active,
      holderName: 'Greenwood Residency (society van)',
      vehicleNumber: 'MH12SV0001',
      vehicleType: VehicleType.other,
      slot: slot('S-01'),
      area: slot('S-01').area,
      validFrom: ago(days: 400),
      issuedBy: 'Managing Committee',
      conditions: const ['Society errands only'],
    ),
    ParkingPermit(
      id: 'pmt_s002',
      permitNumber: 'GW-STF-0003',
      type: PermitType.staff,
      status: PermitStatus.active,
      holderName: 'Anil Deshmukh · Facility manager',
      vehicleNumber: 'MH12ST4321',
      vehicleType: VehicleType.car,
      slot: slot('M-01'),
      area: staffArea.toRef(),
      validFrom: ago(days: 180),
      validUntil: ahead(days: 185),
      issuedBy: 'Society Office',
    ),
    ParkingPermit(
      id: 'pmt_s003',
      permitNumber: 'GW-SVC-0011',
      type: PermitType.service,
      status: PermitStatus.active,
      holderName: 'Otis Elevators · lift maintenance',
      vehicleNumber: 'MH12SR8080',
      vehicleType: VehicleType.other,
      area: serviceArea.toRef(),
      validFrom: ago(hours: 2),
      validUntil: ahead(hours: 6),
      issuedBy: 'Society Office',
      conditions: const ['Service bay only', 'Valid for today’s scheduled maintenance'],
    ),
    ParkingPermit(
      id: 'pmt_s004',
      permitNumber: 'GW-EMG-0001',
      type: PermitType.emergency,
      status: PermitStatus.active,
      holderName: 'Ruby Hall Clinic · ambulance tie-up',
      vehicleNumber: 'MH12EM0108',
      vehicleType: VehicleType.other,
      area: emergencyArea.toRef(),
      validFrom: ago(days: 365),
      issuedBy: 'Managing Committee',
      conditions: const ['Allow immediately; inform the supervisor'],
    ),
    ParkingPermit(
      id: 'pmt_s005',
      permitNumber: 'GW-STF-0001',
      type: PermitType.staff,
      status: PermitStatus.expired,
      holderName: 'Prakash Jadhav · former supervisor',
      vehicleNumber: 'MH12XX1111',
      vehicleType: VehicleType.car,
      area: staffArea.toRef(),
      validFrom: ago(days: 400),
      validUntil: ago(days: 20),
      issuedBy: 'Society Office',
    ),
  ]);

  p.societyVehicles.addAll([
    MockSocietyVehicle(
      vehicleNumber: 'MH12SV0001', vehicleType: VehicleType.other, category: VehicleCategory.society,
      ownerLabel: 'Society vehicle', permitId: 'pmt_s001', make: 'Mahindra', model: 'Supro van', color: 'White'),
    MockSocietyVehicle(
      vehicleNumber: 'MH12ST4321', vehicleType: VehicleType.car, category: VehicleCategory.staff,
      ownerLabel: 'Staff · Facility manager', permitId: 'pmt_s002', make: 'Maruti Suzuki', model: 'Ciaz', color: 'Silver'),
    MockSocietyVehicle(
      vehicleNumber: 'MH12SR8080', vehicleType: VehicleType.other, category: VehicleCategory.service,
      ownerLabel: 'Service · Otis Elevators', permitId: 'pmt_s003', make: 'Tata', model: 'Ace', color: 'Blue'),
    MockSocietyVehicle(
      vehicleNumber: 'MH12EM0108', vehicleType: VehicleType.other, category: VehicleCategory.emergency,
      ownerLabel: 'Emergency · Ruby Hall ambulance', permitId: 'pmt_s004', make: 'Force', model: 'Traveller', color: 'White'),
    MockSocietyVehicle(
      vehicleNumber: 'MH12XX1111', vehicleType: VehicleType.car, category: VehicleCategory.staff,
      ownerLabel: 'Staff · former supervisor', permitId: 'pmt_s005', make: 'Hyundai', model: 'Verna', color: 'Black'),
  ]);

  // --------------------------------------------------------------- requests
  p.requests.addAll([
    ParkingRequest(
      id: 'prq_1041',
      referenceNumber: 'PR-1041',
      type: ParkingRequestType.additionalSlot,
      status: ParkingRequestStatus.pending,
      flat: a1204,
      vehicle: v('veh_1003').toRef(),
      preferredArea: basement.toRef(),
      validFrom: ahead(days: 1),
      reason: 'Second car for my parents, who are moving in',
      createdAt: ago(days: 1),
    ),
    ParkingRequest(
      id: 'prq_1039',
      referenceNumber: 'PR-1039',
      type: ParkingRequestType.visitorSlot,
      status: ParkingRequestStatus.approved,
      flat: a1204,
      vehicleNumber: 'MH12RT5566',
      vehicleType: VehicleType.car,
      validFrom: ahead(minutes: 30),
      validUntil: ahead(hours: 4),
      reason: 'Dinner',
      createdAt: ago(hours: 2),
      decidedAt: ago(hours: 2),
      decidedBy: 'Auto-approved',
      assignedSlot: slot('V-04'),
      visitor: VisitorParkingDetails(
        visitorId: 'vis_1003',
        name: 'Ananya Rao',
        mobile: '9890011223',
        purpose: 'Dinner',
        expectedArrival: ahead(minutes: 30),
        expectedDeparture: ahead(hours: 4),
      ),
    ),
    ParkingRequest(
      id: 'prq_1035',
      referenceNumber: 'PR-1035',
      type: ParkingRequestType.temporaryPermit,
      status: ParkingRequestStatus.approved,
      flat: a1204,
      vehicleNumber: 'KA05MN4455',
      vehicleType: VehicleType.car,
      validFrom: ago(days: 2),
      validUntil: ahead(days: 5),
      reason: 'Brother visiting for a week with his car',
      createdAt: ago(days: 3),
      decidedAt: ago(days: 2, hours: 20),
      decidedBy: 'Society Office',
      assignedSlot: slot('C-02'),
      permit: const PermitRef(id: 'pmt_1003', permitNumber: 'GW-TMP-0007', type: PermitType.temporary),
    ),
    ParkingRequest(
      id: 'prq_1033',
      referenceNumber: 'PR-1033',
      type: ParkingRequestType.visitorSlot,
      status: ParkingRequestStatus.cancelled,
      flat: a1204,
      vehicleNumber: 'MH12PS2211',
      vehicleType: VehicleType.car,
      validFrom: on(5, 9),
      validUntil: on(5, 13),
      reason: 'Birthday party',
      createdAt: on(6, 20),
      visitor: VisitorParkingDetails(
        visitorId: 'vis_1008',
        name: 'Pooja Shah',
        mobile: '9822334455',
        purpose: 'Birthday party',
        expectedArrival: on(5, 9),
        expectedDeparture: on(5, 13),
      ),
    ),
    ParkingRequest(
      id: 'prq_1030',
      referenceNumber: 'PR-1030',
      type: ParkingRequestType.paidPermit,
      status: ParkingRequestStatus.rejected,
      flat: a1204,
      vehicle: v('veh_1003').toRef(),
      rate: monthlyCarRate,
      validFrom: ago(days: 30),
      validUntil: ago(days: 0, hours: 1),
      reason: 'Need a podium slot for the second car',
      createdAt: ago(days: 35),
      decidedAt: ago(days: 34),
      decidedBy: 'Society Office',
      decisionRemarks: 'Podium parking is fully booked for this quarter. Please apply again next quarter.',
    ),
    ParkingRequest(
      id: 'prq_2001',
      referenceNumber: 'PR-1040',
      type: ParkingRequestType.additionalSlot,
      status: ParkingRequestStatus.pending,
      flat: b402,
      vehicleNumber: 'MH12JK3456',
      vehicleType: VehicleType.car,
      validFrom: ahead(days: 2),
      reason: 'Need a covered slot',
      createdAt: ago(hours: 6),
    ),
  ]);

  // --------------------------------------------------------------- sessions
  const mainGate = GateRef(id: 'gate_main', name: 'Main Gate');
  const guard = 'Ramesh Yadav';
  ParkingSession session(
    String id, {
    required String number,
    required VehicleType type,
    required VehicleCategory category,
    required DateTime entryAt,
    DateTime? exitAt,
    Vehicle? owned,
    String? slotNumber,
    FlatRef? flat,
    String? visitorId,
    String? visitorName,
    PermitRef? permit,
    DateTime? validUntil,
    ParkingCharges charges = ParkingCharges.none,
  }) {
    return ParkingSession(
      id: id,
      vehicleNumber: VehicleNumber.normalize(number),
      vehicleType: type,
      category: category,
      vehicle: owned?.toRef(),
      visitorId: visitorId,
      visitorName: visitorName,
      flat: flat ?? owned?.flat,
      slot: slotNumber == null ? owned?.assignedSlot : slot(slotNumber),
      permit: permit,
      entryGate: mainGate,
      entryAt: entryAt,
      exitGate: exitAt == null ? null : mainGate,
      exitAt: exitAt,
      validUntil: validUntil,
      status: exitAt == null ? ParkingSessionStatus.active : ParkingSessionStatus.completed,
      charges: charges,
      recordedBy: guard,
    );
  }

  PermitRef permitRef(String id) => p.permitById(id)!.toRef();

  p.sessions.addAll([
    // Inside now.
    session('pss_2001', number: 'MH12AB1234', type: VehicleType.car, category: VehicleCategory.resident,
        owned: v('veh_1001'), entryAt: on(1, 19, 40), permit: permitRef('pmt_1001')),
    session('pss_2002', number: 'MH12LM7890', type: VehicleType.car, category: VehicleCategory.resident,
        owned: v('veh_2002'), entryAt: ago(hours: 3), permit: permitRef('pmt_1011')),
    session('pss_2003', number: 'MH12NB7744', type: VehicleType.car, category: VehicleCategory.visitor,
        flat: b904, slotNumber: 'V-02', visitorId: 'vis_2003', visitorName: 'Rohan Desai',
        entryAt: ago(hours: 1, minutes: 5), validUntil: ahead(hours: 3),
        charges: ParkingCharges(rate: visitorCarRate)),
    session('pss_2004', number: 'MH12DN3030', type: VehicleType.car, category: VehicleCategory.visitor,
        flat: a1204, slotNumber: 'V-03', visitorId: 'vis_1004', visitorName: 'Deepak Nair',
        entryAt: ago(minutes: 45), validUntil: ago(minutes: 15),
        charges: ParkingCharges(rate: visitorCarRate)),
    session('pss_2005', number: 'MH01AB0001', type: VehicleType.car, category: VehicleCategory.paid,
        slotNumber: 'P-02', entryAt: ago(hours: 3, minutes: 20),
        charges: ParkingCharges(rate: podiumCarRate, paymentStatus: ParkingPaymentStatus.pending)),
    session('pss_2006', number: 'MH12SV0001', type: VehicleType.other, category: VehicleCategory.society,
        slotNumber: 'S-01', entryAt: ago(hours: 6), permit: permitRef('pmt_s001')),
    session('pss_2007', number: 'MH12ST4321', type: VehicleType.car, category: VehicleCategory.staff,
        slotNumber: 'M-01', entryAt: ago(hours: 5), permit: permitRef('pmt_s002')),
    // Completed today and earlier.
    session('pss_1990', number: 'MH12CD5678', type: VehicleType.scooter, category: VehicleCategory.resident,
        owned: v('veh_1002'), entryAt: ago(hours: 6), exitAt: ago(hours: 1, minutes: 20),
        permit: permitRef('pmt_1002')),
    session('pss_1980', number: 'MH04CD9999', type: VehicleType.car, category: VehicleCategory.paid,
        slotNumber: 'P-05', entryAt: ago(days: 1, hours: 5), exitAt: ago(days: 1, hours: 2),
        charges: ParkingCharges(
          rate: podiumCarRate,
          finalAmount: const Money(14160),
          paymentStatus: ParkingPaymentStatus.paid,
          paymentId: 'pay_1900',
        )),
    session('pss_1970', number: 'MH12UV2233', type: VehicleType.car, category: VehicleCategory.visitor,
        flat: a1204, slotNumber: 'V-01', visitorName: 'Sanjay Gupta', entryAt: on(3, 17, 10),
        validUntil: on(3, 20), exitAt: on(3, 21, 55),
        charges: ParkingCharges(
          rate: visitorCarRate,
          finalAmount: const Money(7080),
          paymentStatus: ParkingPaymentStatus.paid,
          paymentId: 'pay_1901',
        )),
  ]);
  // Two weeks of comings and goings for the demo resident's vehicles.
  for (var day = 2; day <= 12; day++) {
    p.sessions.add(session('pss_h1_$day', number: 'MH12AB1234', type: VehicleType.car,
        category: VehicleCategory.resident, owned: v('veh_1001'), permit: permitRef('pmt_1001'),
        entryAt: on(day, 19, 10 + day), exitAt: on(day - 1, 8, 5 + day)));
  }
  for (var day = 1; day <= 10; day++) {
    p.sessions.add(session('pss_h2_$day', number: 'MH12CD5678', type: VehicleType.scooter,
        category: VehicleCategory.resident, owned: v('veh_1002'), permit: permitRef('pmt_1002'),
        entryAt: on(day, 9, 15), exitAt: on(day, 13, 40)));
  }
  p.sessions.sort((a, b) => b.entryAt.compareTo(a.entryAt));
  // The seeded overstay is old news: no fresh notification for it.
  p.overstayNotified.add('pss_2004');

  // --------------------------------------------------------------- payments
  p.payments.addAll([
    ParkingPayment(
      id: 'pay_1900',
      status: ParkingPaymentStatus.paid,
      amount: const Money(14160),
      method: PaymentMethod.cash,
      purpose: PaymentPurpose.session,
      sessionId: 'pss_1980',
      vehicleNumber: 'MH04CD9999',
      description: 'Podium paid parking · 3 h',
      createdAt: ago(days: 1, hours: 2),
      paidAt: ago(days: 1, hours: 2),
      recordedBy: guard,
      receipt: ParkingReceipt(
        receiptNumber: 'GW-RC-${now.year}-00029',
        issuedAt: ago(days: 1, hours: 2),
        payerName: 'Driver of MH04CD9999',
        societyName: b.society.name,
        lines: const [QuoteLine(label: '3 hours × ₹40.00', amount: Money(12000))],
        subtotal: const Money(12000),
        tax: const Money(2160),
        taxLabel: 'GST 18%',
        total: const Money(14160),
        issuedBy: guard,
      ),
    ),
    ParkingPayment(
      id: 'pay_1901',
      status: ParkingPaymentStatus.paid,
      amount: const Money(7080),
      method: PaymentMethod.upiAtGate,
      purpose: PaymentPurpose.session,
      sessionId: 'pss_1970',
      vehicleNumber: 'MH12UV2233',
      description: 'Visitor parking overstay · A-1204',
      createdAt: on(3, 21, 54),
      paidAt: on(3, 21, 54),
      recordedBy: guard,
      receipt: ParkingReceipt(
        receiptNumber: 'GW-RC-${now.year}-00027',
        issuedAt: on(3, 21, 54),
        payerName: 'Sanjay Gupta (visitor of A-1204)',
        societyName: b.society.name,
        lines: const [QuoteLine(label: '2 hours × ₹30.00', amount: Money(6000))],
        subtotal: const Money(6000),
        tax: const Money(1080),
        taxLabel: 'GST 18%',
        total: const Money(7080),
        issuedBy: guard,
      ),
    ),
    ParkingPayment(
      id: 'pay_1890',
      status: ParkingPaymentStatus.paid,
      amount: const Money(59000),
      method: PaymentMethod.cash,
      purpose: PaymentPurpose.permit,
      permitId: 'pmt_0990',
      vehicleNumber: 'MH12CD5678',
      description: 'Monthly podium permit · two-wheeler',
      createdAt: ago(days: 95),
      paidAt: ago(days: 95),
      recordedBy: 'Society Office',
      receipt: ParkingReceipt(
        receiptNumber: 'GW-RC-${now.year}-00011',
        issuedAt: ago(days: 95),
        payerName: 'Priya Mehta (A-1204)',
        societyName: b.society.name,
        lines: const [QuoteLine(label: '1 month × ₹500.00', amount: Money(50000))],
        subtotal: const Money(50000),
        tax: const Money(9000),
        taxLabel: 'GST 18%',
        total: const Money(59000),
        issuedBy: 'Society Office',
      ),
    ),
  ]);
}

void _seedLakeview(MockBackend b) {
  final now = b.now;
  final p = MockParkingSociety(
    society: lakeviewSociety,
    codePrefix: 'LV',
    policy: const ParkingConfig(
      areas: [],
      rules: [
        'Stilt parking is allotted per flat by the society office.',
        'Visitor parking requests are approved by the society office.',
        'Visitor vehicles must leave by 11 PM.',
      ],
      visitorParkingEnabled: true,
      paidParkingEnabled: false,
      onlinePaymentEnabled: false,
      visitorParkingAutoApprove: false,
      maxVisitorParkingHours: 6,
      maxVehiclesPerFlat: 3,
      maxTemporaryPermitDays: 15,
    ),
  );
  b.parking.societies[lakeviewSociety.id] = p;

  _area(p,
      id: 'pa_lv_stilt', code: 'ST', name: 'Stilt parking', level: 'Stilt', usage: ParkingUsage.resident,
      slots: _numbered('ST-', 1, 10, _car));
  _area(p,
      id: 'pa_lv_tw', code: 'TW', name: 'Two-wheeler shed', level: 'Ground', usage: ParkingUsage.resident,
      slots: _numbered('TW-', 1, 6, _twoWheeler));
  _area(p,
      id: 'pa_lv_vis', code: 'V', name: 'Visitor bay', level: 'Ground', usage: ParkingUsage.visitor,
      slots: _numbered('V-', 1, 3, _car));

  final stilt = p.slots.firstWhere((s) => s.number == 'ST-04').toRef();
  final seltos = Vehicle(
    id: 'veh_3001',
    registrationNumber: 'KA03MX7788',
    vehicleType: VehicleType.car,
    make: 'Kia',
    model: 'Seltos',
    color: 'Pearl White',
    society: lakeviewSociety,
    flat: lakeviewFlat,
    ownerName: 'Aarav Mehta',
    registration: VehicleRegistration(
      status: VehicleRegistrationStatus.approved,
      submittedAt: now.subtract(const Duration(days: 60)),
      reviewedAt: now.subtract(const Duration(days: 59)),
      reviewedBy: 'Lakeview Society Office',
    ),
    assignedSlot: stilt,
    createdAt: now.subtract(const Duration(days: 60)),
  );
  p.vehicles.add(seltos);
  p.allocations.add(ParkingAllocation(
    id: 'alc_3001',
    slot: stilt,
    type: AllocationType.permanent,
    status: AllocationStatus.active,
    flat: lakeviewFlat,
    vehicle: seltos.toRef(),
    validFrom: now.subtract(const Duration(days: 59)),
  ));
  p.permits.add(ParkingPermit(
    id: 'pmt_3001',
    permitNumber: 'LV-RES-0008',
    type: PermitType.resident,
    status: PermitStatus.active,
    holderName: 'Aarav Mehta',
    vehicleNumber: 'KA03MX7788',
    vehicleType: VehicleType.car,
    flat: lakeviewFlat,
    slot: stilt,
    area: stilt.area,
    validFrom: now.subtract(const Duration(days: 59)),
    validUntil: now.add(const Duration(days: 300)),
    issuedBy: 'Lakeview Society Office',
  ));
}
