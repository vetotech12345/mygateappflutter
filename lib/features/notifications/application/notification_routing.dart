import '../../../app/router/app_routes.dart';
import '../../auth/domain/app_user.dart';
import '../domain/app_notification.dart';

/// Detail screen to open for a notification, or `null` when there is none
/// for this role.
String? routeForNotification(NotificationType type, String? referenceId, UserRole role) {
  final id = referenceId;
  if (id == null || id.isEmpty) return null;
  final isGuard = role == UserRole.guard;
  return switch (type) {
    NotificationType.visitorApprovalRequest ||
    NotificationType.visitorApproved ||
    NotificationType.visitorRejected ||
    NotificationType.visitorCheckedIn =>
      AppRoutes.visitorFor(role, id),
    NotificationType.deliveryArrival => AppRoutes.deliveryFor(role, id),
    NotificationType.domesticHelpArrival => AppRoutes.staffFor(role, id),
    NotificationType.complaintUpdate => isGuard ? null : AppRoutes.residentComplaint(id),
    NotificationType.announcement => isGuard ? null : AppRoutes.residentNotice(id),
    // The reference may be a vehicle, request, permit, session or payment, so
    // open the parking hub, which lists all of them with their latest state.
    NotificationType.parkingUpdate => isGuard ? AppRoutes.guardParking : AppRoutes.residentParking,
    NotificationType.emergencyAlert || NotificationType.emergencyAlertUpdate => AppRoutes.alertFor(role, id),
    NotificationType.kidExitUpdate => AppRoutes.kidPassFor(role, id),
    NotificationType.gatePassUpdate => AppRoutes.gatePassFor(role, id),
    NotificationType.poll => isGuard ? null : AppRoutes.residentPoll(id),
    NotificationType.event => isGuard ? null : AppRoutes.residentEvent(id),
    NotificationType.amenityBooking => isGuard ? null : AppRoutes.residentAmenityBooking(id),
    NotificationType.maintenanceBill => isGuard ? null : AppRoutes.residentBill(id),
    NotificationType.general => null,
  };
}
