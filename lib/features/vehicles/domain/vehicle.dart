import 'package:flutter/foundation.dart';

import '../../../shared/models/paginated.dart';
import '../../../shared/models/society_refs.dart';
import '../../parking/domain/parking_common.dart';
import 'vehicle_number.dart';
import 'vehicle_type.dart';

/// Society-office review of a vehicle's ownership and registration.
enum VehicleRegistrationStatus {
  /// Saved by the resident but not yet sent for approval.
  notSubmitted,
  pending,
  approved,
  rejected,

  /// Approval withdrawn by the society (for example after a rule violation).
  suspended,
}

@immutable
class VehicleRegistration {
  const VehicleRegistration({required this.status, this.submittedAt, this.reviewedAt, this.reviewedBy, this.remarks});

  final VehicleRegistrationStatus status;
  final DateTime? submittedAt;
  final DateTime? reviewedAt;
  final String? reviewedBy;

  /// Reason given by the society office (rejection or suspension).
  final String? remarks;

  VehicleRegistration copyWith({
    VehicleRegistrationStatus? status,
    DateTime? submittedAt,
    DateTime? reviewedAt,
    String? reviewedBy,
    String? remarks,
    bool clearReview = false,
  }) {
    return VehicleRegistration(
      status: status ?? this.status,
      submittedAt: submittedAt ?? this.submittedAt,
      reviewedAt: clearReview ? null : (reviewedAt ?? this.reviewedAt),
      reviewedBy: clearReview ? null : (reviewedBy ?? this.reviewedBy),
      remarks: clearReview ? null : (remarks ?? this.remarks),
    );
  }
}

/// Small vehicle summary embedded in allocations, requests and sessions.
@immutable
class VehicleRef {
  const VehicleRef({
    required this.id,
    required this.registrationNumber,
    required this.vehicleType,
    this.make,
    this.model,
    this.color,
  });

  final String id;

  /// Normalised number, e.g. `MH12AB1234`.
  final String registrationNumber;
  final VehicleType vehicleType;
  final String? make;
  final String? model;
  final String? color;

  String get displayNumber => VehicleNumber.display(registrationNumber);

  /// "White Hyundai Creta".
  String get description => describeVehicle(color: color, make: make, model: model);

  @override
  bool operator ==(Object other) => other is VehicleRef && other.id == id;

  @override
  int get hashCode => id.hashCode;
}

String describeVehicle({String? color, String? make, String? model}) =>
    [color, make, model].whereType<String>().where((part) => part.trim().isNotEmpty).join(' ');

/// A vehicle registered to a resident's flat.
@immutable
class Vehicle {
  const Vehicle({
    required this.id,
    required this.registrationNumber,
    required this.vehicleType,
    required this.flat,
    required this.registration,
    required this.createdAt,
    this.make,
    this.model,
    this.color,
    this.society,
    this.ownerName,
    this.isActive = true,
    this.assignedSlot,
    this.updatedAt,
  });

  final String id;
  final String registrationNumber;
  final VehicleType vehicleType;
  final String? make;
  final String? model;
  final String? color;
  final SocietyRef? society;
  final FlatRef flat;
  final String? ownerName;
  final VehicleRegistration registration;

  /// Inactive vehicles are kept for history but cannot enter or hold a slot.
  final bool isActive;
  final ParkingSlotRef? assignedSlot;
  final DateTime createdAt;
  final DateTime? updatedAt;

  VehicleRegistrationStatus get status => registration.status;

  bool get isApproved => isActive && status == VehicleRegistrationStatus.approved;

  bool get canSubmitForApproval =>
      isActive && (status == VehicleRegistrationStatus.notSubmitted || status == VehicleRegistrationStatus.rejected);

  String get displayNumber => VehicleNumber.display(registrationNumber);

  String get description => describeVehicle(color: color, make: make, model: model);

  VehicleRef toRef() => VehicleRef(
        id: id,
        registrationNumber: registrationNumber,
        vehicleType: vehicleType,
        make: make,
        model: model,
        color: color,
      );

  Vehicle copyWith({
    String? registrationNumber,
    VehicleType? vehicleType,
    String? make,
    String? model,
    String? color,
    VehicleRegistration? registration,
    bool? isActive,
    ParkingSlotRef? assignedSlot,
    bool clearSlot = false,
    DateTime? updatedAt,
  }) {
    return Vehicle(
      id: id,
      registrationNumber: registrationNumber ?? this.registrationNumber,
      vehicleType: vehicleType ?? this.vehicleType,
      make: make ?? this.make,
      model: model ?? this.model,
      color: color ?? this.color,
      society: society,
      flat: flat,
      ownerName: ownerName,
      registration: registration ?? this.registration,
      isActive: isActive ?? this.isActive,
      assignedSlot: clearSlot ? null : (assignedSlot ?? this.assignedSlot),
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

/// New vehicle submitted by a resident.
@immutable
class VehicleDraft {
  const VehicleDraft({
    required this.registrationNumber,
    required this.vehicleType,
    required this.flatId,
    this.make,
    this.model,
    this.color,
    this.submitForApproval = true,
  });

  final String registrationNumber;
  final VehicleType vehicleType;
  final String flatId;
  final String? make;
  final String? model;
  final String? color;

  /// Send to the society office right away instead of saving a draft.
  final bool submitForApproval;
}

/// Changes to a vehicle. `null` fields are left unchanged.
@immutable
class VehicleUpdate {
  const VehicleUpdate({this.registrationNumber, this.vehicleType, this.make, this.model, this.color, this.isActive});

  final String? registrationNumber;
  final VehicleType? vehicleType;
  final String? make;
  final String? model;
  final String? color;
  final bool? isActive;

  /// Changing the number or type of an approved vehicle sends it back for
  /// approval (backend rule; the form warns before saving).
  bool changesIdentityOf(Vehicle vehicle) =>
      (registrationNumber != null && VehicleNumber.normalize(registrationNumber) != vehicle.registrationNumber) ||
      (vehicleType != null && vehicleType != vehicle.vehicleType);
}

abstract interface class VehicleRepository {
  /// Vehicles of the caller's flats in the current society.
  Future<Paginated<Vehicle>> getVehicles({String? search, int page = 0, int size = 20});

  Future<Vehicle> getVehicle(String id);

  /// Registers a vehicle. Ownership is verified by the society office, never
  /// by the app.
  Future<Vehicle> create(VehicleDraft draft);

  Future<Vehicle> update(String id, VehicleUpdate update);

  /// Sends a draft or rejected vehicle for approval.
  Future<Vehicle> submitForApproval(String id);
}
