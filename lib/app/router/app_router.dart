import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/application/auth_controller.dart';
import '../../features/auth/application/auth_providers.dart';
import '../../features/auth/application/onboarding_controller.dart';
import '../../features/auth/presentation/screens/auth_loading_screen.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/screens/mobile_entry_screen.dart';
import '../../features/auth/presentation/screens/onboarding_screen.dart';
import '../../features/auth/presentation/screens/otp_verification_screen.dart';
import '../../features/auth/presentation/screens/profile_setup_screen.dart';
import '../../features/auth/presentation/screens/splash_screen.dart';
import '../../features/complaints/presentation/screens/complaint_detail_screen.dart';
import '../../features/complaints/presentation/screens/complaints_screen.dart';
import '../../features/complaints/presentation/screens/new_complaint_screen.dart';
import '../../features/deliveries/presentation/screens/delivery_detail_screen.dart';
import '../../features/deliveries/presentation/screens/guard_new_delivery_screen.dart';
import '../../features/deliveries/presentation/screens/resident_deliveries_screen.dart';
import '../../features/domestic_help/presentation/screens/guard_staff_screen.dart';
import '../../features/domestic_help/presentation/screens/resident_staff_screen.dart';
import '../../features/domestic_help/presentation/screens/staff_detail_screen.dart';
import '../../features/guard/presentation/guard_shell.dart';
import '../../features/guard/presentation/screens/guard_entry_hub_screen.dart';
import '../../features/guard/presentation/screens/guard_history_screen.dart';
import '../../features/guard/presentation/screens/guard_home_screen.dart';
import '../../features/notices/presentation/screens/notice_detail_screen.dart';
import '../../features/notices/presentation/screens/notices_screen.dart';
import '../../features/notifications/presentation/screens/notifications_screen.dart';
import '../../features/profile/presentation/screens/guard_profile_screen.dart';
import '../../features/profile/presentation/screens/notification_settings_screen.dart';
import '../../features/profile/presentation/screens/resident_profile_screen.dart';
import '../../features/resident/presentation/resident_shell.dart';
import '../../features/resident/presentation/screens/resident_activity_screen.dart';
import '../../features/resident/presentation/screens/resident_home_screen.dart';
import '../../features/visitors/presentation/screens/guard_approvals_screen.dart';
import '../../features/visitors/presentation/screens/guard_new_visitor_screen.dart';
import '../../features/visitors/presentation/screens/invite_visitor_screen.dart';
import '../../features/visitors/presentation/screens/resident_visitors_screen.dart';
import '../../features/visitors/presentation/screens/verify_pass_screen.dart';
import '../../features/visitors/presentation/screens/visitor_detail_screen.dart';
import '../../features/visitors/presentation/screens/visitor_exit_screen.dart';
import 'app_routes.dart';
import 'not_found_screen.dart';
import 'route_guard.dart';

final rootNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'root');

final routerProvider = Provider<GoRouter>((ref) {
  final refresh = _RouterRefresh(ref);
  final router = GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: AppRoutes.splash,
    refreshListenable: refresh,
    redirect: (context, state) => resolveRedirect(
      auth: ref.read(authControllerProvider),
      onboardingSeen: ref.read(onboardingSeenProvider),
      location: state.uri.path,
    ),
    errorBuilder: (context, state) => const NotFoundScreen(),
    routes: [
      // ----------------------------------------------------------- auth
      GoRoute(path: AppRoutes.splash, builder: (_, _) => const SplashScreen()),
      GoRoute(path: AppRoutes.onboarding, builder: (_, _) => const OnboardingScreen()),
      GoRoute(path: AppRoutes.login, builder: (_, _) => const LoginScreen()),
      GoRoute(
        path: AppRoutes.loginMobile,
        builder: (_, state) => MobileEntryScreen(initialMobile: state.uri.queryParameters['mobile']),
      ),
      GoRoute(path: AppRoutes.loginOtp, builder: (_, _) => const OtpVerificationScreen()),
      GoRoute(path: AppRoutes.authLoading, builder: (_, _) => const AuthLoadingScreen()),
      GoRoute(path: AppRoutes.profileSetup, builder: (_, _) => const ProfileSetupScreen()),

      // --------------------------------------------------------- shared
      GoRoute(path: AppRoutes.notifications, builder: (_, _) => const NotificationsScreen()),
      GoRoute(path: AppRoutes.notificationSettings, builder: (_, _) => const NotificationSettingsScreen()),
      GoRoute(path: AppRoutes.editProfile, builder: (_, _) => const ProfileSetupScreen(isEditing: true)),

      // ------------------------------------------------------- resident
      StatefulShellRoute.indexedStack(
        builder: (_, _, shell) => ResidentShell(navigationShell: shell),
        branches: [
          StatefulShellBranch(routes: [
            GoRoute(path: AppRoutes.residentHome, builder: (_, _) => const ResidentHomeScreen()),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: AppRoutes.residentVisitors,
              builder: (_, state) => ResidentVisitorsScreen(initialTab: state.uri.queryParameters['tab']),
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(path: AppRoutes.residentActivity, builder: (_, _) => const ResidentActivityScreen()),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(path: AppRoutes.residentProfile, builder: (_, _) => const ResidentProfileScreen()),
          ]),
        ],
      ),
      GoRoute(path: AppRoutes.residentInvite, builder: (_, _) => const InviteVisitorScreen()),
      GoRoute(
        path: '/resident/visitor/:id',
        builder: (_, state) => VisitorDetailScreen(visitorId: state.pathParameters['id']!),
      ),
      GoRoute(path: AppRoutes.residentDeliveries, builder: (_, _) => const ResidentDeliveriesScreen()),
      GoRoute(
        path: '/resident/deliveries/:id',
        builder: (_, state) => DeliveryDetailScreen(deliveryId: state.pathParameters['id']!),
      ),
      GoRoute(path: AppRoutes.residentStaff, builder: (_, _) => const ResidentStaffScreen()),
      GoRoute(
        path: '/resident/staff/:id',
        builder: (_, state) => StaffDetailScreen(staffId: state.pathParameters['id']!),
      ),
      GoRoute(path: AppRoutes.residentComplaints, builder: (_, _) => const ComplaintsScreen()),
      GoRoute(path: AppRoutes.residentNewComplaint, builder: (_, _) => const NewComplaintScreen()),
      GoRoute(
        path: '/resident/complaints/:id',
        builder: (_, state) => ComplaintDetailScreen(complaintId: state.pathParameters['id']!),
      ),
      GoRoute(path: AppRoutes.residentNotices, builder: (_, _) => const NoticesScreen()),
      GoRoute(
        path: '/resident/notices/:id',
        builder: (_, state) => NoticeDetailScreen(noticeId: state.pathParameters['id']!),
      ),

      // ---------------------------------------------------------- guard
      StatefulShellRoute.indexedStack(
        builder: (_, _, shell) => GuardShell(navigationShell: shell),
        branches: [
          StatefulShellBranch(routes: [
            GoRoute(path: AppRoutes.guardHome, builder: (_, _) => const GuardHomeScreen()),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(path: AppRoutes.guardEntry, builder: (_, _) => const GuardEntryHubScreen()),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(path: AppRoutes.guardHistory, builder: (_, _) => const GuardHistoryScreen()),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(path: AppRoutes.guardProfile, builder: (_, _) => const GuardProfileScreen()),
          ]),
        ],
      ),
      GoRoute(path: AppRoutes.guardNewVisitor, builder: (_, _) => const GuardNewVisitorScreen()),
      GoRoute(path: AppRoutes.guardVisitorsInside, builder: (_, _) => const VisitorExitScreen()),
      GoRoute(
        path: AppRoutes.guardApprovals,
        builder: (_, state) => GuardApprovalsScreen(initialTab: state.uri.queryParameters['tab']),
      ),
      GoRoute(path: AppRoutes.guardVerifyPass, builder: (_, _) => const VerifyPassScreen()),
      GoRoute(
        path: '/guard/visitor/:id',
        builder: (_, state) => VisitorDetailScreen(visitorId: state.pathParameters['id']!),
      ),
      GoRoute(path: AppRoutes.guardNewDelivery, builder: (_, _) => const GuardNewDeliveryScreen()),
      GoRoute(
        path: '/guard/delivery/:id',
        builder: (_, state) => DeliveryDetailScreen(deliveryId: state.pathParameters['id']!),
      ),
      GoRoute(path: AppRoutes.guardStaff, builder: (_, _) => const GuardStaffScreen()),
      GoRoute(
        path: '/guard/staff/:id',
        builder: (_, state) => StaffDetailScreen(staffId: state.pathParameters['id']!),
      ),
    ],
  );
  ref.onDispose(() {
    router.dispose();
    refresh.dispose();
  });
  return router;
});

/// Re-runs redirects when the session or onboarding state changes. The router
/// itself is never rebuilt, so navigation state survives.
class _RouterRefresh extends ChangeNotifier {
  _RouterRefresh(Ref ref) {
    ref.listen<AuthState>(authControllerProvider, (previous, next) {
      if (previous.runtimeType != next.runtimeType || _userKey(previous) != _userKey(next)) {
        notifyListeners();
      }
    });
    ref.listen<bool>(onboardingSeenProvider, (_, _) => notifyListeners());
  }

  static String? _userKey(AuthState? state) =>
      state is AuthAuthenticated ? '${state.user.id}:${state.user.role.name}:${state.user.isProfileComplete}' : null;
}
