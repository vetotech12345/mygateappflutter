import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../l10n/l10n.dart';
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
import '../../../amenities/application/amenity_providers.dart';
import '../../../auth/application/auth_providers.dart';
import '../../../auth/domain/app_user.dart';
import '../../../billing/application/bill_providers.dart';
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
      PushPermission.granted => CurrentStrings.value.pushOn,
      PushPermission.denied => CurrentStrings.value.pushBlocked,
      PushPermission.unsupported => CurrentStrings.value.pushUnsupported,
      PushPermission.notDetermined => CurrentStrings.value.pushNotGranted,
    });
  }

  @override
  Widget build(BuildContext context) {
    final prefs = ref.watch(notificationPreferencesProvider);
    final role = ref.watch(currentUserProvider)?.role ?? UserRole.resident;
    final types = role == UserRole.guard
        ? _guardTypes
        : [
            ..._residentTypes,
            if (ref.watch(amenitiesAvailableProvider)) NotificationType.amenityBooking,
            if (ref.watch(billsAvailableProvider)) NotificationType.maintenanceBill,
          ];
    final pushSupported = ref.watch(pushNotificationServiceProvider).isSupported;

    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.notificationsTitle)),
      body: AsyncValueView<NotificationPreferences>(
        value: prefs,
        onRetry: () => ref.invalidate(notificationPreferencesProvider),
        data: (preferences) => ContentContainer(
          child: ListView(
            padding: AppSpacing.screenPadding,
            children: [
              if (!pushSupported)
                InlineBanner(
                  title: context.l10n.pushUnavailable,
                  message: context.l10n.pushUnavailableMessage,
                  tone: StatusTone.warning,
                  icon: Icons.notifications_paused_outlined,
                )
              else
                InlineBanner(
                  title: context.l10n.deviceNotifications,
                  message: context.l10n.allowNotificationsMessage,
                  tone: StatusTone.info,
                  icon: Icons.notifications_active_outlined,
                  action: AppButton.tonal(label: context.l10n.allowNotifications, expand: false, isLoading: _requesting, onPressed: _enablePush),
                ),
              Gaps.xl,
              SectionHeader(title: context.l10n.notifyMeAbout),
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
          ? Text(type == NotificationType.emergencyAlert ? context.l10n.alwaysOnSafety : context.l10n.alwaysOnApprovals)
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
