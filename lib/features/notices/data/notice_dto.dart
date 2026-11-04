import '../../../core/utils/json_reader.dart';
import '../domain/notice.dart';

/// ```json
/// { "id": "ntc_1001", "title": "...", "body": "...", "category": "MAINTENANCE",
///   "publishedAt": "...", "postedBy": "Society Office", "important": true, "read": false,
///   "audience": "All residents",
///   "attachments": [{ "name": "Schedule.pdf", "url": "https://...", "size": "240 KB" }] }
/// ```
abstract final class NoticeDto {
  static Notice fromJson(Map<String, dynamic> json) => Notice(
        id: json.reqString('id'),
        title: json.reqString('title'),
        body: json.optString('body') ?? '',
        categoryCode: json.optString('category') ?? 'GENERAL',
        publishedAt: json.reqDate('publishedAt'),
        postedBy: json.optString('postedBy') ?? 'Society Office',
        isImportant: json.boolOr('important', false),
        isRead: json.boolOr('read', false),
        audienceLabel: json.optString('audience'),
        attachments: json
            .objectList('attachments')
            .map((a) => NoticeAttachment(name: a.reqString('name'), url: a.reqString('url'), sizeLabel: a.optString('size')))
            .toList(),
      );
}
