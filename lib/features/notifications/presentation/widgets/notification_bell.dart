import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_routes.dart';
import '../../application/notification_providers.dart';

/// Bell icon with the unread count, opening the notification list.
class NotificationBell extends ConsumerWidget {
  const NotificationBell({super.key, this.color});

  final Color? color;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final count = ref.watch(unreadNotificationCountProvider).value ?? 0;
    return IconButton(
      tooltip: count > 0 ? 'Notifications, $count unread' : 'Notifications',
      color: color,
      onPressed: () => context.push(AppRoutes.notifications),
      icon: Badge.count(
        count: count,
        isLabelVisible: count > 0,
        child: Icon(count > 0 ? Icons.notifications_rounded : Icons.notifications_none_rounded, color: color),
      ),
    );
  }
}
