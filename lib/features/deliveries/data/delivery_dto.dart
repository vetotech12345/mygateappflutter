import '../../../core/utils/json_reader.dart';
import '../../../shared/models/society_refs.dart';
import '../../../shared/models/timeline_event.dart';
import '../domain/delivery.dart';

/// ```json
/// { "id": "dlv_1001", "category": "FOOD", "company": "QuickBite", "agentName": "Arjun",
///   "agentMobile": "9000011111", "flat": {...}, "gate": {...}, "status": "PENDING",
///   "requestedAt": "...", "requiresApproval": true, "decidedAt": null, "entryAt": null,
///   "exitAt": null, "packageCount": 1, "notes": null, "history": [...] }
/// ```
abstract final class DeliveryDto {
  static Delivery fromJson(Map<String, dynamic> json) {
    final gate = json.optObject('gate');
    return Delivery(
      id: json.reqString('id'),
      categoryCode: json.optString('category') ?? 'OTHER',
      company: json.optString('company') ?? 'Delivery',
      agentName: json.optString('agentName') ?? 'Delivery agent',
      agentMobile: json.optString('agentMobile'),
      flat: FlatRef.fromJson(json.reqObject('flat')),
      gate: gate == null ? null : GateRef.fromJson(gate),
      status: enumFromWire(DeliveryStatus.values, json.optString('status'), DeliveryStatus.pending),
      requestedAt: json.reqDate('requestedAt'),
      requiresApproval: json.boolOr('requiresApproval', true),
      decidedAt: json.optDate('decidedAt'),
      entryAt: json.optDate('entryAt'),
      exitAt: json.optDate('exitAt'),
      packageCount: json.intOr('packageCount', 1),
      notes: json.optString('notes'),
      history: json.objectList('history').map(TimelineEvent.fromJson).toList(),
    );
  }

  static Map<String, dynamic> requestToJson(NewDeliveryRequest request) => {
        'category': request.categoryCode,
        'company': request.company,
        'agentName': request.agentName,
        'agentMobile': request.agentMobile,
        'flatId': request.flatId,
        'packageCount': request.packageCount,
        'notes': request.notes,
      };

  static Map<String, dynamic> queryToParams(DeliveryQuery query) => {
        'scope': enumToWire(query.scope),
        'q': query.search,
        'from': query.from?.toUtc().toIso8601String(),
        'page': query.page,
        'size': query.size,
      };
}
