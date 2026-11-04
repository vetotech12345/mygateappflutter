import '../../../core/utils/json_reader.dart';
import '../../../shared/models/society_refs.dart';
import '../../../shared/models/timeline_event.dart';
import '../domain/complaint.dart';

/// ```json
/// { "id": "cmp_1001", "ticketNumber": "CMP-1042", "category": "LIFT", "title": "...",
///   "description": "...", "attachments": ["https://..."], "createdAt": "...",
///   "updatedAt": "...", "status": "IN_PROGRESS", "adminRemarks": "...",
///   "flat": {...}, "history": [...] }
/// ```
abstract final class ComplaintDto {
  static Complaint fromJson(Map<String, dynamic> json) => Complaint(
        id: json.reqString('id'),
        ticketNumber: json.optString('ticketNumber') ?? json.reqString('id'),
        categoryCode: json.optString('category') ?? 'OTHER',
        title: json.reqString('title'),
        description: json.optString('description') ?? '',
        createdAt: json.reqDate('createdAt'),
        updatedAt: json.optDate('updatedAt') ?? json.reqDate('createdAt'),
        status: enumFromWire(ComplaintStatus.values, json.optString('status'), ComplaintStatus.open),
        flat: FlatRef.fromJson(json.reqObject('flat')),
        attachments: json.stringList('attachments'),
        adminRemarks: json.optString('adminRemarks'),
        history: json.objectList('history').map(TimelineEvent.fromJson).toList(),
      );

  static Map<String, dynamic> toJson(NewComplaint complaint) => {
        'category': complaint.categoryCode,
        'title': complaint.title,
        'description': complaint.description,
        'flatId': complaint.flatId,
      };
}
