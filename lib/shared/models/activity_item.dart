import 'package:flutter/foundation.dart';

import '../../core/utils/json_reader.dart';

enum ActivityKind { visitor, delivery, staff, complaint, notice }

/// A row in the unified gate / society activity feed.
@immutable
class ActivityItem {
  const ActivityItem({
    required this.id,
    required this.kind,
    required this.title,
    required this.subtitle,
    required this.at,
    required this.referenceId,
    this.status,
  });

  factory ActivityItem.fromJson(Map<String, dynamic> json) => ActivityItem(
        id: json.reqString('id'),
        kind: enumFromWire(ActivityKind.values, json.optString('kind'), ActivityKind.visitor),
        title: json.reqString('title'),
        subtitle: json.optString('subtitle') ?? '',
        at: json.reqDate('at'),
        referenceId: json.reqString('referenceId'),
        status: json.optString('status'),
      );

  final String id;
  final ActivityKind kind;
  final String title;
  final String subtitle;
  final DateTime at;
  final String referenceId;

  /// Wire status of the referenced item (e.g. `CHECKED_IN`).
  final String? status;
}
