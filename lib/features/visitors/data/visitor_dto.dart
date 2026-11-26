import '../../../core/utils/json_reader.dart';
import '../../../shared/models/society_refs.dart';
import '../../../shared/models/timeline_event.dart';
import '../domain/visitor.dart';
import '../domain/visitor_repository.dart';

/// JSON mapping for visitors. Field names are a proposal; adjust here once the
/// Spring Boot DTOs are final.
///
/// ```json
/// {
///   "id": "vis_1001", "name": "Vikram Iyer", "mobile": "9822011122", "type": "GUEST",
///   "photoUrl": null, "flat": {"id": "flat_A_1204", "tower": "A", "number": "1204"},
///   "gate": {"id": "gate_main", "name": "Main Gate"}, "purpose": "Family visit",
///   "status": "PENDING", "requestedAt": "...", "decidedAt": null, "decidedBy": null,
///   "rejectionReason": null, "entryAt": null, "exitAt": null, "vehicleNumber": null,
///   "createdBy": "Ramesh Yadav", "passCode": null, "validFrom": null, "validUntil": null,
///   "guestCount": 1, "history": [{"title": "...", "at": "...", "actor": "...", "status": "PENDING"}]
/// }
/// ```
abstract final class VisitorDto {
  static Visitor fromJson(Map<String, dynamic> json) {
    final gate = json.optObject('gate');
    return Visitor(
      id: json.reqString('id'),
      name: json.reqString('name'),
      mobile: json.optString('mobile') ?? '',
      typeCode: json.optString('type') ?? 'OTHER',
      flat: FlatRef.fromJson(json.reqObject('flat')),
      purpose: json.optString('purpose') ?? '',
      requestedAt: json.reqDate('requestedAt'),
      status: enumFromWire(VisitorStatus.values, json.optString('status'), VisitorStatus.pending),
      photoUrl: json.optString('photoUrl'),
      gate: gate == null ? null : GateRef.fromJson(gate),
      decidedAt: json.optDate('decidedAt'),
      decidedBy: json.optString('decidedBy'),
      rejectionReason: json.optString('rejectionReason'),
      entryAt: json.optDate('entryAt'),
      exitAt: json.optDate('exitAt'),
      vehicleNumber: json.optString('vehicleNumber'),
      createdBy: json.optString('createdBy'),
      passCode: json.optString('passCode'),
      validFrom: json.optDate('validFrom'),
      validUntil: json.optDate('validUntil'),
      guestCount: json.intOr('guestCount', 1),
      history: json.objectList('history').map(TimelineEvent.fromJson).toList(),
    );
  }

  static Map<String, dynamic> requestToJson(NewVisitorRequest request) => {
        'name': request.name,
        'mobile': request.mobile,
        'type': request.typeCode,
        'flatId': request.flatId,
        'purpose': request.purpose,
        'vehicleNumber': request.vehicleNumber,
      };

  static Map<String, dynamic> inviteToJson(VisitorInvite invite) => {
        'name': invite.name,
        'mobile': invite.mobile,
        'type': invite.typeCode,
        'flatId': invite.flatId,
        'purpose': invite.purpose,
        'validFrom': invite.validFrom.toUtc().toIso8601String(),
        'validUntil': invite.validUntil.toUtc().toIso8601String(),
        'guestCount': invite.guestCount,
        'vehicleNumber': invite.vehicleNumber,
      };

  static Map<String, dynamic> queryToParams(VisitorQuery query) => {
        'scope': enumToWire(query.scope),
        'status': query.status == null ? null : enumToWire(query.status!),
        'q': query.search,
        'from': query.from?.toUtc().toIso8601String(),
        'type': query.typeCode,
        'page': query.page,
        'size': query.size,
      };
}
