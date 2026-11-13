import 'package:flutter/foundation.dart';

import '../../../shared/models/society_refs.dart';
import '../../vehicles/domain/vehicle.dart';
import '../../vehicles/domain/vehicle_number.dart';
import '../../vehicles/domain/vehicle_type.dart';
import '../../visitors/domain/visitor.dart';
import 'parking_common.dart';
import 'parking_models.dart';

@immutable
class GuardParkingDashboard {
  const GuardParkingDashboard({
    this.vehiclesInside = 0,
    this.todayEntries = 0,
    this.todayExits = 0,
    this.visitorVehiclesWaiting = 0,
    this.pendingRequests = 0,
    this.activePaidSessions = 0,
    this.overstayCount = 0,
    this.areas = const [],
    this.recentSessions = const [],
  });

  final int vehiclesInside;
  final int todayEntries;
  final int todayExits;

  /// Approved visitor parking bookings expected now that have not entered.
  final int visitorVehiclesWaiting;
  final int pendingRequests;
  final int activePaidSessions;
  final int overstayCount;

  /// Areas with live availability.
  final List<ParkingArea> areas;
  final List<ParkingSession> recentSessions;

  int get availableSlots => areas.fold(0, (sum, a) => sum + a.availableSlots);
  int get totalSlots => areas.fold(0, (sum, a) => sum + a.totalSlots);
}

enum VehicleSearchField { vehicle, flat, slot, permit }

/// What a guard may see about a vehicle. The backend decides which fields
/// are filled; personal contact details are never included.
@immutable
class VehicleSearchResult {
  const VehicleSearchResult({
    required this.vehicleNumber,
    required this.category,
    this.vehicleType,
    this.make,
    this.model,
    this.color,
    this.ownerLabel,
    this.flat,
    this.slot,
    this.permit,
    this.registrationStatus,
    this.insideNow = false,
    this.activeSessionId,
  });

  final String vehicleNumber;
  final VehicleType? vehicleType;
  final VehicleCategory category;
  final String? make;
  final String? model;
  final String? color;

  /// "Resident · A-1204", "Society vehicle", "Staff · Facility manager".
  final String? ownerLabel;
  final FlatRef? flat;
  final ParkingSlotRef? slot;
  final PermitRef? permit;
  final VehicleRegistrationStatus? registrationStatus;
  final bool insideNow;
  final String? activeSessionId;

  String get displayVehicleNumber => VehicleNumber.display(vehicleNumber);

  String get description => describeVehicle(color: color, make: make, model: model);
}

enum VerificationDecision {
  /// The guard may confirm entry.
  allowed,

  /// A session is already open for this vehicle.
  alreadyInside,

  /// Matches a visitor who still needs resident approval.
  needsVisitorApproval,

  /// Unknown vehicle.
  notRegistered,

  /// Not allowed: see [VehicleVerification.reasons].
  denied,
}

@immutable
class VerificationVisitor {
  const VerificationVisitor({required this.visitorId, required this.name, required this.status, this.flat});

  final String visitorId;
  final String name;
  final VisitorStatus status;
  final FlatRef? flat;
}

/// Server authorisation for one vehicle at the gate. Entry can only be
/// recorded with an unexpired [verificationId].
@immutable
class VehicleVerification {
  const VehicleVerification({
    required this.verificationId,
    required this.vehicleNumber,
    required this.decision,
    required this.summary,
    this.vehicleType,
    this.category,
    this.vehicle,
    this.flat,
    this.permit,
    this.slot,
    this.validUntil,
    this.visitor,
    this.parkingRequestId,
    this.activeSession,
    this.paidParkingOffered = false,
    this.rates = const [],
    this.reasons = const [],
    this.warnings = const [],
    this.expiresAt,
  });

  final String verificationId;
  final String vehicleNumber;
  final VehicleType? vehicleType;
  final VerificationDecision decision;
  final VehicleCategory? category;
  final String summary;
  final VehicleRef? vehicle;
  final FlatRef? flat;
  final PermitRef? permit;
  final ParkingSlotRef? slot;
  final DateTime? validUntil;
  final VerificationVisitor? visitor;
  final String? parkingRequestId;
  final ParkingSession? activeSession;

  /// The guard may start a paid session with one of [rates] instead.
  final bool paidParkingOffered;
  final List<ParkingRate> rates;

  /// Why entry is denied or needs approval.
  final List<String> reasons;

  /// Restrictions to tell the driver (reserved area, time limits...).
  final List<String> warnings;
  final DateTime? expiresAt;

  bool get canEnter => decision == VerificationDecision.allowed;

  String get displayVehicleNumber => VehicleNumber.display(vehicleNumber);

  bool isExpiredAt(DateTime time) => expiresAt != null && time.isAfter(expiresAt!);
}

/// Records an entry after a verification.
@immutable
class VehicleEntryRequest {
  const VehicleEntryRequest({
    required this.verificationId,
    required this.vehicleNumber,
    required this.entryType,
    this.visitorId,
    this.parkingRequestId,
    this.rateId,
    this.slotId,
  });

  final String verificationId;
  final String vehicleNumber;
  final VehicleCategory entryType;
  final String? visitorId;
  final String? parkingRequestId;

  /// Required for paid entries.
  final String? rateId;
  final String? slotId;
}
