import '../../../core/utils/json_reader.dart';
import '../../../shared/models/society_refs.dart';
import '../../vehicles/domain/vehicle.dart';
import '../../vehicles/domain/vehicle_number.dart';
import '../../vehicles/domain/vehicle_type.dart';
import '../domain/parking_common.dart';

/// JSON readers for fragments shared by the vehicle and parking DTOs. Field
/// names follow docs/PARKING_API_REQUIREMENTS.md.
extension ParkingJsonReader on Map<String, dynamic> {
  /// `{ "amount": "120.00", "currency": "INR" }`, or a bare number.
  Money? optMoney(String key) {
    final value = this[key];
    if (value == null) return null;
    if (value is Map) {
      final map = asJsonObject(value);
      return Money.parse(map['amount'], currency: map.optString('currency') ?? 'INR');
    }
    return Money.parse(value);
  }

  Money moneyOrZero(String key) => optMoney(key) ?? const Money.zero();

  VehicleType? optVehicleType(String key) => enumFromWireOrNull(VehicleType.values, optString(key));

  Set<VehicleType> vehicleTypes(String key) =>
      stringList(key).map((t) => enumFromWireOrNull(VehicleType.values, t)).whereType<VehicleType>().toSet();

  FlatRef? optFlat(String key) {
    final json = optObject(key);
    return json == null ? null : FlatRef.fromJson(json);
  }

  GateRef? optGate(String key) {
    final json = optObject(key);
    return json == null ? null : GateRef.fromJson(json);
  }

  ParkingAreaRef? optAreaRef(String key) {
    final json = optObject(key);
    return json == null ? null : ParkingJson.areaRef(json);
  }

  ParkingSlotRef? optSlotRef(String key) {
    final json = optObject(key);
    return json == null ? null : ParkingJson.slotRef(json);
  }

  PermitRef? optPermitRef(String key) {
    final json = optObject(key);
    return json == null ? null : ParkingJson.permitRef(json);
  }

  VehicleRef? optVehicleRef(String key) {
    final json = optObject(key);
    return json == null ? null : ParkingJson.vehicleRef(json);
  }
}

abstract final class ParkingJson {
  static ParkingAreaRef areaRef(Map<String, dynamic> json) =>
      ParkingAreaRef(id: json.reqString('id'), name: json.reqString('name'), level: json.optString('level'));

  static ParkingSlotRef slotRef(Map<String, dynamic> json) {
    final area = json.optAreaRef('area');
    return ParkingSlotRef(
      id: json.reqString('id'),
      number: json.reqString('number'),
      area: area ?? const ParkingAreaRef(id: '', name: 'Parking'),
      vehicleTypes: json.vehicleTypes('vehicleTypes'),
    );
  }

  static PermitRef permitRef(Map<String, dynamic> json) => PermitRef(
        id: json.reqString('id'),
        permitNumber: json.reqString('permitNumber'),
        type: enumFromWireOrNull(PermitType.values, json.optString('type')),
        status: enumFromWireOrNull(PermitStatus.values, json.optString('status')),
        validUntil: json.optDate('validUntil'),
      );

  static VehicleRef vehicleRef(Map<String, dynamic> json) => VehicleRef(
        id: json.reqString('id'),
        registrationNumber: VehicleNumber.normalize(json.reqString('registrationNumber')),
        vehicleType: json.optVehicleType('vehicleType') ?? VehicleType.other,
        make: json.optString('make'),
        model: json.optString('model'),
        color: json.optString('color'),
      );

  static String? date(DateTime? value) => value?.toUtc().toIso8601String();
}
