import 'package:flutter/foundation.dart';

import '../../../shared/models/activity_item.dart';
import '../../../shared/models/paginated.dart';
import '../../deliveries/domain/delivery.dart';
import '../../notices/domain/notice.dart';
import '../../visitors/domain/visitor.dart';

@immutable
class ResidentDashboard {
  const ResidentDashboard({
    required this.pendingVisitors,
    required this.pendingDeliveries,
    required this.todayVisitorCount,
    required this.insideNowCount,
    required this.todayDeliveryCount,
    required this.staffInsideCount,
    required this.openComplaintCount,
    required this.unreadNoticeCount,
    required this.latestNotices,
    required this.recentActivity,
  });

  final List<Visitor> pendingVisitors;
  final List<Delivery> pendingDeliveries;
  final int todayVisitorCount;
  final int insideNowCount;
  final int todayDeliveryCount;
  final int staffInsideCount;
  final int openComplaintCount;
  final int unreadNoticeCount;
  final List<Notice> latestNotices;
  final List<ActivityItem> recentActivity;
}

abstract interface class ResidentRepository {
  Future<ResidentDashboard> getDashboard();

  /// Unified activity feed for the resident's flats.
  Future<Paginated<ActivityItem>> getActivity({ActivityKind? kind, int page = 0, int size = 20});
}
