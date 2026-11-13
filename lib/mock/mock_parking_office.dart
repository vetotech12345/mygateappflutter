// DEVELOPMENT ONLY. What the society office and the server's scheduled jobs
// would do for parking: approve or reject vehicles and requests, detect
// overstays and send PARKING_UPDATE notifications. Used by the mock
// repositories (delayed auto-decisions) and by the profile demo tools.

import '../core/errors/app_exception.dart';
import '../core/utils/formatters.dart';
import '../features/notifications/domain/app_notification.dart';
import '../features/parking/domain/parking_common.dart';
import '../features/parking/domain/parking_models.dart';
import '../features/vehicles/domain/vehicle.dart';
import '../features/vehicles/domain/vehicle_number.dart';
import '../features/vehicles/domain/vehicle_type.dart';
import '../shared/models/society_refs.dart';
import 'mock_backend.dart';
import 'mock_parking_state.dart';

const _office = 'Society Office';

extension MockParkingOffice on MockBackend {
  // ---------------------------------------------------------- notifications

  void notifyFlatParking(FlatRef flat, {required String title, required String body, String? referenceId}) {
    for (final resident in residentsOfFlat(flat)) {
      notify(resident.user.id, type: NotificationType.parkingUpdate, title: title, body: body, referenceId: referenceId);
    }
  }

  void notifyGuardsParking({required String title, required String body, String? referenceId}) {
    for (final guard in guardsAtGate(null)) {
      notify(guard.user.id, type: NotificationType.parkingUpdate, title: title, body: body, referenceId: referenceId);
    }
  }

  // ------------------------------------------------------------------ jobs

  /// Server jobs (overstay, expiry). New overstays notify the flat once.
  void runParkingJobs(MockParkingSociety p) {
    for (final session in p.refresh(now)) {
      if (!p.overstayNotified.add(session.id)) continue;
      final flat = session.flat;
      final until = session.validUntil;
      final body = until == null
          ? 'Charges may apply at the gate.'
          : 'Parking was booked until ${Formatters.time(until)}. Overstay charges apply at the gate.';
      if (flat != null) {
        notifyFlatParking(flat,
            title: '${session.displayVehicleNumber} has overstayed', body: body, referenceId: session.id);
      }
    }
  }

  // --------------------------------------------------------------- vehicles

  Vehicle approveVehicle(MockParkingSociety p, String vehicleId) {
    final vehicle = p.vehicles.firstWhere((v) => v.id == vehicleId, orElse: () => throw const NotFoundException());
    if (vehicle.status != VehicleRegistrationStatus.pending) {
      throw const ConflictException('This vehicle is not waiting for approval.');
    }
    final approved = vehicle.copyWith(
      registration: vehicle.registration.copyWith(
        status: VehicleRegistrationStatus.approved,
        reviewedAt: now,
        reviewedBy: _office,
      ),
      updatedAt: now,
    );
    p.replaceVehicle(approved);
    for (var i = 0; i < p.allocations.length; i++) {
      final allocation = p.allocations[i];
      if (allocation.vehicle?.id == vehicleId && allocation.status == AllocationStatus.suspended) {
        p.allocations[i] = allocation.copyWith(status: AllocationStatus.active, vehicle: approved.toRef());
      }
    }
    notifyFlatParking(
      vehicle.flat,
      title: '${vehicle.displayNumber} approved',
      body: 'The society office verified your vehicle registration.',
      referenceId: vehicle.id,
    );
    return approved;
  }

  // --------------------------------------------------------------- requests

  ParkingRequest rejectParkingRequest(MockParkingSociety p, String requestId, String remarks) {
    final request = _pendingRequest(p, requestId);
    final rejected = request.copyWith(
      status: ParkingRequestStatus.rejected,
      decidedAt: now,
      decidedBy: _office,
      decisionRemarks: remarks,
    );
    p.replaceRequest(rejected);
    notifyFlatParking(request.flat,
        title: 'Parking request ${request.referenceNumber} rejected', body: remarks, referenceId: request.id);
    return rejected;
  }

  /// Approves a pending request and allocates what it asked for, or rejects
  /// it when nothing suitable is free.
  ParkingRequest approveParkingRequest(MockParkingSociety p, String requestId) {
    final request = _pendingRequest(p, requestId);
    final type = request.vehicleType ?? request.vehicle?.vehicleType ?? VehicleType.car;
    final from = request.visitor?.expectedArrival ?? request.validFrom ?? now;
    final until = request.visitor?.expectedDeparture ?? request.validUntil ?? from.add(const Duration(days: 365));

    final usage = switch (request.type) {
      ParkingRequestType.additionalSlot => ParkingUsage.resident,
      ParkingRequestType.temporaryPermit => ParkingUsage.common,
      ParkingRequestType.paidPermit => ParkingUsage.paid,
      ParkingRequestType.visitorSlot => request.rate == null ? ParkingUsage.visitor : ParkingUsage.paid,
    };
    final free = p.freeSlots(usage: usage, type: type, from: from, until: until, now: now);
    if (free.isEmpty) {
      return rejectParkingRequest(p, requestId, 'No suitable slot is free for the requested period.');
    }
    final slot = free.first.toRef();
    final number = request.vehicle?.registrationNumber ?? request.vehicleNumber ?? '';
    PermitRef? permitRef;

    switch (request.type) {
      case ParkingRequestType.additionalSlot:
      case ParkingRequestType.temporaryPermit:
      case ParkingRequestType.paidPermit:
        final permitType = switch (request.type) {
          ParkingRequestType.additionalSlot => PermitType.resident,
          ParkingRequestType.paidPermit => PermitType.paidMonthly,
          _ => PermitType.temporary,
        };
        final permit = ParkingPermit(
          id: nextId('pmt'),
          permitNumber: p.nextPermitNumber(switch (permitType) {
            PermitType.resident => 'RES',
            PermitType.paidMonthly => 'PMT',
            _ => 'TMP',
          }),
          type: permitType,
          status: request.type == ParkingRequestType.paidPermit ? PermitStatus.pendingPayment : PermitStatus.active,
          holderName: residentsOfFlat(request.flat).firstOrNull?.user.displayName ?? 'Resident of ${request.flat.label}',
          vehicleNumber: number,
          vehicleType: type,
          flat: request.flat,
          slot: slot,
          area: slot.area,
          validFrom: from,
          validUntil: request.type == ParkingRequestType.additionalSlot ? null : until,
          issuedBy: _office,
          conditions: ['Valid only for slot ${slot.number}'],
        );
        p.permits.insert(0, permit);
        permitRef = permit.toRef();
        p.allocations.insert(
          0,
          ParkingAllocation(
            id: nextId('alc'),
            slot: slot,
            type: switch (request.type) {
              ParkingRequestType.additionalSlot => AllocationType.permanent,
              ParkingRequestType.paidPermit => AllocationType.paid,
              _ => AllocationType.temporary,
            },
            status: request.type == ParkingRequestType.paidPermit ? AllocationStatus.pending : AllocationStatus.active,
            flat: request.flat,
            vehicle: request.vehicle,
            validFrom: from,
            validUntil: request.type == ParkingRequestType.additionalSlot ? null : until,
          ),
        );
        final vehicleId = request.vehicle?.id;
        if (vehicleId != null && request.type == ParkingRequestType.additionalSlot) {
          final vehicle = p.vehicles.where((v) => v.id == vehicleId).firstOrNull;
          if (vehicle != null) p.replaceVehicle(vehicle.copyWith(assignedSlot: slot, updatedAt: now));
        }
        if (request.type == ParkingRequestType.paidPermit) {
          final quote = request.quote;
          if (quote != null) {
            p.payments.insert(
              0,
              ParkingPayment(
                id: nextId('pay'),
                status: ParkingPaymentStatus.pending,
                amount: quote.total,
                purpose: PaymentPurpose.permit,
                permitId: permit.id,
                vehicleNumber: number,
                description: '${quote.rate?.name ?? 'Monthly permit'} · ${request.flat.label}',
                createdAt: now,
              ),
            );
          }
        }
      case ParkingRequestType.visitorSlot:
        break;
    }

    final approved = request.copyWith(
      status: ParkingRequestStatus.approved,
      decidedAt: now,
      decidedBy: _office,
      assignedSlot: slot,
      permit: permitRef,
      decisionRemarks: request.type == ParkingRequestType.paidPermit
          ? 'Approved. Pay ${request.quote?.total.format() ?? 'the permit fee'} at the society office to activate the permit.'
          : null,
    );
    p.replaceRequest(approved);
    notifyFlatParking(
      request.flat,
      title: 'Parking request ${request.referenceNumber} approved',
      body: 'Slot ${slot.number} (${slot.area.name}) is assigned${number.isEmpty ? '' : ' to ${VehicleNumber.display(number)}'}.',
      referenceId: request.id,
    );
    return approved;
  }

  ParkingRequest _pendingRequest(MockParkingSociety p, String requestId) {
    final request = p.requests.where((r) => r.id == requestId).firstOrNull;
    if (request == null) throw const NotFoundException('This parking request no longer exists.');
    if (request.status != ParkingRequestStatus.pending) {
      throw const ConflictException('This request has already been decided.');
    }
    return request;
  }

  // -------------------------------------------------------------- demo tools

  /// Society office reviews everything pending for [flats]. Returns how many
  /// items were decided.
  int simulateParkingOfficeReview(String? societyId, List<FlatRef> flats) {
    final p = parking.forSociety(societyId);
    if (p == null) return 0;
    var decided = 0;
    for (final vehicle in [...p.vehicles]) {
      if (flats.contains(vehicle.flat) && vehicle.status == VehicleRegistrationStatus.pending) {
        approveVehicle(p, vehicle.id);
        decided++;
      }
    }
    for (final request in [...p.requests]) {
      if (flats.contains(request.flat) && request.status == ParkingRequestStatus.pending) {
        approveParkingRequest(p, request.id);
        decided++;
      }
    }
    return decided;
  }

  /// Books visitor parking for another flat so a guard can try the visitor
  /// vehicle flow. Returns the vehicle number to verify at the gate.
  String simulateVisitorParkingBooking() {
    final p = parking.forSociety(society.id);
    if (p == null) throw const FeatureUnavailableException();
    final flat = flats.firstWhere((f) => f.label == 'B-402');
    final number = 'MH12VB${(1000 + p.requests.length * 37) % 9000 + 1000}';
    final slot = p
        .freeSlots(
          usage: ParkingUsage.visitor,
          type: VehicleType.car,
          from: now,
          until: now.add(const Duration(hours: 3)),
          now: now,
        )
        .firstOrNull;
    if (slot == null) throw const ConflictException('Visitor parking is full right now.', 'PARKING_UNAVAILABLE');
    final request = ParkingRequest(
      id: nextId('prq'),
      referenceNumber: p.nextRequestNumber(),
      type: ParkingRequestType.visitorSlot,
      status: ParkingRequestStatus.approved,
      flat: flat,
      vehicleNumber: number,
      vehicleType: VehicleType.car,
      validFrom: now,
      validUntil: now.add(const Duration(hours: 3)),
      reason: 'Family visit',
      createdAt: now,
      decidedAt: now,
      decidedBy: 'Auto-approved',
      assignedSlot: slot.toRef(),
      visitor: VisitorParkingDetails(
        name: 'Ishaan Kapoor',
        mobile: '9811002200',
        purpose: 'Family visit',
        expectedArrival: now,
        expectedDeparture: now.add(const Duration(hours: 3)),
      ),
    );
    p.requests.insert(0, request);
    notifyGuardsParking(
      title: 'Visitor car expected for ${flat.label}',
      body: '${VehicleNumber.display(number)} · slot ${slot.number}. Verify it at Vehicle Entry.',
      referenceId: request.id,
    );
    return number;
  }
}
