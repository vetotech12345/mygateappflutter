import '../../../core/utils/json_reader.dart';
import '../../../shared/models/society_refs.dart';
import '../../parking/data/parking_json.dart';
import '../domain/vehicle.dart';
import '../domain/vehicle_number.dart';
import '../domain/vehicle_type.dart';

/// JSON mapping for `/vehicles` (see docs/PARKING_API_REQUIREMENTS.md, V1–V5).
abstract final class VehicleDto {
  static Vehicle fromJson(Map<String, dynamic> json) {
    final registration = json.optObject('registration') ?? const <String, dynamic>{};
    final society = json.optObject('society');
    return Vehicle(
      id: json.reqString('id'),
      registrationNumber: VehicleNumber.normalize(json.reqString('registrationNumber')),
      vehicleType: json.optVehicleType('vehicleType') ?? VehicleType.other,
      make: json.optString('make'),
      model: json.optString('model'),
      color: json.optString('color'),
      society: society == null ? null : SocietyRef.fromJson(society),
      flat: FlatRef.fromJson(json.reqObject('flat')),
      ownerName: json.optString('ownerName'),
      registration: VehicleRegistration(
        status: enumFromWire(
          VehicleRegistrationStatus.values,
          registration.optString('status') ?? json.optString('registrationStatus'),
          VehicleRegistrationStatus.pending,
        ),
        submittedAt: registration.optDate('submittedAt'),
        reviewedAt: registration.optDate('reviewedAt'),
        reviewedBy: registration.optString('reviewedBy'),
        remarks: registration.optString('remarks'),
      ),
      isActive: json.boolOr('active', true),
      assignedSlot: json.optSlotRef('assignedSlot'),
      createdAt: json.optDate('createdAt') ?? DateTime.now(),
      updatedAt: json.optDate('updatedAt'),
    );
  }

  static Map<String, dynamic> draftToJson(VehicleDraft draft) => {
        'registrationNumber': VehicleNumber.normalize(draft.registrationNumber),
        'vehicleType': enumToWire(draft.vehicleType),
        'make': _clean(draft.make),
        'model': _clean(draft.model),
        'color': _clean(draft.color),
        'flatId': draft.flatId,
        'submitForApproval': draft.submitForApproval,
      };

  /// Only changed fields are sent (PATCH semantics).
  static Map<String, dynamic> updateToJson(VehicleUpdate update) => {
        if (update.registrationNumber != null)
          'registrationNumber': VehicleNumber.normalize(update.registrationNumber),
        if (update.vehicleType != null) 'vehicleType': enumToWire(update.vehicleType!),
        if (update.make != null) 'make': update.make!.trim(),
        if (update.model != null) 'model': update.model!.trim(),
        if (update.color != null) 'color': update.color!.trim(),
        if (update.isActive != null) 'active': update.isActive,
      };

  static String? _clean(String? value) {
    final text = value?.trim() ?? '';
    return text.isEmpty ? null : text;
  }
}
