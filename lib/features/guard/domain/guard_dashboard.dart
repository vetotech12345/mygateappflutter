import 'package:flutter/foundation.dart';

import '../../../shared/models/activity_item.dart';
import '../../../shared/models/paginated.dart';
import '../../auth/domain/app_user.dart';

@immutable
class GuardDashboard {
  const GuardDashboard({
    required this.todayVisitorCount,
    required this.pendingApprovalCount,
    required this.approvedWaitingCount,
    required this.insideNowCount,
    required this.deliveriesTodayCount,
    required this.staffInsideCount,
    required this.recentActivity,
  });

  final int todayVisitorCount;
  final int pendingApprovalCount;

  /// Approved or pre-approved visitors not yet inside.
  final int approvedWaitingCount;
  final int insideNowCount;
  final int deliveriesTodayCount;
  final int staffInsideCount;
  final List<ActivityItem> recentActivity;
}

abstract interface class GuardRepository {
  Future<GuardDashboard> getDashboard();

  /// Starts or ends the guard's shift. Returns the refreshed user.
  Future<AppUser> setDuty({required bool onDuty});

  /// Gate activity for the guard's society.
  Future<Paginated<ActivityItem>> getActivity({ActivityKind? kind, int page = 0, int size = 20});
}
