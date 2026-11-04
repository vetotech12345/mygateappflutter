import 'package:flutter_test/flutter_test.dart';
import 'package:society_app/app/router/app_routes.dart';
import 'package:society_app/app/router/route_guard.dart';
import 'package:society_app/features/auth/application/auth_controller.dart';
import 'package:society_app/features/auth/domain/app_user.dart';
import 'package:society_app/shared/models/society_refs.dart';

const _society = SocietyRef(id: 's', name: 'Test Society');
const _flat = FlatRef(id: 'f', tower: 'A', number: '101');

const resident = AppUser(
  id: 'r',
  name: 'Resident',
  mobile: '9876543210',
  role: UserRole.resident,
  resident: ResidentProfile(society: _society, flats: [_flat], primaryFlat: _flat, occupancy: OccupancyType.owner),
);

const guard = AppUser(
  id: 'g',
  name: 'Guard',
  mobile: '9876500001',
  role: UserRole.guard,
  guard: GuardProfile(society: _society, gate: GateRef(id: 'g1', name: 'Main Gate'), isOnDuty: true, permissions: {}),
);

String? redirect(AuthState auth, String location, {bool onboardingSeen = true}) =>
    resolveRedirect(auth: auth, onboardingSeen: onboardingSeen, location: location);

void main() {
  group('while the session is being restored', () {
    test('everything goes to the splash screen', () {
      expect(redirect(const AuthUnknown(), AppRoutes.residentHome), AppRoutes.splash);
      expect(redirect(const AuthUnknown(), AppRoutes.splash), isNull);
    });
  });

  group('signed out', () {
    test('first launch shows onboarding', () {
      expect(redirect(const AuthUnauthenticated(), AppRoutes.login, onboardingSeen: false), AppRoutes.onboarding);
    });

    test('auth flow routes are allowed, protected routes go to login', () {
      for (final route in AppRoutes.authFlowRoutes) {
        expect(redirect(const AuthUnauthenticated(), route), isNull, reason: route);
      }
      expect(redirect(const AuthUnauthenticated(), AppRoutes.residentHome), AppRoutes.login);
      expect(redirect(const AuthUnauthenticated(), AppRoutes.guardVisitor('v1')), AppRoutes.login);
      expect(redirect(const AuthUnauthenticated(), AppRoutes.notifications), AppRoutes.login);
      expect(redirect(const AuthUnauthenticated(), AppRoutes.splash), AppRoutes.login);
    });
  });

  group('signed in', () {
    test('residents land on the resident dashboard', () {
      expect(redirect(const AuthAuthenticated(resident), AppRoutes.splash), AppRoutes.residentHome);
      expect(redirect(const AuthAuthenticated(resident), AppRoutes.authLoading), AppRoutes.residentHome);
      expect(redirect(const AuthAuthenticated(resident), AppRoutes.login), AppRoutes.residentHome);
    });

    test('guards land on the guard dashboard', () {
      expect(redirect(const AuthAuthenticated(guard), AppRoutes.splash), AppRoutes.guardHome);
      expect(redirect(const AuthAuthenticated(guard), AppRoutes.authLoading), AppRoutes.guardHome);
    });

    test("a resident can't open guard screens", () {
      expect(redirect(const AuthAuthenticated(resident), AppRoutes.guardHome), AppRoutes.residentHome);
      expect(redirect(const AuthAuthenticated(resident), AppRoutes.guardNewVisitor), AppRoutes.residentHome);
      expect(redirect(const AuthAuthenticated(resident), AppRoutes.guardVisitor('v1')), AppRoutes.residentHome);
    });

    test("a guard can't open resident screens", () {
      expect(redirect(const AuthAuthenticated(guard), AppRoutes.residentHome), AppRoutes.guardHome);
      expect(redirect(const AuthAuthenticated(guard), AppRoutes.residentComplaints), AppRoutes.guardHome);
      expect(redirect(const AuthAuthenticated(guard), AppRoutes.residentVisitor('v1')), AppRoutes.guardHome);
    });

    test('own and shared routes are allowed', () {
      expect(redirect(const AuthAuthenticated(resident), AppRoutes.residentVisitor('v1')), isNull);
      expect(redirect(const AuthAuthenticated(guard), AppRoutes.guardApprovals), isNull);
      expect(redirect(const AuthAuthenticated(guard), AppRoutes.notifications), isNull);
      expect(redirect(const AuthAuthenticated(resident), AppRoutes.notificationSettings), isNull);
    });

    test('a path that only shares a prefix is not treated as a role route', () {
      expect(redirect(const AuthAuthenticated(resident), '/guardian'), isNull);
    });

    test('incomplete profiles must finish setup first', () {
      final incomplete = resident.copyWith(isProfileComplete: false);
      expect(redirect(AuthAuthenticated(incomplete), AppRoutes.residentHome), AppRoutes.profileSetup);
      expect(redirect(AuthAuthenticated(incomplete), AppRoutes.profileSetup), isNull);
      expect(redirect(const AuthAuthenticated(resident), AppRoutes.profileSetup), AppRoutes.residentHome);
    });
  });
}
