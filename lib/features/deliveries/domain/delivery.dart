import 'package:flutter/foundation.dart';

import '../../../shared/models/paginated.dart';
import '../../../shared/models/society_refs.dart';
import '../../../shared/models/timeline_event.dart';

enum DeliveryStatus {
  /// Waiting for the resident (only when the category requires approval).
  pending,
  approved,
  rejected,

  /// Resident asked security to keep the parcel at the gate.
  leftAtGate,

  /// Agent is inside the premises.
  entered,

  /// Agent has left.
  completed,
  cancelled;

  bool get isFinal => this == rejected || this == leftAtGate || this == completed || this == cancelled;
}

@immutable
class Delivery {
  const Delivery({
    required this.id,
    required this.categoryCode,
    required this.company,
    required this.agentName,
    required this.flat,
    required this.status,
    required this.requestedAt,
    required this.requiresApproval,
    this.agentMobile,
    this.gate,
    this.decidedAt,
    this.entryAt,
    this.exitAt,
    this.packageCount = 1,
    this.notes,
    this.history = const [],
  });

  final String id;
  final String categoryCode;
  final String company;
  final String agentName;
  final String? agentMobile;
  final FlatRef flat;
  final GateRef? gate;
  final DeliveryStatus status;
  final DateTime requestedAt;

  /// Decided by backend rules for the category / society.
  final bool requiresApproval;
  final DateTime? decidedAt;
  final DateTime? entryAt;
  final DateTime? exitAt;
  final int packageCount;
  final String? notes;
  final List<TimelineEvent> history;

  Delivery copyWith({
    DeliveryStatus? status,
    DateTime? decidedAt,
    DateTime? entryAt,
    DateTime? exitAt,
    List<TimelineEvent>? history,
  }) {
    return Delivery(
      id: id,
      categoryCode: categoryCode,
      company: company,
      agentName: agentName,
      agentMobile: agentMobile,
      flat: flat,
      gate: gate,
      status: status ?? this.status,
      requestedAt: requestedAt,
      requiresApproval: requiresApproval,
      decidedAt: decidedAt ?? this.decidedAt,
      entryAt: entryAt ?? this.entryAt,
      exitAt: exitAt ?? this.exitAt,
      packageCount: packageCount,
      notes: notes,
      history: history ?? this.history,
    );
  }
}

enum DeliveryScope { pending, active, history }

@immutable
class DeliveryQuery {
  const DeliveryQuery({required this.scope, this.search, this.from, this.page = 0, this.size = 20});

  final DeliveryScope scope;
  final String? search;
  final DateTime? from;
  final int page;
  final int size;
}

@immutable
class NewDeliveryRequest {
  const NewDeliveryRequest({
    required this.categoryCode,
    required this.company,
    required this.agentName,
    required this.flatId,
    this.agentMobile,
    this.packageCount = 1,
    this.notes,
  });

  final String categoryCode;
  final String company;
  final String agentName;
  final String? agentMobile;
  final String flatId;
  final int packageCount;
  final String? notes;
}

abstract interface class DeliveryRepository {
  Future<Paginated<Delivery>> getDeliveries(DeliveryQuery query);
  Future<Delivery> getDelivery(String id);

  /// Guard registers a delivery. Backend decides whether approval is needed.
  Future<Delivery> create(NewDeliveryRequest request);

  Future<Delivery> approve(String id);
  Future<Delivery> reject(String id);
  Future<Delivery> leaveAtGate(String id);
  Future<Delivery> markEntry(String id);
  Future<Delivery> markExit(String id);
}
