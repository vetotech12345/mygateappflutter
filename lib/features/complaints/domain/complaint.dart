import 'package:flutter/foundation.dart';

import '../../../shared/models/paginated.dart';
import '../../../shared/models/society_refs.dart';
import '../../../shared/models/timeline_event.dart';

enum ComplaintStatus {
  open,
  inProgress,
  resolved,
  closed;

  int get step => index;
}

@immutable
class Complaint {
  const Complaint({
    required this.id,
    required this.ticketNumber,
    required this.categoryCode,
    required this.title,
    required this.description,
    required this.createdAt,
    required this.updatedAt,
    required this.status,
    required this.flat,
    this.attachments = const [],
    this.adminRemarks,
    this.history = const [],
  });

  final String id;
  final String ticketNumber;
  final String categoryCode;
  final String title;
  final String description;
  final DateTime createdAt;
  final DateTime updatedAt;
  final ComplaintStatus status;
  final FlatRef flat;

  /// Image URLs (or local paths in mock mode).
  final List<String> attachments;
  final String? adminRemarks;
  final List<TimelineEvent> history;

  Complaint copyWith({
    ComplaintStatus? status,
    DateTime? updatedAt,
    String? adminRemarks,
    List<TimelineEvent>? history,
  }) {
    return Complaint(
      id: id,
      ticketNumber: ticketNumber,
      categoryCode: categoryCode,
      title: title,
      description: description,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      status: status ?? this.status,
      flat: flat,
      attachments: attachments,
      adminRemarks: adminRemarks ?? this.adminRemarks,
      history: history ?? this.history,
    );
  }
}

@immutable
class NewComplaint {
  const NewComplaint({
    required this.categoryCode,
    required this.title,
    required this.description,
    required this.flatId,
    this.imagePath,
  });

  final String categoryCode;
  final String title;
  final String description;
  final String flatId;
  final String? imagePath;
}

abstract interface class ComplaintRepository {
  Future<Paginated<Complaint>> getComplaints({ComplaintStatus? status, int page = 0, int size = 20});
  Future<Complaint> getComplaint(String id);
  Future<Complaint> create(NewComplaint complaint);
}
