import 'package:flutter_test/flutter_test.dart';
import 'package:society_app/app/router/app_routes.dart';
import 'package:society_app/app/router/route_guard.dart';
import 'package:society_app/features/auth/application/auth_controller.dart';
import 'package:society_app/features/auth/domain/app_user.dart';
import 'package:society_app/features/notifications/application/notification_routing.dart';
import 'package:society_app/features/notifications/domain/app_notification.dart';
import 'package:society_app/shared/models/society_refs.dart';

const _society = SocietyRef(id: 'soc_greenwood', name: 'Greenwood Residency');
const _flat = FlatRef(id: 'flat_A_1204', tower: 'A', number: '1204');

const _resident = AuthAuthenticated(AppUser(
  id: 'r1',
  name: 'Aarav Mehta',
  mobile: '9876543210',
  role: UserRole.resident,
  resident: ResidentProfile(society: _society, flats: [_flat], primaryFlat: _flat, occupancy: OccupancyType.owner),
));

const _guard = AuthAuthenticated(AppUser(
  id: 'g1',
  name: 'Ramesh Yadav',
  mobile: '9876500001',
  role: UserRole.guard,
  guard: GuardProfile(
    society: _society,
    gate: GateRef(id: 'gate_main', name: 'Main Gate'),
    isOnDuty: true,
    permissions: {GuardPermission.vehicleEntry},
  ),
));

String? _redirect(AuthState auth, String location) => resolveRedirect(auth: auth, onboardingSeen: true, location: location);

void main() {
  test('residents reach every resident parking screen but no guard parking screen', () {
    for (final route in [
      AppRoutes.residentSociety,
      AppRoutes.residentParking,
      AppRoutes.residentVehicles,
      AppRoutes.residentNewVehicle,
      AppRoutes.residentVehicle('veh_1'),
      AppRoutes.residentVisitorParking,
      AppRoutes.residentPaidParking,
      AppRoutes.residentParkingSession('pss_1'),
    ]) {
      expect(_redirect(_resident, route), isNull, reason: route);
    }
    for (final route in [
      AppRoutes.guardParking,
      AppRoutes.guardVehicleEntry,
      AppRoutes.guardVehicleExit,
      AppRoutes.guardParkingSession('pss_1'),
      AppRoutes.guardSociety,
    ]) {
      expect(_redirect(_resident, route), AppRoutes.residentHome, reason: route);
    }
  });

  test('guards reach the vehicle screens but no resident parking screen', () {
    for (final route in [
      AppRoutes.guardParking,
      AppRoutes.guardVehicleEntry,
      AppRoutes.guardVehicleSearch,
      AppRoutes.guardParkingAvailability,
      AppRoutes.guardSociety,
    ]) {
      expect(_redirect(_guard, route), isNull, reason: route);
    }
    for (final route in [AppRoutes.residentParking, AppRoutes.residentVehicles, AppRoutes.residentSociety]) {
      expect(_redirect(_guard, route), AppRoutes.guardHome, reason: route);
    }
  });

  test('signed-out users are sent to sign in from parking deep links', () {
    expect(_redirect(const AuthUnauthenticated(), AppRoutes.residentParking), AppRoutes.login);
    expect(_redirect(const AuthUnauthenticated(), AppRoutes.guardVehicleEntry), AppRoutes.login);
  });

  test('parking notifications open the parking home of each role', () {
    expect(routeForNotification(NotificationType.parkingUpdate, 'prq_1', UserRole.resident), AppRoutes.residentParking);
    expect(routeForNotification(NotificationType.parkingUpdate, 'pss_1', UserRole.guard), AppRoutes.guardParking);
    expect(AppRoutes.societyFor(UserRole.guard), AppRoutes.guardSociety);
    expect(AppRoutes.parkingPaymentFor(UserRole.resident, 'pay_1'), '/resident/parking/payments/pay_1');
  });
}
