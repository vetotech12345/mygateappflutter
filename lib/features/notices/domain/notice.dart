import 'package:flutter/foundation.dart';

import '../../../shared/models/paginated.dart';

@immutable
class NoticeAttachment {
  const NoticeAttachment({required this.name, required this.url, this.sizeLabel});

  final String name;
  final String url;
  final String? sizeLabel;
}

@immutable
class Notice {
  const Notice({
    required this.id,
    required this.title,
    required this.body,
    required this.categoryCode,
    required this.publishedAt,
    required this.postedBy,
    this.isImportant = false,
    this.isRead = false,
    this.attachments = const [],
    this.audienceLabel,
  });

  final String id;
  final String title;
  final String body;
  final String categoryCode;
  final DateTime publishedAt;
  final String postedBy;
  final bool isImportant;

  /// Read state for the current user.
  final bool isRead;
  final List<NoticeAttachment> attachments;

  /// e.g. "All residents", "Tower A".
  final String? audienceLabel;

  Notice copyWith({bool? isRead}) => Notice(
        id: id,
        title: title,
        body: body,
        categoryCode: categoryCode,
        publishedAt: publishedAt,
        postedBy: postedBy,
        isImportant: isImportant,
        isRead: isRead ?? this.isRead,
        attachments: attachments,
        audienceLabel: audienceLabel,
      );
}

abstract interface class NoticeRepository {
  /// Only notices for the user's society / audience are returned.
  Future<Paginated<Notice>> getNotices({String? categoryCode, bool unreadOnly = false, int page = 0, int size = 20});
  Future<Notice> getNotice(String id);
  Future<void> markRead(String id);
}
