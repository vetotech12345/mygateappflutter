import '../../../core/utils/json_reader.dart';
import '../../../shared/models/society_refs.dart';
import '../../../shared/models/timeline_event.dart';
import '../domain/kid_exit_pass.dart';

/// ```json
/// { "id": "kxp_1", "flat": {...}, "child": { "memberId": "fm_2", "name": "Kabir Mehta" },
///   "validFrom": "...", "validUntil": "...", "status": "EXITED",
///   "createdBy": { "name": "Aarav Mehta", "mobile": "98..." }, "createdAt": "...",
///   "companion": null, "note": "Cricket practice",
///   "exitAt": "...", "exitGate": { "id": "gate_main", "name": "Main Gate" }, "exitRecordedBy": "Ramesh Yadav",
///   "returnAt": null, "returnRecordedBy": null, "history": [...] }
/// ```
abstract final class KidPassDto {
  static KidExitPass fromJson(Map<String, dynamic> json) {
    final child = json.reqObject('child');
    final createdBy = json.optObject('createdBy') ?? const {};
    final gate = json.optObject('exitGate');
    return KidExitPass(
      id: json.reqString('id'),
      flat: FlatRef.fromJson(json.reqObject('flat')),
      childMemberId: child.reqString('memberId'),
      childName: child.reqString('name'),
      validFrom: json.reqDate('validFrom'),
      validUntil: json.reqDate('validUntil'),
      status: enumFromWire(KidPassStatus.values, json.optString('status'), KidPassStatus.active),
      createdByName: createdBy.optString('name') ?? 'Resident',
      createdByMobile: createdBy.optString('mobile'),
      createdAt: json.optDate('createdAt') ?? json.reqDate('validFrom'),
      companion: json.optString('companion'),
      note: json.optString('note'),
      exitAt: json.optDate('exitAt'),
      exitGate: gate == null ? null : GateRef.fromJson(gate),
      exitRecordedBy: json.optString('exitRecordedBy'),
      returnAt: json.optDate('returnAt'),
      returnRecordedBy: json.optString('returnRecordedBy'),
      history: json.objectList('history').map(TimelineEvent.fromJson).toList(),
    );
  }

  static Map<String, dynamic> toJson(NewKidExitPass pass) => {
        'flatId': pass.flatId,
        'childMemberId': pass.childMemberId,
        'validFrom': pass.validFrom.toUtc().toIso8601String(),
        'validUntil': pass.validUntil.toUtc().toIso8601String(),
        if (pass.companion != null && pass.companion!.trim().isNotEmpty) 'companion': pass.companion!.trim(),
        if (pass.note != null && pass.note!.trim().isNotEmpty) 'note': pass.note!.trim(),
      };
}
