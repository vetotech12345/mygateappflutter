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

  static const authFlowRoutes = {login, loginMobile, loginOtp, authLoading};
  static const publicRoutes = {splash, onboarding, ...authFlowRoutes};

  static String homeFor(UserRole role) => role == UserRole.guard ? guardHome : residentHome;

  static String visitorFor(UserRole role, String id) => role == UserRole.guard ? guardVisitor(id) : residentVisitor(id);
  static String deliveryFor(UserRole role, String id) => role == UserRole.guard ? guardDelivery(id) : residentDelivery(id);
  static String staffFor(UserRole role, String id) => role == UserRole.guard ? guardStaffMember(id) : residentStaffMember(id);
}
