import 'package:flutter/foundation.dart';

import '../../../shared/models/society_refs.dart';
import '../../vehicles/domain/vehicle.dart';
import '../../vehicles/domain/vehicle_number.dart';
import '../../vehicles/domain/vehicle_type.dart';
import 'parking_common.dart';

// ------------------------------------------------------------------ config

/// Society parking policy (`GET /parking/config`). Everything here is set by
/// the society administration.
@immutable
class ParkingConfig {
  const ParkingConfig({
    required this.areas,
    this.rules = const [],
    this.visitorParkingEnabled = true,
    this.paidParkingEnabled = false,
    this.onlinePaymentEnabled = false,
    this.visitorParkingAutoApprove = false,
    this.maxVisitorParkingHours = 12,
    this.maxVehiclesPerFlat = 4,
    this.maxTemporaryPermitDays = 30,
    this.vehicleNumberFormat = VehicleNumberFormat.india,
  });

  final List<ParkingArea> areas;
  final List<String> rules;
  final bool visitorParkingEnabled;
  final bool paidParkingEnabled;

  /// Reported by the backend for information only. The app has no payment
  /// provider integration, so it never offers an online checkout.
  final bool onlinePaymentEnabled;
  final bool visitorParkingAutoApprove;
  final int maxVisitorParkingHours;
  final int maxVehiclesPerFlat;
  final int maxTemporaryPermitDays;
  final VehicleNumberFormat vehicleNumberFormat;

  List<ParkingArea> areasFor(ParkingUsage usage) => areas.where((a) => a.usage == usage).toList();
}

enum ParkingSlotStatus { available, occupied, reserved, blocked }

@immutable
class ParkingArea {
  const ParkingArea({
    required this.id,
    required this.name,
    required this.usage,
    required this.totalSlots,
    required this.availableSlots,
    this.code,
    this.level,
    this.vehicleTypes = const {},
    this.isReserved = false,
    this.notes,
  });

  final String id;
  final String? code;
  final String name;
  final String? level;
  final ParkingUsage usage;
  final Set<VehicleType> vehicleTypes;
  final int totalSlots;
  final int availableSlots;

  /// Restricted to authorised vehicles (society, emergency, reserved).
  final bool isReserved;
  final String? notes;

  int get occupiedSlots => (totalSlots - availableSlots).clamp(0, totalSlots);

  double get occupancy => totalSlots == 0 ? 0 : occupiedSlots / totalSlots;

  ParkingAreaRef toRef() => ParkingAreaRef(id: id, name: name, level: level);
}

@immutable
class ParkingSlot {
  const ParkingSlot({
    required this.id,
    required this.number,
    required this.area,
    required this.usage,
    required this.status,
    this.vehicleTypes = const {},
    this.occupiedBy,
  });

  final String id;
  final String number;
  final ParkingAreaRef area;
  final ParkingUsage usage;
  final ParkingSlotStatus status;
  final Set<VehicleType> vehicleTypes;

  /// Vehicle number currently parked here, when the server shares it.
  final String? occupiedBy;

  ParkingSlotRef toRef() => ParkingSlotRef(id: id, number: number, area: area, vehicleTypes: vehicleTypes);

  ParkingSlot copyWith({ParkingSlotStatus? status, String? occupiedBy, bool clearOccupant = false}) => ParkingSlot(
        id: id,
        number: number,
        area: area,
        usage: usage,
        status: status ?? this.status,
        vehicleTypes: vehicleTypes,
        occupiedBy: clearOccupant ? null : (occupiedBy ?? this.occupiedBy),
      );
}

// -------------------------------------------------------- allocations / permits

enum AllocationType { permanent, temporary, visitor, paid, society }

enum AllocationStatus { active, pending, expired, revoked, suspended }

/// A slot assigned to a flat (and optionally one of its vehicles).
@immutable
class ParkingAllocation {
  const ParkingAllocation({
    required this.id,
    required this.slot,
    required this.type,
    required this.status,
    this.flat,
    this.vehicle,
    this.validFrom,
    this.validUntil,
  });

  final String id;
  final ParkingSlotRef slot;
  final AllocationType type;
  final AllocationStatus status;
  final FlatRef? flat;
  final VehicleRef? vehicle;
  final DateTime? validFrom;

  /// `null` for permanent allocations.
  final DateTime? validUntil;

  ParkingAllocation copyWith({AllocationStatus? status, VehicleRef? vehicle, DateTime? validUntil}) => ParkingAllocation(
        id: id,
        slot: slot,
        type: type,
        status: status ?? this.status,
        flat: flat,
        vehicle: vehicle ?? this.vehicle,
        validFrom: validFrom,
        validUntil: validUntil ?? this.validUntil,
      );
}

/// A digital parking permit shown to security at the gate.
@immutable
class ParkingPermit {
  const ParkingPermit({
    required this.id,
    required this.permitNumber,
    required this.type,
    required this.status,
    required this.holderName,
    required this.vehicleNumber,
    required this.validFrom,
    this.vehicleType,
    this.flat,
    this.slot,
    this.area,
    this.validUntil,
    this.issuedBy,
    this.conditions = const [],
  });

  final String id;
  final String permitNumber;
  final PermitType type;
  final PermitStatus status;
  final String holderName;
  final String vehicleNumber;
  final VehicleType? vehicleType;
  final FlatRef? flat;
  final ParkingSlotRef? slot;
  final ParkingAreaRef? area;
  final DateTime validFrom;
  final DateTime? validUntil;
  final String? issuedBy;
  final List<String> conditions;

  String get displayVehicleNumber => VehicleNumber.display(vehicleNumber);

  bool isValidAt(DateTime time) {
    if (status != PermitStatus.active) return false;
    if (time.isBefore(validFrom)) return false;
    final until = validUntil;
    return until == null || !time.isAfter(until);
  }

  PermitRef toRef() =>
      PermitRef(id: id, permitNumber: permitNumber, type: type, status: status, validUntil: validUntil);

  ParkingPermit copyWith({PermitStatus? status, DateTime? validUntil}) => ParkingPermit(
        id: id,
        permitNumber: permitNumber,
        type: type,
        status: status ?? this.status,
        holderName: holderName,
        vehicleNumber: vehicleNumber,
        vehicleType: vehicleType,
        flat: flat,
        slot: slot,
        area: area,
        validFrom: validFrom,
        validUntil: validUntil ?? this.validUntil,
        issuedBy: issuedBy,
        conditions: conditions,
      );
}

// ---------------------------------------------------------------- requests

enum ParkingRequestType { additionalSlot, temporaryPermit, visitorSlot, paidPermit }

enum ParkingRequestStatus {
  pending,
  approved,
  rejected,
  expired,
  cancelled;

  bool get isOpen => this == pending;
}

enum VisitorParkingType { visitor, paid }

/// Visitor details on a visitor parking request. [visitorId] links an existing
/// visitor record instead of creating a second identity.
@immutable
class VisitorParkingDetails {
  const VisitorParkingDetails({
    required this.name,
    required this.expectedArrival,
    required this.expectedDeparture,
    this.visitorId,
    this.mobile,
    this.purpose,
  });

  final String? visitorId;
  final String name;
  final String? mobile;
  final String? purpose;
  final DateTime expectedArrival;
  final DateTime expectedDeparture;
}

@immutable
class ParkingRequest {
  const ParkingRequest({
    required this.id,
    required this.referenceNumber,
    required this.type,
    required this.status,
    required this.flat,
    required this.createdAt,
    this.vehicle,
    this.vehicleNumber,
    this.vehicleType,
    this.preferredArea,
    this.rate,
    this.validFrom,
    this.validUntil,
    this.reason,
    this.decidedAt,
    this.decidedBy,
    this.decisionRemarks,
    this.assignedSlot,
    this.permit,
    this.visitor,
    this.quote,
  });

  final String id;
  final String referenceNumber;
  final ParkingRequestType type;
  final ParkingRequestStatus status;
  final FlatRef flat;
  final VehicleRef? vehicle;
  final String? vehicleNumber;
  final VehicleType? vehicleType;
  final ParkingAreaRef? preferredArea;
  final ParkingRate? rate;
  final DateTime? validFrom;
  final DateTime? validUntil;
  final String? reason;
  final DateTime createdAt;
  final DateTime? decidedAt;
  final String? decidedBy;
  final String? decisionRemarks;
  final ParkingSlotRef? assignedSlot;
  final PermitRef? permit;
  final VisitorParkingDetails? visitor;

  /// Server estimate attached to paid requests.
  final ParkingQuote? quote;

  /// Number to show: the linked vehicle's or the one typed in the request.
  String? get displayVehicleNumber {
    final number = vehicle?.registrationNumber ?? vehicleNumber;
    return number == null ? null : VehicleNumber.display(number);
  }

  ParkingRequest copyWith({
    ParkingRequestStatus? status,
    DateTime? decidedAt,
    String? decidedBy,
    String? decisionRemarks,
    ParkingSlotRef? assignedSlot,
    PermitRef? permit,
  }) {
    return ParkingRequest(
      id: id,
      referenceNumber: referenceNumber,
      type: type,
      status: status ?? this.status,
      flat: flat,
      createdAt: createdAt,
      vehicle: vehicle,
      vehicleNumber: vehicleNumber,
      vehicleType: vehicleType,
      preferredArea: preferredArea,
      rate: rate,
      validFrom: validFrom,
      validUntil: validUntil,
      reason: reason,
      decidedAt: decidedAt ?? this.decidedAt,
      decidedBy: decidedBy ?? this.decidedBy,
      decisionRemarks: decisionRemarks ?? this.decisionRemarks,
      assignedSlot: assignedSlot ?? this.assignedSlot,
      permit: permit ?? this.permit,
      visitor: visitor,
      quote: quote,
    );
  }
}

/// Additional slot, temporary permit or paid monthly permit request.
@immutable
class NewParkingRequest {
  const NewParkingRequest({
    required this.type,
    required this.flatId,
    required this.validFrom,
    required this.reason,
    this.vehicleId,
    this.vehicleNumber,
    this.vehicleType,
    this.preferredAreaId,
    this.rateId,
    this.validUntil,
  });

  final ParkingRequestType type;
  final String flatId;
  final String? vehicleId;
  final String? vehicleNumber;
  final VehicleType? vehicleType;
  final String? preferredAreaId;
  final String? rateId;
  final DateTime validFrom;
  final DateTime? validUntil;
  final String reason;
}

@immutable
class NewVisitorParkingRequest {
  const NewVisitorParkingRequest({
    required this.flatId,
    required this.visitorName,
    required this.visitorMobile,
    required this.vehicleNumber,
    required this.vehicleType,
    required this.expectedArrival,
    required this.expectedDeparture,
    required this.purpose,
    this.parkingType = VisitorParkingType.visitor,
    this.visitorId,
    this.rateId,
  });

  final String flatId;
  final String? visitorId;
  final String visitorName;
  final String visitorMobile;
  final String vehicleNumber;
  final VehicleType vehicleType;
  final DateTime expectedArrival;
  final DateTime expectedDeparture;
  final String purpose;
  final VisitorParkingType parkingType;
  final String? rateId;
}

@immutable
class ParkingRequestQuery {
  const ParkingRequestQuery({this.status, this.type, this.page = 0, this.size = 20});

  final ParkingRequestStatus? status;
  final ParkingRequestType? type;
  final int page;
  final int size;
}

// ------------------------------------------------------------ availability

@immutable
class AreaAvailability {
  const AreaAvailability({required this.area, required this.available, required this.total});

  final ParkingAreaRef area;
  final int available;
  final int total;
}

@immutable
class ParkingAvailability {
  const ParkingAvailability({
    required this.usage,
    required this.vehicleType,
    required this.from,
    required this.until,
    required this.availableSlots,
    required this.totalSlots,
    this.areas = const [],
    this.nextAvailableAt,
    this.paidAlternativeAvailable = false,
  });

  final ParkingUsage usage;
  final VehicleType vehicleType;
  final DateTime from;
  final DateTime until;
  final int availableSlots;
  final int totalSlots;
  final List<AreaAvailability> areas;
  final DateTime? nextAvailableAt;
  final bool paidAlternativeAvailable;

  bool get hasCapacity => availableSlots > 0;
}

// ------------------------------------------------------------ rates & quotes

enum BillingUnit { hourly, daily, monthly }

enum RateAppliesTo { visitor, resident, public, all }

@immutable
class ParkingRate {
  const ParkingRate({
    required this.id,
    required this.name,
    required this.billingUnit,
    required this.amount,
    this.code,
    this.vehicleType,
    this.appliesTo = RateAppliesTo.all,
    this.freeMinutes = 0,
    this.gracePeriodMinutes = 0,
    this.maxPerDay,
    this.description,
  });

  final String id;
  final String? code;
  final String name;
  final BillingUnit billingUnit;

  /// `null` when the rate applies to every vehicle type.
  final VehicleType? vehicleType;
  final RateAppliesTo appliesTo;
  final Money amount;
  final int freeMinutes;
  final int gracePeriodMinutes;
  final Money? maxPerDay;
  final String? description;

  /// Two-wheeler rates (`BIKE`) also cover scooters.
  bool appliesToVehicle(VehicleType type) =>
      vehicleType == null || vehicleType == type || (vehicleType!.isTwoWheeler && type.isTwoWheeler);
}

@immutable
class QuoteLine {
  const QuoteLine({required this.label, required this.amount});

  final String label;
  final Money amount;
}

/// A charge calculated by the backend. The app shows it as-is.
@immutable
class ParkingQuote {
  const ParkingQuote({
    required this.id,
    required this.from,
    required this.until,
    required this.billableMinutes,
    required this.subtotal,
    required this.tax,
    required this.total,
    required this.calculatedAt,
    this.rate,
    this.sessionId,
    this.lines = const [],
    this.taxLabel,
    this.expiresAt,
  });

  final String id;
  final ParkingRate? rate;
  final String? sessionId;
  final DateTime from;
  final DateTime until;
  final int billableMinutes;
  final List<QuoteLine> lines;
  final Money subtotal;
  final Money tax;
  final String? taxLabel;
  final Money total;
  final DateTime calculatedAt;
  final DateTime? expiresAt;

  bool isExpiredAt(DateTime time) => expiresAt != null && time.isAfter(expiresAt!);
}

/// Either an estimate for a rate and period, or the charge to close a session.
@immutable
class QuoteRequest {
  const QuoteRequest.estimate({
    required String this.rateId,
    required VehicleType this.vehicleType,
    required DateTime this.from,
    required DateTime this.until,
  }) : sessionId = null;

  const QuoteRequest.forSession(String this.sessionId)
      : rateId = null,
        vehicleType = null,
        from = null,
        until = null;

  final String? rateId;
  final VehicleType? vehicleType;
  final DateTime? from;
  final DateTime? until;
  final String? sessionId;
}

// ----------------------------------------------------------------- sessions

enum ParkingSessionStatus {
  active,
  overstay,
  completed,
  cancelled;

  bool get isInside => this == active || this == overstay;
}

enum ParkingPaymentStatus { notApplicable, pending, paid, failed, refunded, waived }

@immutable
class ParkingCharges {
  const ParkingCharges({
    this.paymentStatus = ParkingPaymentStatus.notApplicable,
    this.rate,
    this.estimated,
    this.finalAmount,
    this.paymentId,
    this.paidUntil,
  });

  static const none = ParkingCharges();

  final ParkingRate? rate;

  /// Running estimate from the server for an open session.
  final Money? estimated;

  /// Settled amount once the session is paid or closed.
  final Money? finalAmount;
  final ParkingPaymentStatus paymentStatus;
  final String? paymentId;

  /// After paying at the gate the vehicle may leave until this time.
  final DateTime? paidUntil;

  bool get isChargeable => rate != null || paymentStatus != ParkingPaymentStatus.notApplicable;

  ParkingCharges copyWith({
    ParkingPaymentStatus? paymentStatus,
    Money? estimated,
    Money? finalAmount,
    String? paymentId,
    DateTime? paidUntil,
  }) {
    return ParkingCharges(
      rate: rate,
      estimated: estimated ?? this.estimated,
      finalAmount: finalAmount ?? this.finalAmount,
      paymentStatus: paymentStatus ?? this.paymentStatus,
      paymentId: paymentId ?? this.paymentId,
      paidUntil: paidUntil ?? this.paidUntil,
    );
  }
}

/// One vehicle stay: entry to exit.
@immutable
class ParkingSession {
  const ParkingSession({
    required this.id,
    required this.vehicleNumber,
    required this.category,
    required this.entryAt,
    required this.status,
    this.vehicleType,
    this.vehicle,
    this.visitorId,
    this.visitorName,
    this.flat,
    this.slot,
    this.permit,
    this.entryGate,
    this.exitGate,
    this.exitAt,
    this.validUntil,
    this.charges = ParkingCharges.none,
    this.exitAllowed = true,
    this.exitBlockedReason,
    this.recordedBy,
  });

  final String id;
  final String vehicleNumber;
  final VehicleType? vehicleType;
  final VehicleCategory category;
  final VehicleRef? vehicle;
  final String? visitorId;
  final String? visitorName;
  final FlatRef? flat;
  final ParkingSlotRef? slot;
  final PermitRef? permit;
  final GateRef? entryGate;
  final DateTime entryAt;
  final GateRef? exitGate;
  final DateTime? exitAt;

  /// End of the authorised stay (visitor window, paid period, permit).
  final DateTime? validUntil;
  final ParkingSessionStatus status;
  final ParkingCharges charges;

  /// Server decision on whether the guard may record the exit now.
  final bool exitAllowed;
  final String? exitBlockedReason;
  final String? recordedBy;

  String get displayVehicleNumber => VehicleNumber.display(vehicleNumber);

  bool get isInside => status.isInside;

  Duration durationAt(DateTime now) => (exitAt ?? now).difference(entryAt);

  ParkingSession copyWith({
    ParkingSessionStatus? status,
    GateRef? exitGate,
    DateTime? exitAt,
    DateTime? validUntil,
    ParkingCharges? charges,
    bool? exitAllowed,
    String? exitBlockedReason,
    bool clearExitBlock = false,
  }) {
    return ParkingSession(
      id: id,
      vehicleNumber: vehicleNumber,
      vehicleType: vehicleType,
      category: category,
      vehicle: vehicle,
      visitorId: visitorId,
      visitorName: visitorName,
      flat: flat,
      slot: slot,
      permit: permit,
      entryGate: entryGate,
      entryAt: entryAt,
      exitGate: exitGate ?? this.exitGate,
      exitAt: exitAt ?? this.exitAt,
      validUntil: validUntil ?? this.validUntil,
      status: status ?? this.status,
      charges: charges ?? this.charges,
      exitAllowed: exitAllowed ?? this.exitAllowed,
      exitBlockedReason: clearExitBlock ? null : (exitBlockedReason ?? this.exitBlockedReason),
      recordedBy: recordedBy,
    );
  }
}

enum SessionScope {
  /// Resident: sessions of their own vehicles and visitors.
  mine,

  /// Vehicles inside now (active and overstaying).
  active,
  overstay,
  history,
}

@immutable
class ParkingSessionQuery {
  const ParkingSessionQuery({
    this.scope = SessionScope.mine,
    this.vehicleId,
    this.category,
    this.search,
    this.paidOnly = false,
    this.from,
    this.to,
    this.page = 0,
    this.size = 20,
  });

  final SessionScope scope;
  final String? vehicleId;
  final VehicleCategory? category;
  final String? search;
  final bool paidOnly;
  final DateTime? from;
  final DateTime? to;
  final int page;
  final int size;
}

// ---------------------------------------------------------------- payments

/// Gate methods (`CASH`, `UPI_AT_GATE`, `CARD_AT_GATE`), society-office methods
/// (`UPI`, `BANK_TRANSFER`), `ONLINE` (no provider yet) and `WAIVER`.
enum PaymentMethod { cash, upiAtGate, cardAtGate, upi, bankTransfer, online, waiver }

enum PaymentPurpose { session, permit }

@immutable
class ParkingReceipt {
  const ParkingReceipt({
    required this.receiptNumber,
    required this.issuedAt,
    required this.total,
    this.payerName,
    this.societyName,
    this.lines = const [],
    this.subtotal,
    this.tax,
    this.taxLabel,
    this.issuedBy,
  });

  final String receiptNumber;
  final DateTime issuedAt;
  final String? payerName;
  final String? societyName;
  final List<QuoteLine> lines;
  final Money? subtotal;
  final Money? tax;
  final String? taxLabel;
  final Money total;
  final String? issuedBy;
}

@immutable
class ParkingPayment {
  const ParkingPayment({
    required this.id,
    required this.status,
    required this.amount,
    required this.purpose,
    required this.createdAt,
    this.method,
    this.sessionId,
    this.permitId,
    this.vehicleNumber,
    this.description,
    this.paidAt,
    this.recordedBy,
    this.receipt,
  });

  final String id;
  final ParkingPaymentStatus status;
  final Money amount;
  final PaymentMethod? method;
  final PaymentPurpose purpose;
  final String? sessionId;
  final String? permitId;
  final String? vehicleNumber;
  final String? description;
  final DateTime createdAt;
  final DateTime? paidAt;
  final String? recordedBy;
  final ParkingReceipt? receipt;
}

/// Cash / UPI collected at the gate. Recorded only through the backend, which
/// checks the quote and amount.
@immutable
class GatePaymentRequest {
  const GatePaymentRequest({required this.quoteId, required this.method, this.reference});

  final String quoteId;
  final PaymentMethod method;

  /// UPI transaction reference, when the guard has one.
  final String? reference;
}

// ------------------------------------------------------------- summary

enum ParkingAlertType { permitExpiring, overstay, paymentDue, requestUpdate, vehicleUpdate, general }

enum AlertSeverity { info, warning, critical }

/// Server-generated reminder (expiry, overstay, dues, decisions).
@immutable
class ParkingAlert {
  const ParkingAlert({
    required this.id,
    required this.type,
    required this.severity,
    required this.title,
    required this.message,
    required this.at,
    this.referenceId,
  });

  final String id;
  final ParkingAlertType type;
  final AlertSeverity severity;
  final String title;
  final String message;
  final String? referenceId;
  final DateTime at;
}

@immutable
class ParkingSummary {
  const ParkingSummary({
    this.vehicleCount = 0,
    this.approvedVehicleCount = 0,
    this.pendingVehicleCount = 0,
    this.activeAllocationCount = 0,
    this.pendingRequestCount = 0,
    this.activePermitCount = 0,
    this.visitorVehiclesInside = 0,
    this.unpaidAmount = const Money.zero(),
    this.alerts = const [],
  });

  final int vehicleCount;
  final int approvedVehicleCount;
  final int pendingVehicleCount;
  final int activeAllocationCount;
  final int pendingRequestCount;
  final int activePermitCount;
  final int visitorVehiclesInside;
  final Money unpaidAmount;
  final List<ParkingAlert> alerts;
}
