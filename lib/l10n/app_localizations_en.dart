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

  @override
  String todayAt(String time) {
    return 'Today, $time';
  }

  @override
  String yesterdayAt(String time) {
    return 'Yesterday, $time';
  }

  @override
  String tomorrowAt(String time) {
    return 'Tomorrow, $time';
  }

  @override
  String get justNow => 'Just now';

  @override
  String minutesAgo(int count) {
    return '$count min ago';
  }

  @override
  String hoursAgo(int count) {
    return '$count h ago';
  }

  @override
  String get yesterday => 'Yesterday';

  @override
  String get durationUnderMinute => 'under a minute';

  @override
  String durationMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String durationHours(int hours) {
    return '$hours h';
  }

  @override
  String durationHoursMinutes(int hours, int minutes) {
    return '$hours h $minutes min';
  }

  @override
  String validationRequired(String field) {
    return '$field is required';
  }

  @override
  String get validationThisField => 'This field';

  @override
  String get validationEnterMobile => 'Enter a mobile number';

  @override
  String get validationMobileDigits => 'Mobile number must be 10 digits';

  @override
  String get validationMobileInvalid => 'Enter a valid Indian mobile number';

  @override
  String get validationEnterOtp => 'Enter the 6-digit code';

  @override
  String get validationOtpDigits => 'The code must be 6 digits';

  @override
  String get validationName => 'Name';

  @override
  String validationTooShort(String field) {
    return '$field is too short';
  }

  @override
  String validationTooLong(String field) {
    return '$field is too long';
  }

  @override
  String validationLettersOnly(String field) {
    return '$field can only contain letters';
  }

  @override
  String get validationEmail => 'Enter a valid email address';

  @override
  String get validationVehicleNumber => 'Enter a valid vehicle number';

  @override
  String validationMinChars(String field, int min) {
    return '$field must be at least $min characters';
  }

  @override
  String validationMaxChars(String field, int max) {
    return '$field must be under $max characters';
  }

  @override
  String get takePhoto => 'Take photo';

  @override
  String get chooseFromGallery => 'Choose from gallery';

  @override
  String get cameraUnavailable =>
      'Could not open the camera or gallery. Check app permissions.';

  @override
  String get photoAdded => 'Photo added';

  @override
  String get tapToAddPhoto => 'Tap to add a photo';

  @override
  String get remove => 'Remove';

  @override
  String get selectHint => 'Select';

  @override
  String get noMatches => 'No matches';

  @override
  String get verificationCode => 'Verification code';

  @override
  String codeInputSemantics(String label, int length) {
    return '$label, $length digits';
  }

  @override
  String get addReasonOptional => 'Add a reason (optional)';

  @override
  String get noActivityToday => 'No activity yet today.';

  @override
  String get destinationTower => 'Destination tower';

  @override
  String towerLabel(String tower) {
    return 'Tower $tower';
  }

  @override
  String get destinationFlat => 'Destination flat';

  @override
  String get selectFlat => 'Select flat';

  @override
  String flatOption(String number, String label) {
    return 'Flat $number  ·  $label';
  }

  @override
  String get selectDestinationFlat => 'Select the destination flat';

  @override
  String get pageNotFound => 'Page not found';

  @override
  String get pageNotFoundMessage =>
      'This page doesn\'t exist or you don\'t have access to it.';

  @override
  String get goToHome => 'Go to home';

  @override
  String get loginTagline =>
      'Gate approvals, deliveries, daily help and society updates — all in one app.';

  @override
  String get residentsLabel => 'Residents';

  @override
  String get welcome => 'Welcome';

  @override
  String get loginPrompt =>
      'Sign in with the mobile number registered with your society.';

  @override
  String get continueWithMobile => 'Continue with mobile number';

  @override
  String get loginRolesNote =>
      'Residents and security staff use the same app. Your access and role are set up by your society office.';

  @override
  String get sendVerificationCode => 'Send verification code';

  @override
  String get enterMobileTitle => 'Enter your mobile number';

  @override
  String get enterMobileSubtitle =>
      'We\'ll send a 6-digit code to verify it\'s you.';

  @override
  String get mobileOnRecordNote =>
      'Use the number your society office has on record. Standard SMS charges may apply.';

  @override
  String codeResentTo(String mobile) {
    return 'A new code has been sent to $mobile';
  }

  @override
  String get codeExpired => 'Your code has expired';

  @override
  String get codeExpiredMessage =>
      'Request a new verification code to continue.';

  @override
  String get enterMobileNumber => 'Enter mobile number';

  @override
  String get verifyAndContinue => 'Verify and continue';

  @override
  String get verifyYourNumber => 'Verify your number';

  @override
  String otpSentTo(int length, String mobile) {
    return 'Enter the $length-digit code sent to $mobile';
  }

  @override
  String get changeNumber => 'Change number';

  @override
  String get didntGetCode => 'Didn\'t get the code?';

  @override
  String resendIn(String seconds) {
    return 'Resend in 0:$seconds';
  }

  @override
  String get resendCode => 'Resend code';

  @override
  String get onboarding1Title => 'Know who\'s at your gate';

  @override
  String get onboarding1Message =>
      'Approve or decline visitors in a tap, from anywhere. Invite guests in advance with a one-time code.';

  @override
  String get chipApproved => 'Approved';

  @override
  String get onboarding2Title => 'Deliveries and daily help, sorted';

  @override
  String get onboarding2Message =>
      'Get notified when parcels arrive and see when your domestic staff check in and out.';

  @override
  String get chipParcelAtGate => 'Parcel at gate';

  @override
  String get chipCheckedInSample => 'Checked in 8:05 AM';

  @override
  String get onboarding3Title => 'Your society, in one place';

  @override
  String get onboarding3Message =>
      'Read notices from the society office and raise complaints you can track to resolution.';

  @override
  String get chipNewNotice => 'New notice';

  @override
  String get chipInProgress => 'In progress';

  @override
  String get skip => 'Skip';

  @override
  String get getStarted => 'Get started';

  @override
  String get next => 'Next';

  @override
  String get profileUpdated => 'Profile updated';

  @override
  String get saveChanges => 'Save changes';

  @override
  String get continueLabel => 'Continue';

  @override
  String get completeProfile => 'Complete your profile';

  @override
  String profileSetupSubtitle(String mobile) {
    return 'Signed in as $mobile. Tell us your name so security staff and neighbours recognise you.';
  }

  @override
  String get fullName => 'Full name';

  @override
  String get nameExampleHint => 'e.g. Priya Sharma';

  @override
  String get emailOptional => 'Email address (optional)';

  @override
  String get profileManagedByOffice =>
      'Society, flat and role details are managed by your society office. Contact them if anything looks wrong.';

  @override
  String get settingUp => 'Setting things up';

  @override
  String get verifyingAccount =>
      'Verifying your account and loading your society details…';

  @override
  String get couldNotSignIn => 'We couldn\'t sign you in';

  @override
  String get backToLogin => 'Back to login';

  @override
  String towerFlatValue(String tower, String number) {
    return 'Tower $tower, Flat $number';
  }

  @override
  String get visitorStatusPending => 'Awaiting approval';

  @override
  String get visitorStatusApproved => 'Approved';

  @override
  String get visitorStatusRejected => 'Rejected';

  @override
  String get visitorStatusPreApproved => 'Pre-approved';

  @override
  String get visitorStatusInside => 'Inside';

  @override
  String get visitorStatusExited => 'Exited';

  @override
  String get visitorStatusCancelled => 'Cancelled';

  @override
  String get visitorStatusExpired => 'Expired';

  @override
  String waitingSince(String time) {
    return 'Waiting since $time';
  }

  @override
  String get inviteActive => 'Invite active';

  @override
  String validUntil(String time) {
    return 'Valid until $time';
  }

  @override
  String enteredAt(String time) {
    return 'Entered $time';
  }

  @override
  String exitedAt(String time) {
    return 'Exited $time';
  }

  @override
  String rejectVisitorQuestion(String name) {
    return 'Reject $name?';
  }

  @override
  String get rejectVisitor => 'Reject visitor';

  @override
  String get reasonNotExpecting => 'Not expecting anyone';

  @override
  String get reasonNotAtHome => 'Not at home';

  @override
  String get reasonUnknownPerson => 'Unknown person';

  @override
  String get reject => 'Reject';

  @override
  String get approve => 'Approve';

  @override
  String get markEntry => 'Mark entry';

  @override
  String entryRecordedFor(String name) {
    return 'Entry recorded for $name.';
  }

  @override
  String get recordExit => 'Record exit';

  @override
  String get recordExitQuestion => 'Record exit?';

  @override
  String leavingNow(String name, String flat) {
    return '$name ($flat) is leaving the premises now.';
  }

  @override
  String exitRecordedFor(String name) {
    return 'Exit recorded for $name.';
  }

  @override
  String inviteCodeSemantics(String digits) {
    return 'Invite code $digits';
  }

  @override
  String get copyInviteMessage => 'Copy invite message';

  @override
  String get inviteMessageCopiedPaste =>
      'Invite message copied. Paste it in any chat app.';

  @override
  String validFromTo(String from, String until) {
    return 'Valid $from – $until';
  }

  @override
  String get inviteNoApprovalNeeded =>
      'The guard verifies this code at the gate. No approval call needed.';

  @override
  String get visitorDetails => 'Visitor details';

  @override
  String get details => 'Details';

  @override
  String get visitorId => 'Visitor ID';

  @override
  String callName(String name) {
    return 'Call $name';
  }

  @override
  String get visitorType => 'Visitor type';

  @override
  String get purpose => 'Purpose';

  @override
  String get vehicle => 'Vehicle';

  @override
  String get guests => 'Guests';

  @override
  String get invited => 'Invited';

  @override
  String get requested => 'Requested';

  @override
  String byName(String name) {
    return 'by $name';
  }

  @override
  String get entry => 'Entry';

  @override
  String get exit => 'Exit';

  @override
  String get insideFor => 'Inside for';

  @override
  String get timeInside => 'Time inside';

  @override
  String get activity => 'Activity';

  @override
  String get noResponseYet => 'No response yet';

  @override
  String noResponseMessage(String duration) {
    return 'Waiting $duration. You can call the resident or cancel this request.';
  }

  @override
  String waitingForFlat(String flat) {
    return 'Waiting for $flat';
  }

  @override
  String get residentNotified =>
      'The resident has been notified. This screen updates automatically.';

  @override
  String waitingAtGate(String gate) {
    return 'Waiting at $gate';
  }

  @override
  String get theGate => 'the gate';

  @override
  String get approveOrReject =>
      'Approve to let security allow entry, or reject to deny it.';

  @override
  String get approvedByResident => 'Approved by resident';

  @override
  String get markEntryWhenWalksIn => 'Mark entry when the visitor walks in.';

  @override
  String get entryNotPermitted => 'Entry not permitted';

  @override
  String get residentDeclined => 'The resident declined this visitor.';

  @override
  String reasonValue(String reason) {
    return 'Reason: $reason';
  }

  @override
  String get currentlyInside => 'Currently inside';

  @override
  String get cancelInviteQuestion => 'Cancel this invite?';

  @override
  String get cancelRequestQuestion => 'Cancel this request?';

  @override
  String inviteCancelMessage(String name, String code) {
    return '$name will no longer be able to enter with code $code.';
  }

  @override
  String requestWithdrawMessage(String name) {
    return 'The request for $name will be withdrawn and the resident will no longer be asked.';
  }

  @override
  String get cancelInvite => 'Cancel invite';

  @override
  String get cancelRequest => 'Cancel request';

  @override
  String get keep => 'Keep';

  @override
  String get inviteCancelled => 'Invite cancelled.';

  @override
  String get requestCancelled => 'Request cancelled.';

  @override
  String get copyInvite => 'Copy invite';

  @override
  String get inviteMessageCopied => 'Invite message copied.';

  @override
  String get deliveryStatusPending => 'Awaiting approval';

  @override
  String get deliveryStatusApproved => 'Approved';

  @override
  String get deliveryStatusRejected => 'Rejected';

  @override
  String get deliveryStatusLeftAtGate => 'At security desk';

  @override
  String get deliveryStatusEntered => 'Agent inside';

  @override
  String get deliveryStatusCompleted => 'Completed';

  @override
  String get deliveryStatusCancelled => 'Cancelled';

  @override
  String packagesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count packages',
      one: '1 package',
    );
    return '$_temp0';
  }

  @override
  String get rejectDeliveryQuestion => 'Reject this delivery?';

  @override
  String rejectDeliveryMessage(String company) {
    return 'Security will turn away the $company agent.';
  }

  @override
  String get deliveryRejected => 'Delivery rejected.';

  @override
  String get atGate => 'At gate';

  @override
  String get keptAtGateMessage => 'Security will keep it at the gate.';

  @override
  String get deliveryApproved => 'Delivery approved.';

  @override
  String get entryRecorded => 'Entry recorded.';

  @override
  String get exitRecorded => 'Exit recorded.';

  @override
  String get deliveryDetails => 'Delivery details';

  @override
  String get deliveryAtGate => 'Delivery at the gate';

  @override
  String get deliveryApproveOptions =>
      'Approve to let the agent come up, ask security to keep it at the gate, or reject it.';

  @override
  String get keptAtSecurityDesk => 'Kept at the security desk';

  @override
  String get handOverWhenCollected =>
      'Hand it over when the resident collects it.';

  @override
  String collectFromDesk(String gate) {
    return 'Collect it from the security desk at $gate.';
  }

  @override
  String get residentRejectedDelivery => 'The resident rejected this delivery.';

  @override
  String get allowedBySocietyRules => 'Allowed by society rules';

  @override
  String get markEntryWhenAgentGoesIn => 'Mark entry when the agent goes in.';

  @override
  String get deliveryId => 'Delivery ID';

  @override
  String get category => 'Category';

  @override
  String get deliveryAgent => 'Delivery agent';

  @override
  String get callAgent => 'Call agent';

  @override
  String get flat => 'Flat';

  @override
  String get approval => 'Approval';

  @override
  String get approvalRequired => 'Resident approval required';

  @override
  String get approvalNotRequired => 'Not required for this category';

  @override
  String get notes => 'Notes';

  @override
  String get arrived => 'Arrived';

  @override
  String get statusHistory => 'Status history';

  @override
  String checkedInAt(String time) {
    return 'Checked in $time';
  }

  @override
  String leftAt(String time) {
    return 'Left $time';
  }

  @override
  String get noRecentEntries => 'No recent entries';

  @override
  String get noStaffPermission =>
      'You do not have permission to record staff attendance.';

  @override
  String get checkOut => 'Check out';

  @override
  String get checkIn => 'Check in';

  @override
  String staffCheckedOut(String name) {
    return '$name checked out.';
  }

  @override
  String staffCheckedIn(String name) {
    return '$name checked in.';
  }

  @override
  String get nowLabel => 'now';

  @override
  String get staffProfile => 'Staff profile';

  @override
  String get currentStatus => 'Current status';

  @override
  String get mobile => 'Mobile';

  @override
  String get assignedFlats => 'Assigned flats';

  @override
  String get staffPass => 'Staff pass';

  @override
  String get workingSince => 'Working since';

  @override
  String get attendanceHistory => 'Attendance history';

  @override
  String get attendanceHistorySub => 'Entries and exits recorded at the gate';

  @override
  String get noAttendanceYet => 'No attendance recorded yet.';

  @override
  String get loadingEllipsis => 'Loading…';

  @override
  String get showMore => 'Show more';

  @override
  String get statusCancelled => 'Cancelled';

  @override
  String get statusExpired => 'Expired';

  @override
  String get startsLater => 'Starts later';

  @override
  String get notValidYet => 'Not valid yet';

  @override
  String validFrom(String time) {
    return 'Valid from $time.';
  }

  @override
  String get gpPhaseExited => 'Items let out';

  @override
  String get gpPhaseRejected => 'Stopped at gate';

  @override
  String get gpPurposeShifting => 'Shifting out';

  @override
  String get gpPurposeRepair => 'Repair / service';

  @override
  String get gpPurposeSale => 'Sold';

  @override
  String get gpPurposeDonation => 'Donation';

  @override
  String get gpPurposeOther => 'Other';

  @override
  String codeValue(String code) {
    return 'Code $code';
  }

  @override
  String gatePassCodeSemantics(String digits) {
    return 'Gate pass code $digits';
  }

  @override
  String copyMessageFor(String name) {
    return 'Copy message for $name';
  }

  @override
  String messageCopiedSendTo(String name) {
    return 'Message copied. Send it to $name in any chat app.';
  }

  @override
  String gpShareWith(String name) {
    return 'Share it with $name. Security checks the code and the items before letting them out.';
  }

  @override
  String get gpCancelQuestion => 'Cancel this gate pass?';

  @override
  String gpCancelMessage(String code) {
    return 'Security will not let the items out with code $code.';
  }

  @override
  String get cancelPass => 'Cancel pass';

  @override
  String get keepIt => 'Keep it';

  @override
  String get gpCancelled => 'Gate pass cancelled.';

  @override
  String get gpStopQuestion => 'Stop these items?';

  @override
  String get stopAtGate => 'Stop at gate';

  @override
  String get gpStopHint => 'Why? The resident will see this.';

  @override
  String get gpReasonMismatch => 'Items do not match the pass';

  @override
  String get gpReasonWrongPerson => 'Not the person named on the pass';

  @override
  String get gpReasonMoreItems => 'More items than listed';

  @override
  String get gpAddReason => 'Add a reason so the resident knows what to fix.';

  @override
  String get gpItemsStopped => 'Items stopped. The resident has been told why.';

  @override
  String get stop => 'Stop';

  @override
  String get allowExit => 'Allow exit';

  @override
  String get gpItemsLetOut => 'Items let out. The resident has been notified.';

  @override
  String get gpCheckItemsMatch =>
      'Check that the items and the person match the pass, then allow the exit.';

  @override
  String get stoppedAtGate => 'Stopped at the gate';

  @override
  String get noReasonGiven => 'No reason given';

  @override
  String get gpCreateNewPass =>
      'Create a new pass if the items still need to go out.';

  @override
  String get gpNotValidMessage => 'Do not let these items out. Call the flat.';

  @override
  String get items => 'Items';

  @override
  String itemsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items',
      one: '1 item',
    );
    return '$_temp0';
  }

  @override
  String get valid => 'Valid';

  @override
  String get carriedBy => 'Carried by';

  @override
  String get createdBy => 'Created by';

  @override
  String get stopped => 'Stopped';

  @override
  String get letOut => 'Let out';

  @override
  String get kidAlone => 'Alone';

  @override
  String kidWith(String name) {
    return 'With $name';
  }

  @override
  String get kidOverdue => 'Overdue';

  @override
  String get kidBackHome => 'Back home';

  @override
  String kidLeftBackBy(String time, String back) {
    return 'Left $time · back by $back';
  }

  @override
  String kidNotBackYet(String name) {
    return '$name is not back yet';
  }

  @override
  String kidIsOut(String name) {
    return '$name is out';
  }

  @override
  String get kidCancelQuestion => 'Cancel this pass?';

  @override
  String kidCancelMessage(String name) {
    return 'Security will not let $name leave on it.';
  }

  @override
  String get passCancelled => 'Pass cancelled.';

  @override
  String get kidExitPassTitle => 'Kid exit pass';

  @override
  String kidExitRecorded(String name) {
    return '$name\'s exit recorded. The parents are notified.';
  }

  @override
  String kidReturnRecorded(String name) {
    return '$name is back. The parents are notified.';
  }

  @override
  String get callParent => 'Call parent';

  @override
  String kidCanLeaveNow(String name) {
    return '$name can leave now';
  }

  @override
  String kidSecurityWillLetOut(String name, String time) {
    return 'Security will let $name out until $time.';
  }

  @override
  String kidAskToWait(String name) {
    return 'Ask $name to wait or call the parent.';
  }

  @override
  String kidLeftAt(String time, String back) {
    return 'Left at $time. Expected back by $back.';
  }

  @override
  String kidLeftAtThrough(String time, String gate, String back) {
    return 'Left at $time through $gate. Expected back by $back.';
  }

  @override
  String kidOverdueGuard(String time) {
    return 'Was expected back by $time. Call the parent.';
  }

  @override
  String kidOverdueParent(String time, String name) {
    return 'Was expected back by $time. Call $name or security.';
  }

  @override
  String get kidNotValidMessage =>
      'Do not let the child leave on this pass. Keep them at the gate and call the flat.';

  @override
  String get going => 'Going';

  @override
  String get whereTo => 'Where to';

  @override
  String get leftLabel => 'Left';

  @override
  String get backLabel => 'Back';

  @override
  String get alertTitleMedical => 'Medical emergency';

  @override
  String get alertTitleFire => 'Fire';

  @override
  String get alertTitleSecurity => 'Security threat';

  @override
  String get alertTitleLiftStuck => 'Lift stuck';

  @override
  String get alertTitleAnimal => 'Animal / pest';

  @override
  String get alertTitleOther => 'Emergency';

  @override
  String get alertCategoryMedical => 'Medical';

  @override
  String get alertCategoryOther => 'Other emergency';

  @override
  String get alertStatusWaiting => 'Waiting for security';

  @override
  String get alertStatusSeen => 'Seen by security';

  @override
  String get alertStatusOnTheWay => 'Security on the way';

  @override
  String get alertStatusResolved => 'Resolved';

  @override
  String get alertGuardNew => 'New · not acknowledged';

  @override
  String get alertGuardAcknowledged => 'Acknowledged';

  @override
  String get alertGuardResponding => 'Responding';

  @override
  String raisedBy(String name) {
    return 'Raised by $name';
  }

  @override
  String get alertStepSent => 'Alert sent to security';

  @override
  String alertStatusSemantics(String status) {
    return 'Alert status: $status';
  }

  @override
  String get cancelledByResident => 'Cancelled by the resident';

  @override
  String cancelledByResidentAt(String time) {
    return 'Cancelled by the resident at $time';
  }

  @override
  String activeEmergencies(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count active emergencies',
      one: 'Active emergency',
    );
    return '$_temp0';
  }

  @override
  String get viewAll => 'View all';

  @override
  String alertAtFlatSemantics(String title, String flat, String detail) {
    return '$title at $flat, $detail';
  }

  @override
  String get alertCancelQuestion => 'Cancel this alert?';

  @override
  String get cancelAlert => 'Cancel alert';

  @override
  String get reasonOptional => 'Reason (optional)';

  @override
  String get alertReasonFalseAlarm => 'False alarm';

  @override
  String get alertReasonNoLongerNeeded => 'Help is no longer needed';

  @override
  String get alertReasonMistake => 'Sent by mistake';

  @override
  String get alertCancelledMsg =>
      'Alert cancelled. Security has been told to stand down.';

  @override
  String get closeAlertTitle => 'Close this alert';

  @override
  String get markResolved => 'Mark resolved';

  @override
  String get whatWasDone => 'What was done? (optional)';

  @override
  String get alertNoteUnderControl => 'Situation under control';

  @override
  String get alertNoteAmbulance => 'Ambulance called';

  @override
  String get alertNoteLiftTechnician => 'Lift technician called';

  @override
  String get alertNoteFireBrigade => 'Fire brigade called';

  @override
  String get alertResolvedMsg =>
      'Alert resolved. The family has been informed.';

  @override
  String get alertAcknowledgedMsg =>
      'Acknowledged. The family can see you are on it.';

  @override
  String get emergencyAlertTitle => 'Emergency alert';

  @override
  String get callSecurity => 'Call security';

  @override
  String get imOnMyWay => 'I\'m on my way';

  @override
  String get familyToldOnWay => 'The family has been told you are on the way.';

  @override
  String get call => 'Call';

  @override
  String get alertingSecurity => 'Alerting security…';

  @override
  String seenYourAlert(String name) {
    return '$name has seen your alert';
  }

  @override
  String isOnTheWay(String name) {
    return '$name is on the way';
  }

  @override
  String get securityLabel => 'Security';

  @override
  String get stayWhereYouAre =>
      'Stay where you are if it is safe. This screen updates automatically.';

  @override
  String get raisedByLabel => 'Raised by';

  @override
  String get raisedLabel => 'Raised';

  @override
  String get familyAlerted => 'Family alerted';

  @override
  String get cancellationReason => 'Cancellation reason';

  @override
  String get resolution => 'Resolution';

  @override
  String get acknowledge => 'Acknowledge';

  @override
  String get notifTypeVisitorRequests => 'Visitor approval requests';

  @override
  String get notifTypeVisitorApproved => 'Visitor approved';

  @override
  String get notifTypeVisitorRejected => 'Visitor rejected';

  @override
  String get notifTypeVisitorEntered => 'Visitor entered';

  @override
  String get notifTypeDeliveries => 'Deliveries';

  @override
  String get notifTypeDomesticHelp => 'Domestic help arrival';

  @override
  String get notifTypeComplaints => 'Complaint updates';

  @override
  String get notifTypeAnnouncements => 'Society announcements';

  @override
  String get notifTypeParking => 'Vehicles & parking';

  @override
  String get notifTypeEmergency => 'Emergency alerts';

  @override
  String get notifTypeEmergencyUpdates => 'Emergency alert updates';

  @override
  String get notifTypeKidExit => 'Kids leaving & returning';

  @override
  String get notifTypeGatePass => 'Gate pass checks';

  @override
  String get notifTypePolls => 'New polls';

  @override
  String get notifTypeEvents => 'Society events';

  @override
  String get notifTypeAmenityBookings => 'Amenity bookings';

  @override
  String get notifTypeMaintenanceBills => 'Maintenance bills';

  @override
  String get notifTypeOther => 'Other updates';

  @override
  String get notificationsTitle => 'Notifications';

  @override
  String get markAllRead => 'Mark all read';

  @override
  String get allCaughtUp => 'You\'re all caught up';

  @override
  String get notificationsEmptyMessage =>
      'Visitor requests, deliveries and society updates will show up here.';

  @override
  String get unreadNotification => 'Unread notification';

  @override
  String notificationsUnread(int count) {
    return 'Notifications, $count unread';
  }

  @override
  String get newNotification => 'New notification';

  @override
  String get view => 'View';

  @override
  String get pushOn => 'Push notifications are on for this device.';

  @override
  String get pushBlocked =>
      'Notifications are blocked. Turn them on in your phone settings.';

  @override
  String get pushUnsupported =>
      'Push notifications are not configured for this build.';

  @override
  String get pushNotGranted => 'Notification permission was not granted.';

  @override
  String get pushUnavailable => 'Push notifications unavailable';

  @override
  String get pushUnavailableMessage =>
      'Firebase is not configured for this build. Notifications still appear in the in-app list.';

  @override
  String get deviceNotifications => 'Device notifications';

  @override
  String get allowNotificationsMessage =>
      'Allow notifications so you never miss someone at the gate.';

  @override
  String get allowNotifications => 'Allow notifications';

  @override
  String get notifyMeAbout => 'Notify me about';

  @override
  String get alwaysOnSafety => 'Always on — needed for your safety';

  @override
  String get alwaysOnApprovals => 'Always on — needed for gate approvals';

  @override
  String get societyAndFlat => 'Society & flat';

  @override
  String get assignment => 'Assignment';

  @override
  String get verified => 'Verified';

  @override
  String get society => 'Society';

  @override
  String get towerWing => 'Tower / wing';

  @override
  String get flats => 'Flats';

  @override
  String get occupancy => 'Occupancy';

  @override
  String get owner => 'Owner';

  @override
  String get tenant => 'Tenant';

  @override
  String get assignedGate => 'Assigned gate';

  @override
  String get shift => 'Shift';

  @override
  String get societyDetailsSwitch => 'Society details & switch society';

  @override
  String get societyDetailsParking => 'Society details & parking rules';

  @override
  String switchToSociety(String name) {
    return 'Switch to $name?';
  }

  @override
  String switchSocietyMessage(String role, String society) {
    return 'The app will show your $role account, flats and parking in $society.';
  }

  @override
  String get switchSociety => 'Switch society';

  @override
  String nowUsingSociety(String name) {
    return 'Now using $name.';
  }

  @override
  String get switchingNote =>
      'Switching changes which society the app works in. Your access in each society is decided by its office.';

  @override
  String get membershipActive => 'Active';

  @override
  String get membershipPending => 'Awaiting approval';

  @override
  String get membershipInactive => 'Inactive';

  @override
  String get current => 'Current';

  @override
  String get managedFromAdmin => 'Managed from the admin dashboard';

  @override
  String get switchLabel => 'Switch';

  @override
  String get mySociety => 'My society';

  @override
  String get addressContacts => 'Address & contacts';

  @override
  String get yourAssignment => 'Your assignment';

  @override
  String get yourFlats => 'Your flats';

  @override
  String get yourFlat => 'Your flat';

  @override
  String get societyMemberships => 'Society memberships';

  @override
  String get parkingRules => 'Parking rules';

  @override
  String get openVehiclesParking => 'Open vehicles & parking';

  @override
  String get manageParkingVehicles => 'Manage parking & vehicles';

  @override
  String get residentLabel => 'Resident';

  @override
  String get activeMember => 'Active member';

  @override
  String get membershipPendingLabel => 'Membership pending';

  @override
  String get address => 'Address';

  @override
  String get societyOffice => 'Society office';

  @override
  String get callSocietyOffice => 'Call the society office';

  @override
  String get email => 'Email';

  @override
  String get officeHours => 'Office hours';

  @override
  String get societyCode => 'Society code';

  @override
  String floorsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count floors',
      one: '1 floor',
    );
    return '$_temp0';
  }

  @override
  String wingsList(String list) {
    return 'wings $list';
  }

  @override
  String flatValue(String label) {
    return 'Flat $label';
  }

  @override
  String get primary => 'Primary';

  @override
  String get tower => 'Tower';

  @override
  String get wing => 'Wing';

  @override
  String get floor => 'Floor';

  @override
  String get flatNumber => 'Flat number';

  @override
  String get typeAndSize => 'Type & size';

  @override
  String areaSqft(String value) {
    return '$value sq ft';
  }

  @override
  String get noParkingRules => 'No parking rules published yet.';

  @override
  String get visitorParkingOffered => 'Visitor parking offered';

  @override
  String get noVisitorParking => 'No visitor parking';

  @override
  String get paidParkingOffered => 'Paid parking offered';

  @override
  String get noPaidParking => 'No paid parking';

  @override
  String maxVehiclesPerFlat(int count) {
    return 'Up to $count vehicles per flat';
  }

  @override
  String get parkingAreas => 'Parking areas';

  @override
  String get configuredByOffice => 'Configured by the society office';

  @override
  String levelValue(String level) {
    return 'Level $level';
  }

  @override
  String get reserved => 'Reserved';

  @override
  String slotsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count slots',
      one: '1 slot',
    );
    return '$_temp0';
  }

  @override
  String get pkVehicleCar => 'Car';

  @override
  String get pkVehicleBike => 'Bike';

  @override
  String get pkVehicleScooter => 'Scooter';

  @override
  String get pkVehicleOther => 'Other';

  @override
  String get pkRegNotSubmitted => 'Not submitted';

  @override
  String get pkRegPending => 'Pending approval';

  @override
  String get pkRegApproved => 'Approved';

  @override
  String get pkRegRejected => 'Rejected';

  @override
  String get pkRegSuspended => 'Suspended';

  @override
  String get pkUsageResident => 'Resident';

  @override
  String get pkUsageVisitor => 'Visitor';

  @override
  String get pkUsagePaid => 'Paid';

  @override
  String get pkUsageSociety => 'Society vehicles';

  @override
  String get pkUsageStaff => 'Management staff';

  @override
  String get pkUsageService => 'Service & maintenance';

  @override
  String get pkUsageEmergency => 'Emergency';

  @override
  String get pkUsageCommon => 'Common use';

  @override
  String get pkUsageReserved => 'Reserved';

  @override
  String get pkCategoryResident => 'Resident';

  @override
  String get pkCategoryVisitor => 'Visitor';

  @override
  String get pkCategoryPaid => 'Paid parking';

  @override
  String get pkCategorySociety => 'Society vehicle';

  @override
  String get pkCategoryStaff => 'Staff';

  @override
  String get pkCategoryService => 'Service';

  @override
  String get pkCategoryEmergency => 'Emergency';

  @override
  String get pkAllocPermanent => 'Permanent';

  @override
  String get pkAllocTemporary => 'Temporary';

  @override
  String get pkAllocVisitor => 'Visitor';

  @override
  String get pkAllocPaid => 'Paid';

  @override
  String get pkAllocSociety => 'Society';

  @override
  String get pkAllocActive => 'Active';

  @override
  String get pkAllocPending => 'Pending';

  @override
  String get pkAllocExpired => 'Expired';

  @override
  String get pkAllocRevoked => 'Revoked';

  @override
  String get pkAllocSuspended => 'Suspended';

  @override
  String get pkPermitResident => 'Resident permit';

  @override
  String get pkPermitTemporary => 'Temporary permit';

  @override
  String get pkPermitVisitor => 'Visitor permit';

  @override
  String get pkPermitPaidMonthly => 'Monthly paid permit';

  @override
  String get pkPermitSociety => 'Society vehicle permit';

  @override
  String get pkPermitStaff => 'Staff permit';

  @override
  String get pkPermitService => 'Service permit';

  @override
  String get pkPermitEmergency => 'Emergency permit';

  @override
  String get pkPermitActive => 'Active';

  @override
  String get pkPermitPendingPayment => 'Payment pending';

  @override
  String get pkPermitExpired => 'Expired';

  @override
  String get pkPermitRevoked => 'Revoked';

  @override
  String get pkPermitSuspended => 'Suspended';

  @override
  String get pkRequestAdditionalSlot => 'Additional permanent slot';

  @override
  String get pkRequestTemporaryPermit => 'Temporary parking permit';

  @override
  String get pkRequestVisitorSlot => 'Visitor parking';

  @override
  String get pkRequestPaidPermit => 'Monthly paid permit';

  @override
  String get pkRequestPending => 'Pending';

  @override
  String get pkRequestApproved => 'Approved';

  @override
  String get pkRequestRejected => 'Rejected';

  @override
  String get pkRequestExpired => 'Expired';

  @override
  String get pkRequestCancelled => 'Cancelled';

  @override
  String get pkSessionInside => 'Inside';

  @override
  String get pkSessionOverstay => 'Overstay';

  @override
  String get pkSessionExited => 'Exited';

  @override
  String get pkSessionCancelled => 'Cancelled';

  @override
  String get pkPayNoCharge => 'No charge';

  @override
  String get pkPayPending => 'Payment pending';

  @override
  String get pkPayPaid => 'Paid';

  @override
  String get pkPayFailed => 'Failed';

  @override
  String get pkPayRefunded => 'Refunded';

  @override
  String get pkPayWaived => 'Waived';

  @override
  String get pkMethodCash => 'Cash';

  @override
  String get pkMethodUpiAtGate => 'UPI at the gate';

  @override
  String get pkMethodCardAtGate => 'Card at the gate';

  @override
  String get pkMethodUpi => 'UPI';

  @override
  String get pkMethodBankTransfer => 'Bank transfer';

  @override
  String get pkMethodOnline => 'Online';

  @override
  String get pkMethodWaiver => 'Waiver';

  @override
  String get pkPerHour => 'per hour';

  @override
  String get pkPerDay => 'per day';

  @override
  String get pkPerMonth => 'per month';

  @override
  String get pkDecisionAllowed => 'Entry authorised';

  @override
  String get pkDecisionAlreadyInside => 'Already inside';

  @override
  String get pkDecisionNeedsApproval => 'Needs resident approval';

  @override
  String get pkDecisionNotRegistered => 'Not registered';

  @override
  String get pkDecisionDenied => 'Entry not allowed';

  @override
  String get pkSlotFree => 'Free';

  @override
  String get pkSlotOccupied => 'Occupied';

  @override
  String get pkSlotReserved => 'Allotted / booked';

  @override
  String get pkSlotClosed => 'Closed';

  @override
  String get vehicleEntryTitle => 'Vehicle entry';

  @override
  String get confirmEntryQuestion => 'Confirm entry?';

  @override
  String get startPaidParkingQuestion => 'Start paid parking?';

  @override
  String confirmEnteringThrough(String vehicle, String gate) {
    return 'Confirm $vehicle is entering through $gate now.';
  }

  @override
  String directToSlot(String slot) {
    return 'Direct it to slot $slot.';
  }

  @override
  String chargesCalculatedAtExit(String amount, String unit) {
    return 'Charges at $amount $unit are calculated by the server at exit.';
  }

  @override
  String get recordEntry => 'Record entry';

  @override
  String get startPaidParking => 'Start paid parking';

  @override
  String get vehicleNumber => 'Vehicle number';

  @override
  String get verifyVehicle => 'Verify vehicle';

  @override
  String get serverChecksNote =>
      'The server checks registration, permits, visitor approval and parking capacity before entry.';

  @override
  String get verifyAgain => 'Verify again';

  @override
  String get confirmEntry => 'Confirm entry';

  @override
  String get openSessionRecordExit => 'Open session · record exit';

  @override
  String get openVisitorRequest => 'Open visitor request';

  @override
  String get registerVisitorForApproval => 'Register visitor for approval';

  @override
  String get doNotAllowEntry => 'Do not allow entry';

  @override
  String get serverNotAuthorised =>
      'The server did not authorise this vehicle. Contact your supervisor if the driver disputes it.';

  @override
  String get paidParking => 'Paid parking';

  @override
  String get ratesBySociety => 'Rates configured by the society';

  @override
  String get estimateTwoHours => 'Estimate for 2 hours';

  @override
  String get showEstimateTwoHours => 'Show estimate for 2 hours';

  @override
  String get visitorLabel => 'Visitor';

  @override
  String get slot => 'Slot';

  @override
  String get permit => 'Permit';

  @override
  String get allowedUntil => 'Allowed until';

  @override
  String checkValidUntil(String time) {
    return 'This check is valid until $time.';
  }

  @override
  String get entryRecordedTitle => 'Entry recorded';

  @override
  String atServerTime(String time) {
    return 'At $time (server time)';
  }

  @override
  String get assignedSlot => 'Assigned slot';

  @override
  String get anyFreeSlot => 'Any free slot in the area';

  @override
  String get validParkingPeriod => 'Valid parking period';

  @override
  String untilTime(String time) {
    return 'Until $time';
  }

  @override
  String get type => 'Type';

  @override
  String get visitorCheckInRecorded =>
      'The visitor check-in was recorded with this entry.';

  @override
  String chargesCollectedAtExit(String amount, String unit) {
    return 'Charges: $amount $unit, collected at exit.';
  }

  @override
  String get openSession => 'Open session';

  @override
  String get vehiclesAndParking => 'Vehicles & parking';

  @override
  String get searchVehicles => 'Search vehicles';

  @override
  String get vehicleActions => 'Vehicle actions';

  @override
  String get vehiclesInside => 'Vehicles inside';

  @override
  String get todaysEntries => 'Today\'s entries';

  @override
  String get todaysExits => 'Today\'s exits';

  @override
  String get visitorVehiclesExpected => 'Visitor vehicles expected';

  @override
  String get slotsFree => 'Slots free';

  @override
  String get pendingParkingRequests => 'Pending parking requests';

  @override
  String get paidSessions => 'Paid sessions';

  @override
  String get overstays => 'Overstays';

  @override
  String get parkingAvailability => 'Parking availability';

  @override
  String get slotMap => 'Slot map';

  @override
  String get recentVehicleMovements => 'Recent vehicle movements';

  @override
  String get allSessions => 'All sessions';

  @override
  String get noVehicleMovements => 'No vehicle movements yet';

  @override
  String get verifyThenRecord => 'Verify, then record entry';

  @override
  String get vehicleExit => 'Vehicle Exit';

  @override
  String get chargesAndExit => 'Charges and exit';

  @override
  String get searchVehicle => 'Search Vehicle';

  @override
  String get searchVehicleSub => 'Number, flat, slot, permit';

  @override
  String get societyVehicles => 'Society Vehicles';

  @override
  String get societyVehiclesSub => 'Society, staff, service';

  @override
  String get offDutyParkingMessage =>
      'Start your shift before verifying vehicles or recording entries and exits.';

  @override
  String slotNumber(String number) {
    return 'Slot $number';
  }

  @override
  String get searchHintVehicle => 'Vehicle number, e.g. MH12AB';

  @override
  String get searchHintFlat => 'Flat, e.g. A-1204';

  @override
  String get searchHintSlot => 'Slot, e.g. B1-012';

  @override
  String get searchHintPermit => 'Permit number, e.g. GW-RES-0142';

  @override
  String get societyStaffVehicles => 'Society & staff vehicles';

  @override
  String get vehicleNo => 'Vehicle no.';

  @override
  String get all => 'All';

  @override
  String get findSocietyVehicle => 'Find a society or staff vehicle';

  @override
  String get societySearchHelp =>
      'Type part of the number or permit (e.g. \"MH12S\" or \"GW-STF\"). Society, staff, service and emergency vehicles are authorised by their permit.';

  @override
  String get searchMinChars =>
      'Type at least 2 characters. Only details security needs are shown.';

  @override
  String get noVehicleFound => 'No vehicle found';

  @override
  String get checkNumberOrVerify =>
      'Check the number, or verify it at Vehicle Entry to see what the server says.';

  @override
  String untilLower(String date) {
    return 'until $date';
  }

  @override
  String get openSessionExit => 'Open session · exit';

  @override
  String get verifyForEntry => 'Verify for entry';

  @override
  String get vehicleExitTitle => 'Vehicle exit';

  @override
  String get parkingSessions => 'Parking sessions';

  @override
  String get searchSessionsHint => 'Search number, flat, slot or visitor';

  @override
  String get allTypes => 'All types';

  @override
  String get chargeableOnly => 'Chargeable only';

  @override
  String get noVehiclesHere => 'No vehicles here';

  @override
  String get noMatchingVehicles => 'No matching vehicles';

  @override
  String get vehiclesAppearAfterEntry =>
      'Vehicles appear here after their entry is recorded.';

  @override
  String get tryAnotherFilter => 'Try another filter.';

  @override
  String get collectChargesExit => 'Collect charges · exit';

  @override
  String vehicleNumberSemantics(String number) {
    return 'Vehicle number $number';
  }

  @override
  String get permissionRequired => 'Permission required';

  @override
  String get vehiclePermissionMessage =>
      'Vehicle entry and parking need the \"Vehicle entry\" permission. Ask your supervisor to enable it.';

  @override
  String get feeEstimate => 'Fee estimate';

  @override
  String get fromServer => 'From server';

  @override
  String get subtotal => 'Subtotal';

  @override
  String get tax => 'Tax';

  @override
  String get total => 'Total';

  @override
  String quoteFootnote(String time) {
    return 'Calculated by the society server at $time. The final amount is confirmed by the server.';
  }

  @override
  String quoteFootnoteWithExpiry(String time, String until) {
    return 'Calculated by the society server at $time, valid until $until. The final amount is confirmed by the server.';
  }

  @override
  String get pkKindPaid => 'paid';

  @override
  String availabilityNone(String kind) {
    return 'No $kind parking free for this time';
  }

  @override
  String slotFreesAround(String time) {
    return 'A slot frees up around $time.';
  }

  @override
  String get paidAlternative => 'Paid parking is available instead.';

  @override
  String get tryDifferentTime => 'Try a different time.';

  @override
  String get twoWheeler => 'two-wheeler';

  @override
  String slotsFreeOf(int available, int total, String kind, String type) {
    return '$available of $total $kind $type slots free';
  }

  @override
  String get parkingSession => 'Parking session';

  @override
  String get charges => 'Charges';

  @override
  String get parkingSlot => 'Parking slot';

  @override
  String get notAssigned => 'Not assigned';

  @override
  String get duration => 'Duration';

  @override
  String get authorisedUntil => 'Authorised until';

  @override
  String get recordedBy => 'Recorded by';

  @override
  String get noChargeForVehicle => 'No charge for this vehicle';

  @override
  String get rate => 'Rate';

  @override
  String get dueNowEstimate => 'Due now (server estimate)';

  @override
  String get paidSoFar => 'Paid so far';

  @override
  String get paymentStatus => 'Payment status';

  @override
  String get viewReceipt => 'View receipt';

  @override
  String recordAmountReceivedQuestion(String amount) {
    return 'Record $amount received?';
  }

  @override
  String confirmCollected(String amount, String method, String vehicle) {
    return 'Confirm you collected $amount by $method from the driver of $vehicle. The server issues the receipt.';
  }

  @override
  String get recordPayment => 'Record payment';

  @override
  String recordExitForQuestion(String vehicle) {
    return 'Record exit for $vehicle?';
  }

  @override
  String get exitTimeByServer => 'The exit time is set by the server.';

  @override
  String visitorExitRecordedToo(String name) {
    return '$name\'s visitor exit is recorded too.';
  }

  @override
  String slotBecomesFree(String number) {
    return 'Slot $number becomes free.';
  }

  @override
  String exitRecordedAt(String time) {
    return 'Exit recorded at $time.';
  }

  @override
  String get exitPermissionMessage =>
      'Recording vehicle exits needs the \"Vehicle entry\" permission. Ask your supervisor.';

  @override
  String get offDutyExitMessage =>
      'Start your shift before recording exits or payments.';

  @override
  String get paymentRecorded => 'Payment recorded';

  @override
  String get collectChargesBeforeExit => 'Collect charges before exit';

  @override
  String get outstandingCharges =>
      'The server reports outstanding charges for this vehicle.';

  @override
  String get getCurrentCharge => 'Get current charge';

  @override
  String get chargeToCollect => 'Charge to collect';

  @override
  String get collectedBy => 'Collected by';

  @override
  String get transactionReferenceOptional => 'Transaction reference (optional)';

  @override
  String recordAmountPayment(String amount) {
    return 'Record $amount payment';
  }

  @override
  String get onlyRecordReceived =>
      'Only record money you have received. The app never marks a payment as paid by itself.';

  @override
  String get exitUnlocksAfterPayment =>
      'Exit unlocks after the server records the payment.';

  @override
  String get receipt => 'Receipt';

  @override
  String get receiptPendingMessage =>
      'A receipt is issued once the payment is recorded by the security desk or society office.';

  @override
  String get noReceiptIssued => 'No receipt was issued for this payment.';

  @override
  String get amount => 'Amount';

  @override
  String get paymentMethod => 'Payment method';

  @override
  String get paymentDate => 'Payment date';

  @override
  String get parkingReceipt => 'Parking receipt';

  @override
  String get receiptNumber => 'Receipt number';

  @override
  String issuedAt(String time) {
    return 'Issued $time';
  }

  @override
  String issuedAtBy(String time, String name) {
    return 'Issued $time by $name';
  }

  @override
  String receivedFrom(String name) {
    return 'Received from $name';
  }

  @override
  String get totalPaid => 'Total paid';

  @override
  String get receiptKeepNote =>
      'Issued by the society server. Keep this receipt for your records.';
}
