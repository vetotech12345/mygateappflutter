import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/app_spacing.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../core/widgets/async_value_view.dart';
import '../../../../core/widgets/inline_banner.dart';
import '../../../../core/widgets/layout.dart';
import '../../../../core/widgets/section_header.dart';
import '../../../../core/widgets/status_tone.dart';
import '../../../../shared/services/push/push_notification_service.dart';
import '../../../../shared/services/push/push_providers.dart';
import '../../../auth/application/auth_providers.dart';
import '../../../auth/domain/app_user.dart';
import '../../../notifications/application/notification_providers.dart';
import '../../../notifications/domain/app_notification.dart';
import '../../../notifications/presentation/notification_ui.dart';

class NotificationSettingsScreen extends ConsumerStatefulWidget {
  const NotificationSettingsScreen({super.key});

  @override
  ConsumerState<NotificationSettingsScreen> createState() => _NotificationSettingsScreenState();
}

class _NotificationSettingsScreenState extends ConsumerState<NotificationSettingsScreen> {
  bool _requesting = false;

  static const _residentTypes = [
    NotificationType.emergencyAlert,
    NotificationType.visitorApprovalRequest,
    NotificationType.visitorCheckedIn,
    NotificationType.deliveryArrival,
    NotificationType.domesticHelpArrival,
    NotificationType.kidExitUpdate,
    NotificationType.gatePassUpdate,
    NotificationType.complaintUpdate,
    NotificationType.announcement,
    NotificationType.poll,
    NotificationType.event,
    NotificationType.parkingUpdate,
  ];

  static const _guardTypes = [
    NotificationType.emergencyAlert,
    NotificationType.visitorApproved,
    NotificationType.visitorRejected,
    NotificationType.deliveryArrival,
    NotificationType.parkingUpdate,
  ];

  Future<void> _enablePush() async {
    setState(() => _requesting = true);
    final permission = await ref.read(deviceRegistrationProvider).register();
    if (!mounted) return;
    setState(() => _requesting = false);
    context.showMessage(switch (permission) {
      PushPermission.granted => 'Push notifications are on for this device.',
      PushPermission.denied => 'Notifications are blocked. Turn them on in your phone settings.',
      PushPermission.unsupported => 'Push notifications are not configured for this build.',
      PushPermission.notDetermined => 'Notification permission was not granted.',
    });
  }

  @override
  Widget build(BuildContext context) {
    final prefs = ref.watch(notificationPreferencesProvider);
    final role = ref.watch(currentUserProvider)?.role ?? UserRole.resident;
    final types = role == UserRole.guard ? _guardTypes : _residentTypes;
    final pushSupported = ref.watch(pushNotificationServiceProvider).isSupported;

    return Scaffold(
      appBar: AppBar(title: const Text('Notifications')),
      body: AsyncValueView<NotificationPreferences>(
        value: prefs,
        onRetry: () => ref.invalidate(notificationPreferencesProvider),
        data: (preferences) => ContentContainer(
          child: ListView(
            padding: AppSpacing.screenPadding,
            children: [
              if (!pushSupported)
                const InlineBanner(
                  title: 'Push notifications unavailable',
                  message: 'Firebase is not configured for this build. Notifications still appear in the in-app list.',
                  tone: StatusTone.warning,
                  icon: Icons.notifications_paused_outlined,
                )
              else
                InlineBanner(
                  title: 'Device notifications',
                  message: 'Allow notifications so you never miss someone at the gate.',
                  tone: StatusTone.info,
                  icon: Icons.notifications_active_outlined,
                  action: AppButton.tonal(label: 'Allow notifications', expand: false, isLoading: _requesting, onPressed: _enablePush),
                ),
              Gaps.xl,
              const SectionHeader(title: 'Notify me about'),
              Card(
                child: Column(
                  children: [
                    for (var i = 0; i < types.length; i++) ...[
                      if (i > 0) const Divider(),
                      _PreferenceTile(type: types[i], preferences: preferences),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PreferenceTile extends ConsumerWidget {
  const _PreferenceTile({required this.type, required this.preferences});

  final NotificationType type;
  final NotificationPreferences preferences;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mandatory = NotificationPreferences.mandatory.contains(type);
    return SwitchListTile(
      secondary: Icon(type.icon),
      title: Text(type.settingsLabel),
      subtitle: mandatory
          ? Text(type == NotificationType.emergencyAlert ? 'Always on — needed for your safety' : 'Always on — needed for gate approvals')
          : null,
      value: preferences.isEnabled(type),
      onChanged: mandatory
          ? null
          : (value) async {
              try {
                await ref.read(notificationPreferencesProvider.notifier).toggle(type, value);
              } catch (error) {
                if (context.mounted) context.showError(error);
              }
            },
    );
  }
}
