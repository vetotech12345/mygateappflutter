import '../../features/auth/application/auth_controller.dart';
import '../../features/auth/domain/app_user.dart';
import 'app_routes.dart';

/// Pure redirect logic, kept separate from GoRouter so it can be unit tested.
///
/// Returns the path to redirect to, or `null` to stay on [location].
String? resolveRedirect({required AuthState auth, required bool onboardingSeen, required String location}) {
  switch (auth) {
    case AuthUnknown():
      return location == AppRoutes.splash ? null : AppRoutes.splash;

    case AuthUnauthenticated():
      if (!onboardingSeen) {
        return location == AppRoutes.onboarding ? null : AppRoutes.onboarding;
      }
      if (AppRoutes.authFlowRoutes.contains(location)) return null;
      return AppRoutes.login;

    case AuthAuthenticated(:final user):
      final home = AppRoutes.landingFor(user);
      if (!user.isProfileComplete) {
        return location == AppRoutes.profileSetup ? null : AppRoutes.profileSetup;
      }
      if (user.needsHome) {
        // No approved flat yet: only Add Home, My homes and account screens.
        return AppRoutes.withoutHomeRoutes.contains(location) ? null : home;
      }
      if (AppRoutes.publicRoutes.contains(location) || location == AppRoutes.profileSetup) return home;
      if (_isUnder(location, AppRoutes.residentPrefix) && user.role != UserRole.resident) return home;
      if (_isUnder(location, AppRoutes.guardPrefix) && user.role != UserRole.guard) return home;
      if (location == '/' || location.isEmpty) return home;
      return null;
  }
}

bool _isUnder(String location, String prefix) => location == prefix || location.startsWith('$prefix/');
