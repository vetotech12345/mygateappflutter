import 'package:flutter/material.dart';

import '../../../l10n/l10n.dart';
import '../../../core/widgets/status_tone.dart';
import '../domain/app_notification.dart';

extension NotificationTypeUi on NotificationType {
  IconData get icon => switch (this) {
        NotificationType.visitorApprovalRequest => Icons.how_to_reg_outlined,
        NotificationType.visitorApproved => Icons.verified_outlined,
        NotificationType.visitorRejected => Icons.block_outlined,
        NotificationType.visitorCheckedIn => Icons.login_rounded,
        NotificationType.deliveryArrival => Icons.local_shipping_outlined,
        NotificationType.domesticHelpArrival => Icons.cleaning_services_outlined,
        NotificationType.complaintUpdate => Icons.build_circle_outlined,
        NotificationType.announcement => Icons.campaign_outlined,
        NotificationType.parkingUpdate => Icons.local_parking_rounded,
        NotificationType.emergencyAlert => Icons.emergency_share_rounded,
        NotificationType.emergencyAlertUpdate => Icons.health_and_safety_outlined,
        NotificationType.kidExitUpdate => Icons.child_care_outlined,
        NotificationType.gatePassUpdate => Icons.inventory_2_outlined,
        NotificationType.poll => Icons.poll_outlined,
        NotificationType.event => Icons.event_outlined,
        NotificationType.general => Icons.notifications_none_rounded,
      };

  StatusTone get tone => switch (this) {
        NotificationType.visitorApprovalRequest => StatusTone.warning,
        NotificationType.visitorApproved || NotificationType.visitorCheckedIn => StatusTone.success,
        NotificationType.visitorRejected => StatusTone.danger,
        NotificationType.deliveryArrival => StatusTone.info,
        NotificationType.domesticHelpArrival => StatusTone.highlight,
        NotificationType.complaintUpdate => StatusTone.primary,
        NotificationType.announcement => StatusTone.primary,
        NotificationType.parkingUpdate => StatusTone.info,
        NotificationType.emergencyAlert || NotificationType.emergencyAlertUpdate => StatusTone.danger,
        NotificationType.kidExitUpdate => StatusTone.highlight,
        NotificationType.gatePassUpdate => StatusTone.info,
        NotificationType.poll || NotificationType.event => StatusTone.primary,
        NotificationType.general => StatusTone.neutral,
      };

  String get settingsLabel => switch (this) {
        NotificationType.visitorApprovalRequest => CurrentStrings.value.notifTypeVisitorRequests,
        NotificationType.visitorApproved => CurrentStrings.value.notifTypeVisitorApproved,
        NotificationType.visitorRejected => CurrentStrings.value.notifTypeVisitorRejected,
        NotificationType.visitorCheckedIn => CurrentStrings.value.notifTypeVisitorEntered,
        NotificationType.deliveryArrival => CurrentStrings.value.notifTypeDeliveries,
        NotificationType.domesticHelpArrival => CurrentStrings.value.notifTypeDomesticHelp,
        NotificationType.complaintUpdate => CurrentStrings.value.notifTypeComplaints,
        NotificationType.announcement => CurrentStrings.value.notifTypeAnnouncements,
        NotificationType.parkingUpdate => CurrentStrings.value.notifTypeParking,
        NotificationType.emergencyAlert => CurrentStrings.value.notifTypeEmergency,
        NotificationType.emergencyAlertUpdate => CurrentStrings.value.notifTypeEmergencyUpdates,
        NotificationType.kidExitUpdate => CurrentStrings.value.notifTypeKidExit,
        NotificationType.gatePassUpdate => CurrentStrings.value.notifTypeGatePass,
        NotificationType.poll => CurrentStrings.value.notifTypePolls,
        NotificationType.event => CurrentStrings.value.notifTypeEvents,
        NotificationType.general => CurrentStrings.value.notifTypeOther,
      };
}
