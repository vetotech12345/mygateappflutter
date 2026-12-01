import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../l10n/l10n.dart';
import '../../../app/router/app_router.dart';
import '../../../app/router/app_routes.dart';
import '../../../shared/services/live_refresh.dart';
import '../../../shared/services/push/push_notification_service.dart';
import '../../../shared/services/push/push_providers.dart';
import '../../auth/application/auth_providers.dart';
import '../../auth/domain/app_user.dart';
import '../application/notification_providers.dart';
import '../application/notification_routing.dart';
import '../domain/app_notification.dart';

/// App-level push integration:
/// * registers the device after sign-in,
/// * shows foreground messages as an in-app banner and refreshes data,
/// * deep-links to the relevant screen when a notification is opened.
class PushNotificationHandler extends ConsumerStatefulWidget {
  const PushNotificationHandler({super.key, required this.child, required this.messengerKey});

  final Widget child;
  final GlobalKey<ScaffoldMessengerState> messengerKey;

  @override
  ConsumerState<PushNotificationHandler> createState() => _PushNotificationHandlerState();
}

class _PushNotificationHandlerState extends ConsumerState<PushNotificationHandler> {
  final _subscriptions = <StreamSubscription<Object?>>[];
  PushMessage? _pendingOpen;

  @override
  void initState() {
    super.initState();
    final service = ref.read(pushNotificationServiceProvider);
    _subscriptions
      ..add(service.onForegroundMessage.listen(_onForegroundMessage))
      ..add(service.onMessageOpenedApp.listen(_openMessage))
      ..add(service.onTokenRefresh.listen((_) => _registerDevice()));
    unawaited(service.getInitialMessage().then((message) {
      if (message != null) _openMessage(message);
    }));

    ref.listenManual<AppUser?>(currentUserProvider, (previous, next) {
      if (next != null && previous?.id != next.id) {
        unawaited(_registerDevice());
        final pending = _pendingOpen;
        if (pending != null) {
          _pendingOpen = null;
          // Wait for the router to land on the dashboard first.
          WidgetsBinding.instance.addPostFrameCallback((_) => _openMessage(pending));
        }
      }
    }, fireImmediately: true);
  }

  @override
  void dispose() {
    for (final subscription in _subscriptions) {
      subscription.cancel();
    }
    super.dispose();
  }

  Future<void> _registerDevice() async {
    if (ref.read(currentUserProvider) == null) return;
    await ref.read(deviceRegistrationProvider).register();
  }

  void _onForegroundMessage(PushMessage message) {
    if (!mounted) return;
    ref.read(liveRefreshProvider.notifier).bump();
    final user = ref.read(currentUserProvider);
    if (user == null) return;
    if (message.isResidenceUpdate) {
      // A flat was approved or not: reload the profile so the app opens the
      // resident home (or shows the decision) without signing in again.
      unawaited(ref.read(authControllerProvider.notifier).refreshUser());
    }
    if (message.type == NotificationType.emergencyAlert) {
      // Emergencies take over the screen instead of waiting for a tap.
      unawaited(HapticFeedback.heavyImpact());
      _openMessage(message);
      return;
    }
    final messenger = widget.messengerKey.currentState;
    if (messenger == null) return;
    final theme = Theme.of(context);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        duration: const Duration(seconds: 6),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              message.title ?? context.l10n.newNotification,
              style: theme.snackBarTheme.contentTextStyle?.copyWith(fontWeight: FontWeight.w600),
            ),
            if (message.body != null && message.body!.isNotEmpty)
              Text(message.body!, maxLines: 2, overflow: TextOverflow.ellipsis),
          ],
        ),
        action: SnackBarAction(label: context.l10n.view, onPressed: () => _openMessage(message)),
      ));
  }

  void _openMessage(PushMessage message) {
    if (!mounted) return;
    final user = ref.read(currentUserProvider);
    if (user == null) {
      _pendingOpen = message;
      return;
    }
    final notificationId = message.notificationId;
    if (notificationId != null) {
      unawaited(ref.read(notificationRepositoryProvider).markRead(notificationId).catchError((Object _) {}));
    }
    ref.read(liveRefreshProvider.notifier).bump();
    if (message.isResidenceUpdate) {
      unawaited(ref.read(authControllerProvider.notifier).refreshUser());
    }
    final route = routeForNotification(message.type, message.referenceId, user.role,
            referenceType: message.referenceType) ??
        AppRoutes.notifications;
    unawaited(ref.read(routerProvider).push(route));
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
