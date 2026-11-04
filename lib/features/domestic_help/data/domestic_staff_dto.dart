import '../../../core/utils/json_reader.dart';
import '../../../shared/models/society_refs.dart';
import '../domain/domestic_staff.dart';

/// ```json
/// { "id": "stf_1", "name": "Sunita Devi", "mobile": "9123456780", "category": "MAID",
///   "photoUrl": null, "assignedFlats": [...], "inside": true, "lastCheckInAt": "...",
///   "lastCheckOutAt": "...", "workingSince": "2023-04-01", "passNumber": "GR-S-1021" }
/// ```
abstract final class DomesticStaffDto {
  static DomesticStaff fromJson(Map<String, dynamic> json) => DomesticStaff(
        id: json.reqString('id'),
        name: json.reqString('name'),
        mobile: json.optString('mobile') ?? '',
        categoryCode: json.optString('category') ?? 'OTHER',
        assignedFlats: json.objectList('assignedFlats').map(FlatRef.fromJson).toList(),
        isInside: json.boolOr('inside', false),
        photoUrl: json.optString('photoUrl'),
        lastCheckInAt: json.optDate('lastCheckInAt'),
        lastCheckOutAt: json.optDate('lastCheckOutAt'),
        workingSince: json.optDate('workingSince'),
        passNumber: json.optString('passNumber'),
      );

  /// `{ "id": "att_1", "staffId": "stf_1", "staffName": "...", "category": "MAID",
  ///    "checkInAt": "...", "checkOutAt": null, "gate": {...}, "recordedBy": "..." }`
  static AttendanceRecord attendanceFromJson(Map<String, dynamic> json) {
    final gate = json.optObject('gate');
    return AttendanceRecord(
      id: json.reqString('id'),
      staffId: json.reqString('staffId'),
      staffName: json.optString('staffName') ?? '',
      categoryCode: json.optString('category') ?? 'OTHER',
      checkInAt: json.reqDate('checkInAt'),
      checkOutAt: json.optDate('checkOutAt'),
      gate: gate == null ? null : GateRef.fromJson(gate),
      recordedBy: json.optString('recordedBy'),
    );
  }

  static Map<String, dynamic> queryToParams(StaffQuery query) => {
        'q': query.search,
        'presence': query.presence == StaffPresence.all ? null : enumToWire(query.presence),
        'category': query.categoryCode,
        'page': query.page,
        'size': query.size,
      };
}
