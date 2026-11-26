import '../../../core/utils/json_reader.dart';
import '../../../shared/models/society_refs.dart';
import '../../../shared/models/timeline_event.dart';
import '../domain/emergency_alert.dart';

/// ```json
/// { "id": "alr_1001", "category": "MEDICAL", "status": "ACKNOWLEDGED",
///   "flat": {...}, "raisedBy": { "name": "Aarav Mehta", "mobile": "98..." },
///   "raisedAt": "...", "note": "...",
///   "acknowledgedBy": { "name": "Ramesh Yadav", "mobile": "98..." }, "acknowledgedAt": "...",
///   "closedAt": null, "closingNote": null,
///   "notifiedFamily": ["Priya Mehta"], "history": [...] }
/// ```
abstract final class EmergencyAlertDto {
  static EmergencyAlert fromJson(Map<String, dynamic> json) {
    final raisedBy = json.optObject('raisedBy') ?? const {};
    final acknowledgedBy = json.optObject('acknowledgedBy');
    return EmergencyAlert(
      id: json.reqString('id'),
      category: enumFromWire(AlertCategory.values, json.optString('category'), AlertCategory.other),
      flat: FlatRef.fromJson(json.reqObject('flat')),
      raisedByName: raisedBy.optString('name') ?? 'Resident',
      raisedByMobile: raisedBy.optString('mobile'),
      raisedAt: json.reqDate('raisedAt'),
      status: enumFromWire(AlertStatus.values, json.optString('status'), AlertStatus.raised),
      note: json.optString('note'),
      acknowledgedBy: acknowledgedBy?.optString('name'),
      acknowledgedByMobile: acknowledgedBy?.optString('mobile'),
      acknowledgedAt: json.optDate('acknowledgedAt'),
      closedAt: json.optDate('closedAt'),
      closingNote: json.optString('closingNote'),
      notifiedFamily: json.stringList('notifiedFamily'),
      history: json.objectList('history').map(TimelineEvent.fromJson).toList(),
    );
  }

  static Map<String, dynamic> toJson(NewEmergencyAlert alert) => {
        'category': enumToWire(alert.category),
        'flatId': alert.flatId,
        if (alert.note != null && alert.note!.trim().isNotEmpty) 'note': alert.note!.trim(),
      };
}
