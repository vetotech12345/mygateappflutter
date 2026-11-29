// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get navHome => 'Home';

  @override
  String get navNewEntry => 'New Entry';

  @override
  String get navHistory => 'History';

  @override
  String get navProfile => 'Profile';

  @override
  String get tryAgain => 'Try again';

  @override
  String get retry => 'Retry';

  @override
  String get cancel => 'Cancel';

  @override
  String get loading => 'Loading';

  @override
  String get loadMore => 'Load more';

  @override
  String get search => 'Search';

  @override
  String get clearSearch => 'Clear search';

  @override
  String get errorNoInternet => 'No internet connection';

  @override
  String get errorTimeout => 'Request timed out';

  @override
  String get errorAccessDenied => 'Access denied';

  @override
  String get errorNotFound => 'Not found';

  @override
  String get errorSessionExpired => 'Session expired';

  @override
  String get errorNotAvailable => 'Not available yet';

  @override
  String get errorCouldNotLoad => 'Couldn\'t load this';

  @override
  String get errorMsgOffline =>
      'You\'re offline. Check your internet connection and try again.';

  @override
  String get errorMsgTimeout =>
      'The server is taking too long to respond. Please try again.';

  @override
  String get errorMsgSessionExpired =>
      'Your session has expired. Please log in again.';

  @override
  String get errorMsgForbidden => 'You don\'t have permission to do that.';

  @override
  String get errorMsgNotFound => 'We couldn\'t find what you were looking for.';

  @override
  String get errorMsgConflict =>
      'This item was already updated. Refresh and try again.';

  @override
  String get errorMsgValidation => 'Please check the details and try again.';

  @override
  String get errorMsgFeatureUnavailable =>
      'This feature isn\'t enabled on your society\'s server yet.';

  @override
  String get errorMsgServer =>
      'Something went wrong on our side. Please try again shortly.';

  @override
  String get errorMsgUnknown => 'Something went wrong. Please try again.';

  @override
  String offlineShowingSaved(String time) {
    return 'You\'re offline. Showing data saved at $time.';
  }

  @override
  String get offlineNoSaved =>
      'You\'re offline. New entries need internet; saved lists are shown where available.';

  @override
  String serverUnreachableShowingSaved(String time) {
    return 'Can\'t reach the server. Showing data saved at $time.';
  }

  @override
  String get dutyStatus => 'Duty status';

  @override
  String get onDuty => 'On duty';

  @override
  String get offDuty => 'Off duty';

  @override
  String dutyRecordingAt(String gate) {
    return 'Recording entries at $gate';
  }

  @override
  String get dutyStartPrompt => 'Start your shift to record gate entries.';

  @override
  String get shiftStarted => 'Shift started. Stay alert!';

  @override
  String get shiftEnded => 'Shift ended.';

  @override
  String get dutySwitchLabel => 'On duty';

  @override
  String get actionNewVisitor => 'New Visitor Entry';

  @override
  String get actionNewVisitorSub => 'Register and request approval';

  @override
  String get actionVisitorExit => 'Visitor Exit';

  @override
  String get actionVisitorExitSub => 'Record departures';

  @override
  String insideNowCount(int count) {
    return '$count inside now';
  }

  @override
  String get actionDelivery => 'Delivery Entry';

  @override
  String get actionDeliverySub => 'Food, courier, parcels';

  @override
  String get actionStaff => 'Domestic Help Entry';

  @override
  String get actionStaffSub => 'Check staff in or out';

  @override
  String get actionApprovals => 'Pending Approvals';

  @override
  String get actionApprovalsSub => 'Waiting for residents';

  @override
  String get actionAlerts => 'Emergency Alerts';

  @override
  String get alertsNoneActive => 'None active';

  @override
  String alertsActiveNow(int count) {
    return '$count active now';
  }

  @override
  String get actionKidExit => 'Kid Exit';

  @override
  String get kidNoPasses => 'No passes right now';

  @override
  String kidReadyAndOut(int ready, int out) {
    return '$ready can leave · $out out';
  }

  @override
  String get actionGatePass => 'Gate Pass';

  @override
  String get gatePassCheckItems => 'Check items going out';

  @override
  String gatePassValidNow(int count) {
    return '$count valid now';
  }

  @override
  String get actionHistory => 'Entry History';

  @override
  String get actionHistorySub => 'Visitors, deliveries, staff';

  @override
  String get actionVehicleEntry => 'Vehicle Entry';

  @override
  String get actionVehicleEntrySub => 'Verify and record vehicles';

  @override
  String get actionParking => 'Vehicles & Parking';

  @override
  String get actionParkingSub => 'Exit, sessions, availability';

  @override
  String get greetingMorning => 'Good morning';

  @override
  String get greetingAfternoon => 'Good afternoon';

  @override
  String get greetingEvening => 'Good evening';

  @override
  String societyDetailsLabel(String society) {
    return '$society, society details';
  }

  @override
  String get todayAtGate => 'Today at the gate';

  @override
  String get statTodayVisitors => 'Today\'s visitors';

  @override
  String get statPendingApprovals => 'Pending approvals';

  @override
  String get statApprovedVisitors => 'Approved visitors';

  @override
  String get statInsideNow => 'Inside now';

  @override
  String get statDeliveryEntries => 'Delivery entries';

  @override
  String get statStaffInside => 'Staff inside';

  @override
  String get quickActions => 'Quick actions';

  @override
  String get recentActivity => 'Recent activity';

  @override
  String get historyAction => 'History';

  @override
  String get newEntryTitle => 'New entry';

  @override
  String get offDutyTitle => 'You\'re off duty';

  @override
  String get offDutyMessage => 'Start your shift before recording entries.';

  @override
  String get startShift => 'Start shift';

  @override
  String get whatRecording => 'What are you recording?';

  @override
  String get preApprovedQuestion => 'Pre-approved visitor?';

  @override
  String get verifyInviteCode => 'Verify invite code';

  @override
  String get verifyInviteCodeSub =>
      'Enter the 6-digit code shared by the resident';

  @override
  String get entryHistoryTitle => 'Entry history';

  @override
  String get historyVisitors => 'Visitors';

  @override
  String get historyDeliveries => 'Deliveries';

  @override
  String get historyStaff => 'Staff';

  @override
  String get searchVisitorsHint => 'Search name, mobile, flat or vehicle';

  @override
  String get searchDeliveriesHint => 'Search company, agent or flat';

  @override
  String get rangeToday => 'Today';

  @override
  String get rangeWeek => 'Last 7 days';

  @override
  String get rangeAll => 'All time';

  @override
  String get noVisitorEntries => 'No visitor entries';

  @override
  String get noDeliveryEntries => 'No delivery entries';

  @override
  String get noStaffAttendance => 'No staff attendance';

  @override
  String get tryLongerRange => 'Try a longer date range.';

  @override
  String get profileTitle => 'Profile';

  @override
  String get editProfile => 'Edit profile';

  @override
  String get securityStaff => 'Security staff';

  @override
  String get permissions => 'Permissions';

  @override
  String get assignedBySupervisor => 'Assigned by your supervisor';

  @override
  String get permVisitorEntry => 'Visitor entry & exit';

  @override
  String get permDeliveryEntry => 'Delivery entry';

  @override
  String get permStaffAttendance => 'Domestic staff attendance';

  @override
  String get permVehicleEntry => 'Vehicle entry, exit & parking';

  @override
  String get settings => 'Settings';

  @override
  String get notificationPreferences => 'Notification preferences';

  @override
  String get helpSupport => 'Help & Support';

  @override
  String get theme => 'Theme';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get language => 'Language';

  @override
  String get languagePhone => 'Phone language';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageHindi => 'हिन्दी';

  @override
  String get logOut => 'Log out';

  @override
  String get logOutQuestion => 'Log out?';

  @override
  String get logOutMessage =>
      'You will stop receiving gate notifications on this device until you sign in again.';

  @override
  String statusSemantics(String label) {
    return 'Status: $label';
  }

  @override
  String get approvalsTitle => 'Approvals';

  @override
  String get tabWaiting => 'Waiting';

  @override
  String get tabReadyForEntry => 'Ready for entry';

  @override
  String get approvalsNothingWaiting => 'Nothing waiting';

  @override
  String get approvalsNothingWaitingMessage =>
      'Requests you send to residents appear here until they respond.';

  @override
  String get approvalsNoneCleared => 'No one cleared yet';

  @override
  String get approvalsNoneClearedMessage =>
      'Approved and pre-invited visitors appear here, ready to mark entry.';

  @override
  String get verifyCodeError => 'Enter the 6-digit invite code';

  @override
  String get verifyCodeButton => 'Verify code';

  @override
  String get verifyAnotherCode => 'Verify another code';

  @override
  String get verifyCodeInstructions =>
      'Ask the visitor for the 6-digit code shared by the resident.';

  @override
  String get inviteCodeLabel => 'Invite code';

  @override
  String get notValid => 'Not valid';

  @override
  String get validInvite => 'Valid invite';

  @override
  String get validInviteMessage =>
      'Pre-approved by the resident. Check the visitor matches, then mark entry.';

  @override
  String get visitorExitTitle => 'Visitor exit';

  @override
  String visitorExitTitleCount(int count) {
    return 'Visitor exit · $count inside';
  }

  @override
  String get noVisitorsInside => 'No visitors inside';

  @override
  String get noMatchingVisitorsInside => 'No matching visitors inside';

  @override
  String get visitorsInsideEmptyMessage =>
      'Visitors appear here after their entry is recorded.';

  @override
  String get tryAnotherSearch => 'Try another name, flat or mobile number.';

  @override
  String get domesticHelpTitle => 'Domestic help';

  @override
  String get searchStaffHint => 'Search name, flat, mobile or pass no.';

  @override
  String get staffAll => 'All staff';

  @override
  String get staffInside => 'Inside';

  @override
  String get staffOutside => 'Outside';

  @override
  String get staffNoPermission =>
      'You can view staff, but recording their attendance needs permission from your supervisor.';

  @override
  String get noStaffFound => 'No staff found';

  @override
  String noStaffMatch(String query) {
    return 'No staff match \"$query\"';
  }

  @override
  String get staffRegisteredOnly =>
      'Only staff registered by the society office can be checked in.';

  @override
  String get gatePassCodeError => 'Enter the 6-digit gate pass code';

  @override
  String get gatePassTitle => 'Gate pass';

  @override
  String get gatePassInstructions =>
      'Ask the person carrying the items for the 6-digit code.';

  @override
  String get gatePassCodeLabel => 'Gate pass code';

  @override
  String get checkCode => 'Check code';

  @override
  String get noGatePassesToday => 'No gate passes for today';

  @override
  String get noGatePassWarning =>
      'No pass? Do not let furniture, appliances or boxes out. Call the flat.';

  @override
  String get sectionValidNow => 'Valid now';

  @override
  String get sectionLater => 'Later';

  @override
  String get kidExitTitle => 'Kid exit';

  @override
  String get searchChildHint => 'Search child or flat';

  @override
  String get kidPassRule =>
      'Let a child leave only on a pass that is valid now. No pass? Keep them at the gate and call the flat.';

  @override
  String get noKidPasses => 'No kid passes right now';

  @override
  String noKidPassesMatch(String query) {
    return 'No passes match \"$query\"';
  }

  @override
  String get kidPassesFromParents => 'Passes created by parents appear here.';

  @override
  String get sectionOutNow => 'Out now';

  @override
  String get markReturn => 'Mark return';

  @override
  String get sectionCanLeaveNow => 'Can leave now';

  @override
  String get markExit => 'Mark exit';

  @override
  String get emergencyAlertsTitle => 'Emergency alerts';

  @override
  String get raiseAlert => 'Raise alert';

  @override
  String get noEmergencyAlerts => 'No emergency alerts';

  @override
  String get alertsEmptyGuard =>
      'Alerts raised by residents appear here and on your home screen.';

  @override
  String get alertsEmptyResident =>
      'In an emergency, raise an alert to reach security at every gate instantly.';

  @override
  String get newVisitorTitle => 'New visitor entry';

  @override
  String get sendForApproval => 'Send for approval';

  @override
  String requestSentTo(String flat) {
    return 'Request sent to $flat. Waiting for approval.';
  }

  @override
  String get gateLabel => 'Gate';

  @override
  String yourAssignedGate(String gate) {
    return '$gate (your assigned gate)';
  }

  @override
  String get visitorName => 'Visitor name';

  @override
  String get fullNameHint => 'Full name';

  @override
  String get mobileNumber => 'Mobile number';

  @override
  String get visitorCategory => 'Visitor category';

  @override
  String get purposeOfVisit => 'Purpose of visit';

  @override
  String get orTypePurpose => 'Or type the purpose';

  @override
  String get visitorPhoto => 'Visitor photo';

  @override
  String get takeVisitorPhoto => 'Take a photo of the visitor';

  @override
  String get vehicleNumberOptional => 'Vehicle number (optional)';

  @override
  String get selectDeliveryType => 'Select a delivery type';

  @override
  String deliverySentForApproval(String flat) {
    return 'Sent to $flat for approval.';
  }

  @override
  String get deliveryNoApproval =>
      'No approval needed. Mark entry when the agent goes in.';

  @override
  String get deliveryEntryTitle => 'Delivery entry';

  @override
  String get registerDelivery => 'Register delivery';

  @override
  String get deliveryType => 'Delivery type';

  @override
  String get company => 'Company';

  @override
  String get orTypeCompany => 'Or type the company name';

  @override
  String get agentName => 'Agent name';

  @override
  String get agentNameHint => 'Delivery agent name';

  @override
  String get agentMobileOptional => 'Agent mobile (optional)';

  @override
  String get packages => 'Packages';

  @override
  String get fewerPackages => 'Fewer packages';

  @override
  String get morePackages => 'More packages';

  @override
  String get notesOptional => 'Notes (optional)';
}
