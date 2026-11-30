import 'package:flutter_test/flutter_test.dart';
import 'package:society_app/app/router/app_routes.dart';
import 'package:society_app/features/auth/domain/app_user.dart';
import 'package:society_app/features/notifications/application/notification_routing.dart';
import 'package:society_app/features/notifications/domain/app_notification.dart';
import 'package:society_app/shared/services/push/push_notification_service.dart';

void main() {
  test('visitor notifications open the role-specific visitor screen', () {
    expect(routeForNotification(NotificationType.visitorApprovalRequest, 'v1', UserRole.resident), AppRoutes.residentVisitor('v1'));
    expect(routeForNotification(NotificationType.visitorApproved, 'v1', UserRole.guard), AppRoutes.guardVisitor('v1'));
  });

  test('resident-only notifications are not routed for guards', () {
    expect(routeForNotification(NotificationType.complaintUpdate, 'c1', UserRole.resident), AppRoutes.residentComplaint('c1'));
    expect(routeForNotification(NotificationType.complaintUpdate, 'c1', UserRole.guard), isNull);
    expect(routeForNotification(NotificationType.announcement, 'n1', UserRole.guard), isNull);
  });

  test('amenity booking and bill notifications open the booking and the bill', () {
    expect(routeForNotification(NotificationType.amenityBooking, 'ab1', UserRole.resident),
        AppRoutes.residentAmenityBooking('ab1'));
    expect(routeForNotification(NotificationType.maintenanceBill, 'b1', UserRole.resident), AppRoutes.residentBill('b1'));
    expect(routeForNotification(NotificationType.maintenanceBill, 'b1', UserRole.guard), isNull);
    expect(PushMessage.fromData(data: {'type': 'AMENITY_BOOKING'}).type, NotificationType.amenityBooking);
    expect(PushMessage.fromData(data: {'type': 'MAINTENANCE_BILL'}).type, NotificationType.maintenanceBill);
  });

  test('missing reference ids fall back to no route', () {
    expect(routeForNotification(NotificationType.deliveryArrival, null, UserRole.resident), isNull);
  });

  test('FCM data payload is parsed into a push message', () {
    final message = PushMessage.fromData(
      title: 'Visitor at gate',
      body: 'Tap to approve',
      data: {'type': 'VISITOR_APPROVAL_REQUEST', 'referenceId': 'vis_1', 'notificationId': 'ntf_9'},
    );
    expect(message.type, NotificationType.visitorApprovalRequest);
    expect(message.referenceId, 'vis_1');
    expect(message.notificationId, 'ntf_9');
    expect(PushMessage.fromData(data: {'type': 'SOMETHING_NEW'}).type, NotificationType.general);
  });
}
