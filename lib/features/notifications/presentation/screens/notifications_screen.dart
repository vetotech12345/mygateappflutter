import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../l10n/l10n.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/paged_list_view.dart';
import '../../../../core/widgets/status_chip.dart';
import '../../../auth/application/auth_providers.dart';
import '../../application/notification_providers.dart';
import '../../application/notification_routing.dart';
import '../../domain/app_notification.dart';
import '../notification_ui.dart';

class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final value = ref.watch(notificationsProvider);
    final notifier = ref.read(notificationsProvider.notifier);
    final hasUnread = value.value?.items.any((n) => !n.isRead) ?? false;

    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.notificationsTitle),
        actions: [
          if (hasUnread)
            TextButton(
              onPressed: () async {
                try {
                  await notifier.markAllRead();
                } catch (error) {
                  if (context.mounted) context.showError(error);
                }
              },
              child: Text(context.l10n.markAllRead),
            ),
        ],
      ),
      body: PagedListView<AppNotification>(
        value: value,
        onLoadMore: notifier.loadMore,
        onRefresh: notifier.refresh,
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
        separator: const Divider(indent: AppSpacing.screen + AppSizes.avatarMd + AppSpacing.md),
        empty: EmptyState(
          icon: Icons.notifications_off_outlined,
          title: context.l10n.allCaughtUp,
          message: context.l10n.notificationsEmptyMessage,
        ),
        itemBuilder: (context, notification) => NotificationTile(
          notification: notification,
          onTap: () {
            notifier.markRead(notification).ignore();
            final user = ref.read(currentUserProvider);
            if (user == null) return;
            final route = routeForNotification(notification.type, notification.referenceId, user.role,
                referenceType: notification.referenceType);
            if (route != null) context.push(route);
          },
        ),
      ),
    );
  }
}

class NotificationTile extends StatelessWidget {
  const NotificationTile({super.key, required this.notification, required this.onTap});

  final AppNotification notification;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final unread = !notification.isRead;
    return Semantics(
      label: unread ? context.l10n.unreadNotification : null,
      child: InkWell(
        onTap: onTap,
        child: Container(
          color: unread ? theme.colorScheme.primaryContainer.withValues(alpha: 0.25) : null,
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.md),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ToneIcon(icon: notification.type.icon, tone: notification.type.tone),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      notification.title,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: unread ? FontWeight.w700 : FontWeight.w500,
                      ),
                    ),
                    if (notification.body.isNotEmpty) ...[
                      const SizedBox(height: AppSpacing.xxs),
                      Text(notification.body, style: theme.textTheme.bodyMedium, maxLines: 2, overflow: TextOverflow.ellipsis),
                    ],
                    const SizedBox(height: AppSpacing.xs),
                    Text(Formatters.relative(notification.createdAt), style: theme.textTheme.bodySmall),
                  ],
                ),
              ),
              if (unread)
                Container(
                  width: AppSizes.statusDot,
                  height: AppSizes.statusDot,
                  margin: const EdgeInsets.only(top: AppSpacing.sm, left: AppSpacing.sm),
                  decoration: BoxDecoration(color: theme.colorScheme.primary, shape: BoxShape.circle),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
