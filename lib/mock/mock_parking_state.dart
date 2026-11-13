// DEVELOPMENT ONLY.
//
// In-memory parking data for the mock backend, kept per society so a request
// can never read another society's records. The calculations here (slot
// status, availability, charges, overstay) stand in for what the Spring Boot
// backend is expected to do; the app itself never prices anything.

import 'dart:math';

import '../core/utils/formatters.dart';
import '../features/parking/domain/guard_parking.dart';
import '../features/parking/domain/parking_common.dart';
import '../features/parking/domain/parking_models.dart';
import '../features/vehicles/domain/vehicle.dart';
import '../features/vehicles/domain/vehicle_number.dart';
import '../features/vehicles/domain/vehicle_type.dart';
import '../shared/models/society_refs.dart';

/// Vehicle registered by the society itself (society-owned, staff, service,
/// emergency). Its authorisation is the linked permit.
class MockSocietyVehicle {
  MockSocietyVehicle({
    required this.vehicleNumber,
    required this.vehicleType,
    required this.category,
    required this.ownerLabel,
    required this.permitId,
    this.make,
    this.model,
    this.color,
  });

  final String vehicleNumber;
  final VehicleType vehicleType;
  final VehicleCategory category;
  final String ownerLabel;
  final String permitId;
  final String? make;
  final String? model;
  final String? color;
}

/// A verification issued to a guard. Entry needs a fresh, unused one.
class MockVerification {
  MockVerification({required this.result, required this.guardId, required this.issuedAt});

  final VehicleVerification result;
  final String guardId;
  final DateTime issuedAt;
  bool used = false;
}

/// Parking policy and data of one society.
class MockParkingSociety {
  MockParkingSociety({required this.society, required this.policy, required this.codePrefix});

  final SocietyRef society;

  /// Policy without areas; areas are computed from [areas] and [slots].
  ParkingConfig policy;

  /// Prefix for permit, request and receipt numbers (e.g. `GW`).
  final String codePrefix;

  final areas = <ParkingArea>[];
  final slots = <ParkingSlot>[];
  final vehicles = <Vehicle>[];
  final allocations = <ParkingAllocation>[];
  final permits = <ParkingPermit>[];
  final requests = <ParkingRequest>[];
  final sessions = <ParkingSession>[];
  final rates = <ParkingRate>[];
  final quotes = <String, ParkingQuote>{};
  final payments = <ParkingPayment>[];
  final verifications = <String, MockVerification>{};
  final societyVehicles = <MockSocietyVehicle>[];

  /// Payment ids already paid per idempotency key (simulates the backend's
  /// `Idempotency-Key` replay).
  final idempotentResults = <String, Object>{};

  /// Sessions whose overstay alert was already sent.
  final overstayNotified = <String>{};

  int requestSequence = 1040;
  int receiptSequence = 30;
  int permitSequence = 20;

  // ------------------------------------------------------------- lookups

  ParkingArea? areaById(String id) => areas.where((a) => a.id == id).firstOrNull;

  ParkingSlot? slotById(String id) => slots.where((s) => s.id == id).firstOrNull;

  ParkingRate? rateById(String id) => rates.where((r) => r.id == id).firstOrNull;

  Vehicle? vehicleByNumber(String number) {
    final normalized = VehicleNumber.normalize(number);
    return vehicles.where((v) => v.registrationNumber == normalized).firstOrNull;
  }

  ParkingSession? activeSessionFor(String number) {
    final normalized = VehicleNumber.normalize(number);
    return sessions.where((s) => s.vehicleNumber == normalized && s.status.isInside).firstOrNull;
  }

  ParkingPermit? permitById(String id) => permits.where((p) => p.id == id).firstOrNull;

  String nextRequestNumber() => 'PR-${++requestSequence}';

  String nextReceiptNumber(DateTime now) => '$codePrefix-RC-${now.year}-${(++receiptSequence).toString().padLeft(5, '0')}';

  String nextPermitNumber(String kind) => '$codePrefix-$kind-${(++permitSequence).toString().padLeft(4, '0')}';

  void replaceSession(ParkingSession session) {
    final index = sessions.indexWhere((s) => s.id == session.id);
    if (index == -1) {
      sessions.insert(0, session);
    } else {
      sessions[index] = session;
    }
  }

  void replaceRequest(ParkingRequest request) {
    final index = requests.indexWhere((r) => r.id == request.id);
    if (index == -1) {
      requests.insert(0, request);
    } else {
      requests[index] = request;
    }
  }

  void replaceVehicle(Vehicle vehicle) {
    final index = vehicles.indexWhere((v) => v.id == vehicle.id);
    if (index == -1) {
      vehicles.insert(0, vehicle);
    } else {
      vehicles[index] = vehicle;
    }
  }

  void replacePermit(ParkingPermit permit) {
    final index = permits.indexWhere((p) => p.id == permit.id);
    if (index == -1) {
      permits.insert(0, permit);
    } else {
      permits[index] = permit;
    }
  }

  // ----------------------------------------------------------- slot state

  static bool supports(Set<VehicleType> types, VehicleType type) =>
      types.isEmpty || types.contains(type) || (type.isTwoWheeler && types.any((t) => t.isTwoWheeler));

  /// Live status of a slot: occupied by an open session, reserved by an
  /// allocation or a visitor booking covering [now], or its base status.
  ParkingSlotStatus statusOf(ParkingSlot slot, DateTime now) {
    if (slot.status == ParkingSlotStatus.blocked) return ParkingSlotStatus.blocked;
    if (sessions.any((s) => s.status.isInside && s.slot?.id == slot.id)) return ParkingSlotStatus.occupied;
    final allocated = allocations.any((a) =>
        a.slot.id == slot.id &&
        a.status == AllocationStatus.active &&
        (a.validUntil == null || !now.isAfter(a.validUntil!)));
    if (allocated) return ParkingSlotStatus.reserved;
    if (_bookedDuring(slot.id, now, now)) return ParkingSlotStatus.reserved;
    return ParkingSlotStatus.available;
  }

  ParkingSlot liveSlot(ParkingSlot slot, DateTime now) {
    final status = statusOf(slot, now);
    final occupant = status == ParkingSlotStatus.occupied
        ? sessions.where((s) => s.status.isInside && s.slot?.id == slot.id).firstOrNull?.vehicleNumber
        : null;
    return slot.copyWith(status: status, occupiedBy: occupant, clearOccupant: occupant == null);
  }

  /// Approved visitor / paid bookings holding [slotId] in [from]..[until].
  bool _bookedDuring(String slotId, DateTime from, DateTime until) => requests.any((r) {
        if (r.status != ParkingRequestStatus.approved || r.assignedSlot?.id != slotId) return false;
        final visitor = r.visitor;
        if (visitor == null) return false;
        // A booking that already turned into a session is tracked by it.
        if (sessions.any((s) => s.vehicleNumber == r.vehicleNumber && s.entryAt.isAfter(r.createdAt))) return false;
        final start = visitor.expectedArrival.subtract(const Duration(minutes: 30));
        return start.isBefore(until) && visitor.expectedDeparture.isAfter(from);
      });

  /// Open sessions keep their slot until their authorised end (or a few hours
  /// when open-ended).
  bool _occupiedDuring(String slotId, DateTime from, DateTime now) => sessions.any((s) {
        if (!s.status.isInside || s.slot?.id != slotId) return false;
        final end = s.validUntil ?? now.add(const Duration(hours: 4));
        return end.isAfter(from) || s.status == ParkingSessionStatus.overstay;
      });

  /// Slots of [usage] that can take [type] for the whole window.
  List<ParkingSlot> freeSlots({
    required ParkingUsage usage,
    required VehicleType type,
    required DateTime from,
    required DateTime until,
    required DateTime now,
  }) {
    return slots.where((slot) {
      if (slot.usage != usage || slot.status == ParkingSlotStatus.blocked) return false;
      if (!supports(slot.vehicleTypes, type)) return false;
      final permanentlyAllocated = allocations.any((a) =>
          a.slot.id == slot.id &&
          a.status == AllocationStatus.active &&
          (a.validUntil == null || a.validUntil!.isAfter(from)));
      if (permanentlyAllocated) return false;
      if (_occupiedDuring(slot.id, from, now)) return false;
      return !_bookedDuring(slot.id, from, until);
    }).toList();
  }

  List<ParkingArea> liveAreas(DateTime now) => [
        for (final area in areas)
          ParkingArea(
            id: area.id,
            code: area.code,
            name: area.name,
            level: area.level,
            usage: area.usage,
            vehicleTypes: area.vehicleTypes,
            isReserved: area.isReserved,
            notes: area.notes,
            totalSlots: slots.where((s) => s.area.id == area.id).length,
            availableSlots:
                slots.where((s) => s.area.id == area.id && statusOf(s, now) == ParkingSlotStatus.available).length,
          ),
      ];

  ParkingConfig liveConfig(DateTime now) => ParkingConfig(
        areas: liveAreas(now),
        rules: policy.rules,
        visitorParkingEnabled: policy.visitorParkingEnabled,
        paidParkingEnabled: policy.paidParkingEnabled,
        onlinePaymentEnabled: policy.onlinePaymentEnabled,
        visitorParkingAutoApprove: policy.visitorParkingAutoApprove,
        maxVisitorParkingHours: policy.maxVisitorParkingHours,
        maxVehiclesPerFlat: policy.maxVehiclesPerFlat,
        maxTemporaryPermitDays: policy.maxTemporaryPermitDays,
        vehicleNumberFormat: policy.vehicleNumberFormat,
      );

  ParkingAvailability availability({
    required ParkingUsage usage,
    required VehicleType type,
    required DateTime from,
    required DateTime until,
    required DateTime now,
  }) {
    final candidates = slots.where((s) => s.usage == usage && supports(s.vehicleTypes, type)).toList();
    final free = freeSlots(usage: usage, type: type, from: from, until: until, now: now);
    final byArea = <String, AreaAvailability>{};
    for (final slot in candidates) {
      final current = byArea[slot.area.id];
      final isFree = free.contains(slot);
      byArea[slot.area.id] = AreaAvailability(
        area: slot.area,
        available: (current?.available ?? 0) + (isFree ? 1 : 0),
        total: (current?.total ?? 0) + 1,
      );
    }
    final paidAlternative = usage != ParkingUsage.paid &&
        policy.paidParkingEnabled &&
        freeSlots(usage: ParkingUsage.paid, type: type, from: from, until: until, now: now).isNotEmpty;
    return ParkingAvailability(
      usage: usage,
      vehicleType: type,
      from: from,
      until: until,
      availableSlots: free.length,
      totalSlots: candidates.length,
      areas: byArea.values.toList(),
      nextAvailableAt: free.isEmpty ? _nextRelease(usage, type, from) : null,
      paidAlternativeAvailable: paidAlternative,
    );
  }

  DateTime? _nextRelease(ParkingUsage usage, VehicleType type, DateTime from) {
    final ends = [
      for (final r in requests)
        if (r.status == ParkingRequestStatus.approved && r.visitor != null)
          if (slots.any((s) => s.id == r.assignedSlot?.id && s.usage == usage && supports(s.vehicleTypes, type)))
            r.visitor!.expectedDeparture,
      for (final s in sessions)
        if (s.status.isInside && s.validUntil != null)
          if (slots.any((slot) => slot.id == s.slot?.id && slot.usage == usage)) s.validUntil!,
    ]..sort();
    return ends.where((end) => end.isAfter(from)).firstOrNull;
  }

  // -------------------------------------------------------------- charges

  ParkingRate? visitorRateFor(VehicleType type) => rates
      .where((r) => r.appliesTo == RateAppliesTo.visitor && r.billingUnit == BillingUnit.hourly && r.appliesToVehicle(type))
      .firstOrNull;

  /// Server-side price calculation (`POST /parking/quotes`).
  ParkingQuote quote({
    required String id,
    required ParkingRate rate,
    required DateTime from,
    required DateTime until,
    required DateTime now,
    String? sessionId,
    bool applyFreeMinutes = true,
  }) {
    final minutes = max(0, (until.difference(from).inSeconds / 60).ceil());
    final free = applyFreeMinutes ? rate.freeMinutes : 0;
    final billable = max(0, minutes - free);
    final unit = rate.amount.minorUnits;
    final lines = <QuoteLine>[];
    var subtotal = 0;

    String price(int minor) => Money(minor, currency: rate.amount.currency).format();

    if (free > 0 && minutes > 0) {
      lines.add(QuoteLine(
        label: 'First ${Formatters.duration(Duration(minutes: min(free, minutes)))} free',
        amount: Money(0, currency: rate.amount.currency),
      ));
    }
    switch (rate.billingUnit) {
      case BillingUnit.hourly:
        if (billable > 0) {
          final cap = rate.maxPerDay?.minorUnits;
          final fullDays = cap == null ? 0 : billable ~/ 1440;
          final remainder = cap == null ? billable : billable % 1440;
          final hours = (remainder / 60).ceil();
          if (fullDays > 0) {
            subtotal += fullDays * cap!;
            lines.add(QuoteLine(
              label: '${Formatters.plural(fullDays, 'day')} at the daily cap ${price(cap)}',
              amount: Money(fullDays * cap, currency: rate.amount.currency),
            ));
          }
          if (hours > 0) {
            var amount = hours * unit;
            var label = '${Formatters.plural(hours, 'hour')} × ${price(unit)}';
            if (cap != null && amount > cap) {
              amount = cap;
              label = '$label (capped at ${price(cap)})';
            }
            subtotal += amount;
            lines.add(QuoteLine(label: label, amount: Money(amount, currency: rate.amount.currency)));
          }
        }
      case BillingUnit.daily:
        final days = max(1, (minutes / 1440).ceil());
        subtotal = days * unit;
        lines.add(QuoteLine(
          label: '${Formatters.plural(days, 'day')} × ${price(unit)}',
          amount: Money(subtotal, currency: rate.amount.currency),
        ));
      case BillingUnit.monthly:
        final months = max(1, (minutes / (30 * 1440)).ceil());
        subtotal = months * unit;
        lines.add(QuoteLine(
          label: '${Formatters.plural(months, 'month')} × ${price(unit)}',
          amount: Money(subtotal, currency: rate.amount.currency),
        ));
    }
    final tax = (subtotal * 18 / 100).round();
    return ParkingQuote(
      id: id,
      rate: rate,
      sessionId: sessionId,
      from: from,
      until: until,
      billableMinutes: billable,
      lines: lines,
      subtotal: Money(subtotal, currency: rate.amount.currency),
      tax: Money(tax, currency: rate.amount.currency),
      taxLabel: 'GST 18%',
      total: Money(subtotal + tax, currency: rate.amount.currency),
      calculatedAt: now,
      expiresAt: now.add(const Duration(minutes: 10)),
    );
  }

  /// What is owed to close [session] at [now], or `null` when nothing is due.
  ParkingQuote? outstandingFor(ParkingSession session, DateTime now, {required String quoteId}) {
    if (!session.status.isInside) return null;
    final paidUntil = session.charges.paidUntil;
    if (paidUntil != null && !now.isAfter(paidUntil)) return null;
    switch (session.category) {
      case VehicleCategory.paid:
        final rate = session.charges.rate;
        if (rate == null) return null;
        final from = paidUntil ?? session.entryAt;
        final quote = this.quote(
          id: quoteId,
          rate: rate,
          from: from,
          until: now,
          now: now,
          sessionId: session.id,
          applyFreeMinutes: paidUntil == null,
        );
        return quote.total.isPositive ? quote : null;
      case VehicleCategory.visitor:
        final validUntil = session.validUntil;
        if (validUntil == null) return null;
        final rate = visitorRateFor(session.vehicleType ?? VehicleType.car);
        if (rate == null) return null;
        final graceEnd = validUntil.add(Duration(minutes: rate.gracePeriodMinutes));
        if (!now.isAfter(graceEnd)) return null;
        final quote = this.quote(
          id: quoteId,
          rate: rate,
          from: paidUntil ?? validUntil,
          until: now,
          now: now,
          sessionId: session.id,
          applyFreeMinutes: false,
        );
        return quote.total.isPositive ? quote : null;
      case VehicleCategory.resident:
      case VehicleCategory.society:
      case VehicleCategory.staff:
      case VehicleCategory.service:
      case VehicleCategory.emergency:
        return null;
    }
  }

  /// Adds the server's running estimate and exit decision to a session.
  ParkingSession decorate(ParkingSession session, DateTime now) {
    if (!session.status.isInside) return session;
    final due = outstandingFor(session, now, quoteId: 'estimate');
    if (due == null) {
      return session.copyWith(
        exitAllowed: true,
        clearExitBlock: true,
        charges: session.charges.isChargeable
            ? session.charges.copyWith(
                estimated: Money(0, currency: session.charges.rate?.amount.currency ?? 'INR'),
              )
            : null,
      );
    }
    return session.copyWith(
      exitAllowed: false,
      exitBlockedReason: '${due.total.format()} to collect before exit',
      charges: session.charges.copyWith(
        estimated: due.total,
        paymentStatus: ParkingPaymentStatus.pending,
      ),
    );
  }

  // ---------------------------------------------------------- housekeeping

  /// Server jobs: overstay detection, permit and booking expiry. Returns the
  /// sessions that just started overstaying.
  List<ParkingSession> refresh(DateTime now) {
    final newlyOverstaying = <ParkingSession>[];
    for (final session in [...sessions]) {
      final until = session.validUntil;
      if (session.status == ParkingSessionStatus.active && until != null && now.isAfter(until)) {
        final updated = session.copyWith(status: ParkingSessionStatus.overstay);
        replaceSession(updated);
        newlyOverstaying.add(updated);
      }
    }
    for (final permit in [...permits]) {
      final until = permit.validUntil;
      if (permit.status == PermitStatus.active && until != null && now.isAfter(until)) {
        replacePermit(permit.copyWith(status: PermitStatus.expired));
      }
    }
    for (var i = 0; i < allocations.length; i++) {
      final allocation = allocations[i];
      final until = allocation.validUntil;
      if (allocation.status == AllocationStatus.active && until != null && now.isAfter(until)) {
        allocations[i] = allocation.copyWith(status: AllocationStatus.expired);
      }
    }
    for (final request in [...requests]) {
      final end = request.visitor?.expectedDeparture ?? request.validUntil;
      final open = request.status == ParkingRequestStatus.pending ||
          (request.status == ParkingRequestStatus.approved && request.type == ParkingRequestType.visitorSlot);
      if (open && end != null && now.isAfter(end) && !sessions.any((s) => s.vehicleNumber == request.vehicleNumber && s.status.isInside)) {
        replaceRequest(request.copyWith(status: ParkingRequestStatus.expired));
      }
    }
    return newlyOverstaying;
  }

  // ------------------------------------------------------------ vehicles

  /// Search for guards: registered vehicles, society vehicles and vehicles
  /// inside, with only the details security needs.
  List<VehicleSearchResult> search({
    required String query,
    required VehicleSearchField by,
    required VehicleCategory? category,
    required DateTime now,
  }) {
    final q = query.trim().toUpperCase();
    final plate = VehicleNumber.normalize(query);
    final results = <String, VehicleSearchResult>{};

    bool matches({required String number, FlatRef? flat, ParkingSlotRef? slot, PermitRef? permit}) => switch (by) {
          VehicleSearchField.vehicle => plate.isNotEmpty && number.contains(plate),
          VehicleSearchField.flat => flat != null && (flat.label.toUpperCase().contains(q) || flat.number == q),
          VehicleSearchField.slot => slot != null && slot.number.toUpperCase().contains(q),
          VehicleSearchField.permit => permit != null && permit.permitNumber.toUpperCase().contains(q),
        };

    PermitRef? permitFor(String number) =>
        permits.where((p) => p.vehicleNumber == number && p.status == PermitStatus.active).firstOrNull?.toRef();

    for (final vehicle in vehicles) {
      final permit = permitFor(vehicle.registrationNumber);
      if (!matches(number: vehicle.registrationNumber, flat: vehicle.flat, slot: vehicle.assignedSlot, permit: permit)) {
        continue;
      }
      final session = activeSessionFor(vehicle.registrationNumber);
      results[vehicle.registrationNumber] = VehicleSearchResult(
        vehicleNumber: vehicle.registrationNumber,
        vehicleType: vehicle.vehicleType,
        category: VehicleCategory.resident,
        make: vehicle.make,
        model: vehicle.model,
        color: vehicle.color,
        ownerLabel: 'Resident · ${vehicle.flat.label}',
        flat: vehicle.flat,
        slot: vehicle.assignedSlot,
        permit: permit,
        registrationStatus: vehicle.status,
        insideNow: session != null,
        activeSessionId: session?.id,
      );
    }
    for (final societyVehicle in societyVehicles) {
      final permit = permitById(societyVehicle.permitId);
      if (!matches(number: societyVehicle.vehicleNumber, slot: permit?.slot, permit: permit?.toRef())) continue;
      final session = activeSessionFor(societyVehicle.vehicleNumber);
      results[societyVehicle.vehicleNumber] = VehicleSearchResult(
        vehicleNumber: societyVehicle.vehicleNumber,
        vehicleType: societyVehicle.vehicleType,
        category: societyVehicle.category,
        make: societyVehicle.make,
        model: societyVehicle.model,
        color: societyVehicle.color,
        ownerLabel: societyVehicle.ownerLabel,
        slot: permit?.slot,
        permit: permit?.toRef(),
        insideNow: session != null,
        activeSessionId: session?.id,
      );
    }
    for (final session in sessions.where((s) => s.status.isInside)) {
      if (results.containsKey(session.vehicleNumber)) continue;
      if (!matches(number: session.vehicleNumber, flat: session.flat, slot: session.slot, permit: session.permit)) continue;
      results[session.vehicleNumber] = VehicleSearchResult(
        vehicleNumber: session.vehicleNumber,
        vehicleType: session.vehicleType,
        category: session.category,
        ownerLabel: switch (session.category) {
          VehicleCategory.visitor => 'Visitor${session.flat == null ? '' : ' · ${session.flat!.label}'}',
          VehicleCategory.paid => 'Paid parking',
          _ => null,
        },
        flat: session.flat,
        slot: session.slot,
        permit: session.permit,
        insideNow: true,
        activeSessionId: session.id,
      );
    }
    final list = results.values.where((r) => category == null || r.category == category).toList()
      ..sort((a, b) => a.vehicleNumber.compareTo(b.vehicleNumber));
    return list;
  }
}

/// Parking data of every mock society.
class MockParkingState {
  final societies = <String, MockParkingSociety>{};

  MockParkingSociety? forSociety(String? societyId) => societyId == null ? null : societies[societyId];
}
