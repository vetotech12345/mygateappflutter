import 'package:flutter/foundation.dart';

import '../../core/utils/json_reader.dart';

/// A single entry in a status history / activity timeline.
@immutable
class TimelineEvent {
  const TimelineEvent({required this.title, required this.at, this.description, this.actor, this.status});

  factory TimelineEvent.fromJson(Map<String, dynamic> json) => TimelineEvent(
        title: json.reqString('title'),
        at: json.reqDate('at'),
        description: json.optString('description'),
        actor: json.optString('actor'),
        status: json.optString('status'),
      );

  final String title;
  final DateTime at;
  final String? description;
  final String? actor;

  /// Wire status this event moved the item to (e.g. `APPROVED`), if any.
  final String? status;
}
