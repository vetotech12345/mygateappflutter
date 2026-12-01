import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/alerts/presentation/screens/alert_detail_screen.dart';
import '../../features/alerts/presentation/screens/alerts_screen.dart';
import '../../features/alerts/presentation/screens/raise_alert_screen.dart';
import '../../features/amenities/presentation/screens/amenities_screen.dart';
import '../../features/amenities/presentation/screens/amenity_booking_screen.dart';
import '../../features/amenities/presentation/screens/book_amenity_screen.dart';
import '../../features/auth/application/auth_controller.dart';
import '../../features/auth/application/auth_providers.dart';
import '../../features/auth/application/onboarding_controller.dart';
import '../../features/auth/presentation/screens/auth_loading_screen.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/billing/presentation/screens/bill_detail_screen.dart';
import '../../features/billing/presentation/screens/bills_screen.dart';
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
import '../../features/home_setup/presentation/screens/add_home_screen.dart';
import '../../features/home_setup/presentation/screens/my_homes_screen.dart';
import '../../features/domestic_help/presentation/screens/guard_staff_screen.dart';
import '../../features/domestic_help/presentation/screens/resident_staff_screen.dart';
import '../../features/directory/presentation/screens/directory_screen.dart';
import '../../features/domestic_help/presentation/screens/staff_detail_screen.dart';
import '../../features/events/presentation/screens/event_detail_screen.dart';
import '../../features/events/presentation/screens/events_screen.dart';
import '../../features/events/presentation/screens/new_event_screen.dart';
import '../../features/family/presentation/screens/family_member_form_screen.dart';
import '../../features/family/presentation/screens/family_screen.dart';
import '../../features/gate_pass/presentation/screens/gate_pass_detail_screen.dart';
import '../../features/gate_pass/presentation/screens/gate_passes_screen.dart';
import '../../features/gate_pass/presentation/screens/guard_gate_passes_screen.dart';
import '../../features/gate_pass/presentation/screens/new_gate_pass_screen.dart';
import '../../features/guard/presentation/guard_shell.dart';
import '../../features/help/presentation/screens/help_screen.dart';
import '../../features/kid_pass/presentation/screens/guard_kid_passes_screen.dart';
import '../../features/kid_pass/presentation/screens/kid_pass_detail_screen.dart';
import '../../features/kid_pass/presentation/screens/kid_passes_screen.dart';
import '../../features/kid_pass/presentation/screens/new_kid_pass_screen.dart';
import '../../features/guard/presentation/screens/guard_entry_hub_screen.dart';
import '../../features/guard/presentation/screens/guard_history_screen.dart';
import '../../features/guard/presentation/screens/guard_home_screen.dart';
import '../../features/notices/presentation/screens/notice_detail_screen.dart';
import '../../features/notices/presentation/screens/notices_screen.dart';
import '../../features/notifications/presentation/screens/notifications_screen.dart';
import '../../features/pets/presentation/screens/pet_form_screen.dart';
import '../../features/pets/presentation/screens/pets_screen.dart';
import '../../features/polls/presentation/screens/new_poll_screen.dart';
import '../../features/polls/presentation/screens/poll_detail_screen.dart';
import '../../features/polls/presentation/screens/polls_screen.dart';
import '../../features/profile/presentation/screens/guard_profile_screen.dart';
import '../../features/profile/presentation/screens/notification_settings_screen.dart';
import '../../features/profile/presentation/screens/resident_profile_screen.dart';
import '../../features/resident/presentation/resident_shell.dart';
import '../../features/resident/presentation/screens/resident_activity_screen.dart';
import '../../features/resident/presentation/screens/resident_home_screen.dart';
import '../../features/resident/presentation/screens/services_screen.dart';
import '../../features/service_visit/presentation/screens/new_service_visit_screen.dart';
import '../../features/service_visit/presentation/screens/service_visits_screen.dart';
import '../../features/visitors/presentation/screens/guard_approvals_screen.dart';
import '../../features/visitors/presentation/screens/guard_new_visitor_screen.dart';
import '../../features/visitors/presentation/screens/invite_visitor_screen.dart';
import '../../features/visitors/presentation/screens/resident_visitors_screen.dart';
import '../../features/visitors/presentation/screens/verify_pass_screen.dart';
import '../../features/visitors/presentation/screens/visitor_detail_screen.dart';
import '../../features/visitors/presentation/screens/visitor_exit_screen.dart';
import '../../features/parking/domain/parking_common.dart';
import '../../features/parking/domain/parking_models.dart';
import '../../features/parking/presentation/guard/guard_parking_dashboard_screen.dart';
import '../../features/parking/presentation/guard/parking_availability_screen.dart';
import '../../features/parking/presentation/guard/parking_sessions_screen.dart';
import '../../features/parking/presentation/guard/vehicle_entry_screen.dart';
import '../../features/parking/presentation/guard/vehicle_search_screen.dart';
import '../../features/parking/presentation/resident/my_slots_screen.dart';
import '../../features/parking/presentation/resident/new_parking_request_screen.dart';
import '../../features/parking/presentation/resident/paid_parking_screen.dart';
import '../../features/parking/presentation/resident/parking_history_screen.dart';
import '../../features/parking/presentation/resident/parking_hub_screen.dart';
import '../../features/parking/presentation/resident/parking_requests_screen.dart';
import '../../features/parking/presentation/resident/permits_screen.dart';
import '../../features/parking/presentation/resident/visitor_parking_form_screen.dart';
import '../../features/parking/presentation/resident/visitor_parking_screen.dart';
import '../../features/parking/presentation/shared/parking_session_detail_screen.dart';
import '../../features/parking/presentation/shared/payment_receipt_screen.dart';
import '../../features/society/presentation/screens/society_overview_screen.dart';
import '../../features/vehicles/presentation/screens/my_vehicles_screen.dart';
import '../../features/vehicles/presentation/screens/vehicle_detail_screen.dart';
import '../../features/vehicles/presentation/screens/vehicle_form_screen.dart';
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

      // Add Home: the whole app until a flat is approved, then Manage Flats.
      GoRoute(path: AppRoutes.myHomes, builder: (_, _) => const MyHomesScreen()),
      GoRoute(path: AppRoutes.addHome, builder: (_, _) => const AddHomeScreen()),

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
      GoRoute(path: AppRoutes.residentServices, builder: (_, _) => const ServicesScreen()),

      // ------------------------------------------------ resident: family
      GoRoute(path: AppRoutes.residentFamily, builder: (_, _) => const FamilyScreen()),
      // `new` must be matched before `:id`.
      GoRoute(path: AppRoutes.residentNewFamilyMember, builder: (_, _) => const FamilyMemberFormScreen()),
      GoRoute(
        path: '/resident/family/:id/edit',
        builder: (_, state) => FamilyMemberFormScreen(memberId: state.pathParameters['id']),
      ),

      // ------------------- resident: service visits, pets, community, help
      GoRoute(path: AppRoutes.residentServiceVisits, builder: (_, _) => const ServiceVisitsScreen()),
      GoRoute(path: AppRoutes.residentNewServiceVisit, builder: (_, _) => const NewServiceVisitScreen()),
      GoRoute(path: AppRoutes.residentPets, builder: (_, _) => const PetsScreen()),
      // `new` must be matched before `:id`.
      GoRoute(path: AppRoutes.residentNewPet, builder: (_, _) => const PetFormScreen()),
      GoRoute(path: '/resident/pets/:id/edit', builder: (_, state) => PetFormScreen(petId: state.pathParameters['id'])),
      GoRoute(path: AppRoutes.residentDirectory, builder: (_, _) => const DirectoryScreen()),
      GoRoute(path: AppRoutes.residentHelp, builder: (_, _) => const HelpScreen()),
      GoRoute(path: AppRoutes.residentPolls, builder: (_, _) => const PollsScreen()),
      GoRoute(path: AppRoutes.residentNewPoll, builder: (_, _) => const NewPollScreen()),
      GoRoute(path: '/resident/polls/:id', builder: (_, state) => PollDetailScreen(pollId: state.pathParameters['id']!)),
      GoRoute(path: AppRoutes.residentEvents, builder: (_, _) => const EventsScreen()),
      GoRoute(path: AppRoutes.residentNewEvent, builder: (_, _) => const NewEventScreen()),
      GoRoute(path: '/resident/events/:id', builder: (_, state) => EventDetailScreen(eventId: state.pathParameters['id']!)),
      GoRoute(
        path: AppRoutes.residentAmenities,
        builder: (_, state) => AmenitiesScreen(initialTab: state.uri.queryParameters['tab']),
      ),
      GoRoute(path: '/resident/amenities/:id', builder: (_, state) => BookAmenityScreen(amenityId: state.pathParameters['id']!)),
      GoRoute(
        path: '/resident/amenity-bookings/:id',
        builder: (_, state) => AmenityBookingScreen(bookingId: state.pathParameters['id']!),
      ),
      GoRoute(path: AppRoutes.residentBills, builder: (_, _) => const BillsScreen()),
      GoRoute(path: '/resident/bills/:id', builder: (_, state) => BillDetailScreen(billId: state.pathParameters['id']!)),

      // -------------------------------------------- resident: gate passes
      GoRoute(path: AppRoutes.residentGatePasses, builder: (_, _) => const GatePassesScreen()),
      // `new` must be matched before `:id`.
      GoRoute(path: AppRoutes.residentNewGatePass, builder: (_, _) => const NewGatePassScreen()),
      GoRoute(
        path: '/resident/gate-passes/:id',
        builder: (_, state) => GatePassDetailScreen(passId: state.pathParameters['id']!),
      ),

      // ---------------------------------------- resident: kid exit passes
      GoRoute(path: AppRoutes.residentKidPasses, builder: (_, _) => const KidPassesScreen()),
      // `new` must be matched before `:id`.
      GoRoute(path: AppRoutes.residentNewKidPass, builder: (_, _) => const NewKidPassScreen()),
      GoRoute(
        path: '/resident/kid-passes/:id',
        builder: (_, state) => KidPassDetailScreen(passId: state.pathParameters['id']!),
      ),

      // ---------------------------------------- resident: emergency alerts
      GoRoute(path: AppRoutes.residentAlerts, builder: (_, _) => const AlertsScreen()),
      // `new` must be matched before `:id`.
      GoRoute(path: AppRoutes.residentNewAlert, builder: (_, _) => const RaiseAlertScreen()),
      GoRoute(
        path: '/resident/alerts/:id',
        builder: (_, state) => AlertDetailScreen(alertId: state.pathParameters['id']!),
      ),

      // ------------------------------------------ resident: society & parking
      GoRoute(path: AppRoutes.residentSociety, builder: (_, _) => const SocietyOverviewScreen()),
      GoRoute(path: AppRoutes.residentParking, builder: (_, _) => const ParkingHubScreen()),
      GoRoute(path: AppRoutes.residentVehicles, builder: (_, _) => const MyVehiclesScreen()),
      // `new` must be matched before `:id`.
      GoRoute(path: AppRoutes.residentNewVehicle, builder: (_, _) => const VehicleFormScreen()),
      GoRoute(
        path: '/resident/parking/vehicles/:id/edit',
        builder: (_, state) => VehicleFormScreen(vehicleId: state.pathParameters['id']),
      ),
      GoRoute(
        path: '/resident/parking/vehicles/:id',
        builder: (_, state) => VehicleDetailScreen(vehicleId: state.pathParameters['id']!),
      ),
      GoRoute(path: AppRoutes.residentParkingSlots, builder: (_, _) => const MySlotsScreen()),
      GoRoute(path: AppRoutes.residentParkingPermits, builder: (_, _) => const PermitsScreen()),
      GoRoute(path: AppRoutes.residentParkingRequests, builder: (_, _) => const ParkingRequestsScreen()),
      GoRoute(
        path: AppRoutes.residentNewParkingRequest,
        builder: (_, state) => NewParkingRequestScreen(
          initialType: ParkingRequestType.values.asNameMap()[state.uri.queryParameters['type']],
          initialVehicleId: state.uri.queryParameters['vehicleId'],
        ),
      ),
      GoRoute(path: AppRoutes.residentVisitorParking, builder: (_, _) => const VisitorParkingScreen()),
      GoRoute(
        path: AppRoutes.residentNewVisitorParking,
        builder: (_, state) => VisitorParkingFormScreen(visitorId: state.uri.queryParameters['visitorId']),
      ),
      GoRoute(path: AppRoutes.residentPaidParking, builder: (_, _) => const PaidParkingScreen()),
      GoRoute(
        path: '/resident/parking/payments/:id',
        builder: (_, state) => PaymentReceiptScreen(paymentId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: AppRoutes.residentParkingHistory,
        builder: (_, state) => ParkingHistoryScreen(initialVehicleId: state.uri.queryParameters['vehicleId']),
      ),
      GoRoute(
        path: '/resident/parking/sessions/:id',
        builder: (_, state) => ParkingSessionDetailScreen(sessionId: state.pathParameters['id']!),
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
      GoRoute(
        path: AppRoutes.guardNewVisitor,
        builder: (_, state) => GuardNewVisitorScreen(initialVehicleNumber: state.uri.queryParameters['vehicle']),
      ),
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
      GoRoute(path: AppRoutes.guardGatePasses, builder: (_, _) => const GuardGatePassesScreen()),
      GoRoute(
        path: '/guard/gate-passes/:id',
        builder: (_, state) => GatePassDetailScreen(passId: state.pathParameters['id']!),
      ),
      GoRoute(path: AppRoutes.guardKidPasses, builder: (_, _) => const GuardKidPassesScreen()),
      GoRoute(
        path: '/guard/kid-passes/:id',
        builder: (_, state) => KidPassDetailScreen(passId: state.pathParameters['id']!),
      ),
      GoRoute(path: AppRoutes.guardAlerts, builder: (_, _) => const AlertsScreen()),
      GoRoute(
        path: '/guard/alerts/:id',
        builder: (_, state) => AlertDetailScreen(alertId: state.pathParameters['id']!),
      ),

      // --------------------------------------------- guard: society & parking
      GoRoute(path: AppRoutes.guardSociety, builder: (_, _) => const SocietyOverviewScreen()),
      GoRoute(path: AppRoutes.guardParking, builder: (_, _) => const GuardParkingDashboardScreen()),
      GoRoute(
        path: AppRoutes.guardVehicleEntry,
        builder: (_, state) => VehicleEntryScreen(initialVehicle: state.uri.queryParameters['vehicle']),
      ),
      GoRoute(path: AppRoutes.guardVehicleExit, builder: (_, _) => const ParkingSessionsScreen(exitMode: true)),
      GoRoute(
        path: AppRoutes.guardParkingSessions,
        builder: (_, state) => ParkingSessionsScreen(
          initialScope: SessionScope.values.asNameMap()[state.uri.queryParameters['scope']] ?? SessionScope.active,
          paidOnly: state.uri.queryParameters['paid'] == 'true',
        ),
      ),
      GoRoute(
        path: '/guard/parking/sessions/:id',
        builder: (_, state) => ParkingSessionDetailScreen(sessionId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: AppRoutes.guardVehicleSearch,
        builder: (_, state) => VehicleSearchScreen(
          initialCategory: VehicleCategory.values.asNameMap()[state.uri.queryParameters['category']],
        ),
      ),
      GoRoute(path: AppRoutes.guardParkingAvailability, builder: (_, _) => const ParkingAvailabilityScreen()),
      GoRoute(
        path: '/guard/parking/payments/:id',
        builder: (_, state) => PaymentReceiptScreen(paymentId: state.pathParameters['id']!),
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
