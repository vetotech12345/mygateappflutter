import '../../features/auth/domain/app_user.dart';

/// Every route path in the app. Resident and guard screens live under their
/// own prefix so role guards can be applied by path.
abstract final class AppRoutes {
  // Public / auth
  static const splash = '/splash';
  static const onboarding = '/onboarding';
  static const login = '/login';
  static const loginMobile = '/login/mobile';
  static const loginOtp = '/login/otp';
  static const authLoading = '/auth/loading';
  static const profileSetup = '/auth/profile-setup';

  // Shared (any signed-in role)
  static const notifications = '/notifications';
  static const notificationSettings = '/settings/notifications';
  static const editProfile = '/settings/profile';

  // Resident
  static const residentPrefix = '/resident';
  static const residentHome = '/resident/home';
  static const residentVisitors = '/resident/visitors';
  static const residentActivity = '/resident/activity';
  static const residentProfile = '/resident/profile';
  static const residentInvite = '/resident/invite';
  static String residentVisitor(String id) => '/resident/visitor/$id';
  static const residentDeliveries = '/resident/deliveries';
  static String residentDelivery(String id) => '/resident/deliveries/$id';
  static const residentStaff = '/resident/staff';
  static String residentStaffMember(String id) => '/resident/staff/$id';
  static const residentComplaints = '/resident/complaints';
  static const residentNewComplaint = '/resident/complaints/new';
  static String residentComplaint(String id) => '/resident/complaints/$id';
  static const residentNotices = '/resident/notices';
  static String residentNotice(String id) => '/resident/notices/$id';
  static const residentServices = '/resident/services';

  // Resident: family
  static const residentFamily = '/resident/family';
  static const residentNewFamilyMember = '/resident/family/new';
  static String residentEditFamilyMember(String id) => '/resident/family/$id/edit';

  // Resident: service visits, pets, community and help
  static const residentServiceVisits = '/resident/service-visits';
  static const residentNewServiceVisit = '/resident/service-visits/new';
  static const residentPets = '/resident/pets';
  static const residentNewPet = '/resident/pets/new';
  static String residentEditPet(String id) => '/resident/pets/$id/edit';
  static const residentDirectory = '/resident/directory';
  static const residentHelp = '/resident/help';
  static const residentPolls = '/resident/polls';
  static const residentNewPoll = '/resident/polls/new';
  static String residentPoll(String id) => '/resident/polls/$id';
  static const residentEvents = '/resident/events';
  static const residentNewEvent = '/resident/events/new';
  static String residentEvent(String id) => '/resident/events/$id';

  // Resident: amenity booking and maintenance bills
  static const residentAmenities = '/resident/amenities';
  static String residentAmenity(String id) => '/resident/amenities/$id';
  static String residentAmenityBooking(String id) => '/resident/amenity-bookings/$id';
  static const residentBills = '/resident/bills';
  static String residentBill(String id) => '/resident/bills/$id';

  // Resident: gate passes
  static const residentGatePasses = '/resident/gate-passes';
  static const residentNewGatePass = '/resident/gate-passes/new';
  static String residentGatePass(String id) => '/resident/gate-passes/$id';

  // Resident: kid exit passes
  static const residentKidPasses = '/resident/kid-passes';
  static const residentNewKidPass = '/resident/kid-passes/new';
  static String residentKidPass(String id) => '/resident/kid-passes/$id';

  // Resident: emergency alerts
  static const residentAlerts = '/resident/alerts';
  static const residentNewAlert = '/resident/alerts/new';
  static String residentAlert(String id) => '/resident/alerts/$id';

  // Resident: society & parking
  static const residentSociety = '/resident/society';
  static const residentParking = '/resident/parking';
  static const residentVehicles = '/resident/parking/vehicles';
  static const residentNewVehicle = '/resident/parking/vehicles/new';
  static String residentVehicle(String id) => '/resident/parking/vehicles/$id';
  static String residentEditVehicle(String id) => '/resident/parking/vehicles/$id/edit';
  static const residentParkingSlots = '/resident/parking/slots';
  static const residentParkingPermits = '/resident/parking/permits';
  static const residentParkingRequests = '/resident/parking/requests';
  static const residentNewParkingRequest = '/resident/parking/requests/new';
  static const residentVisitorParking = '/resident/parking/visitor';
  static const residentNewVisitorParking = '/resident/parking/visitor/new';
  static const residentPaidParking = '/resident/parking/paid';
  static String residentParkingPayment(String id) => '/resident/parking/payments/$id';
  static const residentParkingHistory = '/resident/parking/history';
  static String residentParkingSession(String id) => '/resident/parking/sessions/$id';

  // Guard
  static const guardPrefix = '/guard';
  static const guardHome = '/guard/home';
  static const guardEntry = '/guard/entry';
  static const guardHistory = '/guard/history';
  static const guardProfile = '/guard/profile';
  static const guardNewVisitor = '/guard/visitors/new';
  static const guardVisitorsInside = '/guard/visitors/inside';
  static const guardApprovals = '/guard/approvals';
  static const guardVerifyPass = '/guard/verify-pass';
  static String guardVisitor(String id) => '/guard/visitor/$id';
  static const guardNewDelivery = '/guard/deliveries/new';
  static String guardDelivery(String id) => '/guard/delivery/$id';
  static const guardStaff = '/guard/staff';
  static String guardStaffMember(String id) => '/guard/staff/$id';

  // Guard: gate passes
  static const guardGatePasses = '/guard/gate-passes';
  static String guardGatePass(String id) => '/guard/gate-passes/$id';

  // Guard: kid exit passes
  static const guardKidPasses = '/guard/kid-passes';
  static String guardKidPass(String id) => '/guard/kid-passes/$id';

  // Guard: emergency alerts
  static const guardAlerts = '/guard/alerts';
  static String guardAlert(String id) => '/guard/alerts/$id';

  // Guard: society & parking
  static const guardSociety = '/guard/society';
  static const guardParking = '/guard/parking';
  static const guardVehicleEntry = '/guard/parking/entry';
  static const guardVehicleExit = '/guard/parking/exit';
  static const guardParkingSessions = '/guard/parking/sessions';
  static String guardParkingSession(String id) => '/guard/parking/sessions/$id';
  static const guardVehicleSearch = '/guard/parking/search';
  static const guardParkingAvailability = '/guard/parking/availability';
  static String guardParkingPayment(String id) => '/guard/parking/payments/$id';

  // Add Home: ask the society office to approve a flat. Open to every
  // signed-in user; the only screens for someone without an approved flat.
  static const myHomes = '/homes';
  static const addHome = '/homes/add';

  static const authFlowRoutes = {login, loginMobile, loginOtp, authLoading};
  static const publicRoutes = {splash, onboarding, ...authFlowRoutes};

  /// Screens someone without an approved flat ([AppUser.needsHome]) may open.
  static const withoutHomeRoutes = {myHomes, addHome, editProfile, notifications, notificationSettings};

  static String homeFor(UserRole role) => role == UserRole.guard ? guardHome : residentHome;

  /// Where a signed-in user lands: My homes until a flat is approved.
  static String landingFor(AppUser user) => user.needsHome ? myHomes : homeFor(user.role);

  static String visitorFor(UserRole role, String id) => role == UserRole.guard ? guardVisitor(id) : residentVisitor(id);
  static String deliveryFor(UserRole role, String id) => role == UserRole.guard ? guardDelivery(id) : residentDelivery(id);
  static String staffFor(UserRole role, String id) => role == UserRole.guard ? guardStaffMember(id) : residentStaffMember(id);
  static String alertFor(UserRole role, String id) => role == UserRole.guard ? guardAlert(id) : residentAlert(id);
  static String alertsFor(UserRole role) => role == UserRole.guard ? guardAlerts : residentAlerts;
  static String kidPassFor(UserRole role, String id) => role == UserRole.guard ? guardKidPass(id) : residentKidPass(id);
  static String gatePassFor(UserRole role, String id) => role == UserRole.guard ? guardGatePass(id) : residentGatePass(id);
  static String societyFor(UserRole role) => role == UserRole.guard ? guardSociety : residentSociety;
  static String parkingSessionFor(UserRole role, String id) =>
      role == UserRole.guard ? guardParkingSession(id) : residentParkingSession(id);
  static String parkingPaymentFor(UserRole role, String id) =>
      role == UserRole.guard ? guardParkingPayment(id) : residentParkingPayment(id);
}
