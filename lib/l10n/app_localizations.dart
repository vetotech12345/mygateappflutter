import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_hi.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('hi'),
  ];

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navNewEntry.
  ///
  /// In en, this message translates to:
  /// **'New Entry'**
  String get navNewEntry;

  /// No description provided for @navHistory.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get navHistory;

  /// No description provided for @navProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get navProfile;

  /// No description provided for @tryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get tryAgain;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Loading'**
  String get loading;

  /// No description provided for @loadMore.
  ///
  /// In en, this message translates to:
  /// **'Load more'**
  String get loadMore;

  /// No description provided for @search.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get search;

  /// No description provided for @clearSearch.
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get clearSearch;

  /// No description provided for @errorNoInternet.
  ///
  /// In en, this message translates to:
  /// **'No internet connection'**
  String get errorNoInternet;

  /// No description provided for @errorTimeout.
  ///
  /// In en, this message translates to:
  /// **'Request timed out'**
  String get errorTimeout;

  /// No description provided for @errorAccessDenied.
  ///
  /// In en, this message translates to:
  /// **'Access denied'**
  String get errorAccessDenied;

  /// No description provided for @errorNotFound.
  ///
  /// In en, this message translates to:
  /// **'Not found'**
  String get errorNotFound;

  /// No description provided for @errorSessionExpired.
  ///
  /// In en, this message translates to:
  /// **'Session expired'**
  String get errorSessionExpired;

  /// No description provided for @errorNotAvailable.
  ///
  /// In en, this message translates to:
  /// **'Not available yet'**
  String get errorNotAvailable;

  /// No description provided for @errorCouldNotLoad.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load this'**
  String get errorCouldNotLoad;

  /// No description provided for @errorMsgOffline.
  ///
  /// In en, this message translates to:
  /// **'You\'re offline. Check your internet connection and try again.'**
  String get errorMsgOffline;

  /// No description provided for @errorMsgTimeout.
  ///
  /// In en, this message translates to:
  /// **'The server is taking too long to respond. Please try again.'**
  String get errorMsgTimeout;

  /// No description provided for @errorMsgSessionExpired.
  ///
  /// In en, this message translates to:
  /// **'Your session has expired. Please log in again.'**
  String get errorMsgSessionExpired;

  /// No description provided for @errorMsgForbidden.
  ///
  /// In en, this message translates to:
  /// **'You don\'t have permission to do that.'**
  String get errorMsgForbidden;

  /// No description provided for @errorMsgNotFound.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t find what you were looking for.'**
  String get errorMsgNotFound;

  /// No description provided for @errorMsgConflict.
  ///
  /// In en, this message translates to:
  /// **'This item was already updated. Refresh and try again.'**
  String get errorMsgConflict;

  /// No description provided for @errorMsgValidation.
  ///
  /// In en, this message translates to:
  /// **'Please check the details and try again.'**
  String get errorMsgValidation;

  /// No description provided for @errorMsgFeatureUnavailable.
  ///
  /// In en, this message translates to:
  /// **'This feature isn\'t enabled on your society\'s server yet.'**
  String get errorMsgFeatureUnavailable;

  /// No description provided for @errorMsgServer.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong on our side. Please try again shortly.'**
  String get errorMsgServer;

  /// No description provided for @errorMsgUnknown.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get errorMsgUnknown;

  /// No description provided for @offlineShowingSaved.
  ///
  /// In en, this message translates to:
  /// **'You\'re offline. Showing data saved at {time}.'**
  String offlineShowingSaved(String time);

  /// No description provided for @offlineNoSaved.
  ///
  /// In en, this message translates to:
  /// **'You\'re offline. New entries need internet; saved lists are shown where available.'**
  String get offlineNoSaved;

  /// No description provided for @serverUnreachableShowingSaved.
  ///
  /// In en, this message translates to:
  /// **'Can\'t reach the server. Showing data saved at {time}.'**
  String serverUnreachableShowingSaved(String time);

  /// No description provided for @dutyStatus.
  ///
  /// In en, this message translates to:
  /// **'Duty status'**
  String get dutyStatus;

  /// No description provided for @onDuty.
  ///
  /// In en, this message translates to:
  /// **'On duty'**
  String get onDuty;

  /// No description provided for @offDuty.
  ///
  /// In en, this message translates to:
  /// **'Off duty'**
  String get offDuty;

  /// No description provided for @dutyRecordingAt.
  ///
  /// In en, this message translates to:
  /// **'Recording entries at {gate}'**
  String dutyRecordingAt(String gate);

  /// No description provided for @dutyStartPrompt.
  ///
  /// In en, this message translates to:
  /// **'Start your shift to record gate entries.'**
  String get dutyStartPrompt;

  /// No description provided for @shiftStarted.
  ///
  /// In en, this message translates to:
  /// **'Shift started. Stay alert!'**
  String get shiftStarted;

  /// No description provided for @shiftEnded.
  ///
  /// In en, this message translates to:
  /// **'Shift ended.'**
  String get shiftEnded;

  /// No description provided for @dutySwitchLabel.
  ///
  /// In en, this message translates to:
  /// **'On duty'**
  String get dutySwitchLabel;

  /// No description provided for @actionNewVisitor.
  ///
  /// In en, this message translates to:
  /// **'New Visitor Entry'**
  String get actionNewVisitor;

  /// No description provided for @actionNewVisitorSub.
  ///
  /// In en, this message translates to:
  /// **'Register and request approval'**
  String get actionNewVisitorSub;

  /// No description provided for @actionVisitorExit.
  ///
  /// In en, this message translates to:
  /// **'Visitor Exit'**
  String get actionVisitorExit;

  /// No description provided for @actionVisitorExitSub.
  ///
  /// In en, this message translates to:
  /// **'Record departures'**
  String get actionVisitorExitSub;

  /// No description provided for @insideNowCount.
  ///
  /// In en, this message translates to:
  /// **'{count} inside now'**
  String insideNowCount(int count);

  /// No description provided for @actionDelivery.
  ///
  /// In en, this message translates to:
  /// **'Delivery Entry'**
  String get actionDelivery;

  /// No description provided for @actionDeliverySub.
  ///
  /// In en, this message translates to:
  /// **'Food, courier, parcels'**
  String get actionDeliverySub;

  /// No description provided for @actionStaff.
  ///
  /// In en, this message translates to:
  /// **'Domestic Help Entry'**
  String get actionStaff;

  /// No description provided for @actionStaffSub.
  ///
  /// In en, this message translates to:
  /// **'Check staff in or out'**
  String get actionStaffSub;

  /// No description provided for @actionApprovals.
  ///
  /// In en, this message translates to:
  /// **'Pending Approvals'**
  String get actionApprovals;

  /// No description provided for @actionApprovalsSub.
  ///
  /// In en, this message translates to:
  /// **'Waiting for residents'**
  String get actionApprovalsSub;

  /// No description provided for @actionAlerts.
  ///
  /// In en, this message translates to:
  /// **'Emergency Alerts'**
  String get actionAlerts;

  /// No description provided for @alertsNoneActive.
  ///
  /// In en, this message translates to:
  /// **'None active'**
  String get alertsNoneActive;

  /// No description provided for @alertsActiveNow.
  ///
  /// In en, this message translates to:
  /// **'{count} active now'**
  String alertsActiveNow(int count);

  /// No description provided for @actionKidExit.
  ///
  /// In en, this message translates to:
  /// **'Kid Exit'**
  String get actionKidExit;

  /// No description provided for @kidNoPasses.
  ///
  /// In en, this message translates to:
  /// **'No passes right now'**
  String get kidNoPasses;

  /// No description provided for @kidReadyAndOut.
  ///
  /// In en, this message translates to:
  /// **'{ready} can leave · {out} out'**
  String kidReadyAndOut(int ready, int out);

  /// No description provided for @actionGatePass.
  ///
  /// In en, this message translates to:
  /// **'Gate Pass'**
  String get actionGatePass;

  /// No description provided for @gatePassCheckItems.
  ///
  /// In en, this message translates to:
  /// **'Check items going out'**
  String get gatePassCheckItems;

  /// No description provided for @gatePassValidNow.
  ///
  /// In en, this message translates to:
  /// **'{count} valid now'**
  String gatePassValidNow(int count);

  /// No description provided for @actionHistory.
  ///
  /// In en, this message translates to:
  /// **'Entry History'**
  String get actionHistory;

  /// No description provided for @actionHistorySub.
  ///
  /// In en, this message translates to:
  /// **'Visitors, deliveries, staff'**
  String get actionHistorySub;

  /// No description provided for @actionVehicleEntry.
  ///
  /// In en, this message translates to:
  /// **'Vehicle Entry'**
  String get actionVehicleEntry;

  /// No description provided for @actionVehicleEntrySub.
  ///
  /// In en, this message translates to:
  /// **'Verify and record vehicles'**
  String get actionVehicleEntrySub;

  /// No description provided for @actionParking.
  ///
  /// In en, this message translates to:
  /// **'Vehicles & Parking'**
  String get actionParking;

  /// No description provided for @actionParkingSub.
  ///
  /// In en, this message translates to:
  /// **'Exit, sessions, availability'**
  String get actionParkingSub;

  /// No description provided for @greetingMorning.
  ///
  /// In en, this message translates to:
  /// **'Good morning'**
  String get greetingMorning;

  /// No description provided for @greetingAfternoon.
  ///
  /// In en, this message translates to:
  /// **'Good afternoon'**
  String get greetingAfternoon;

  /// No description provided for @greetingEvening.
  ///
  /// In en, this message translates to:
  /// **'Good evening'**
  String get greetingEvening;

  /// No description provided for @societyDetailsLabel.
  ///
  /// In en, this message translates to:
  /// **'{society}, society details'**
  String societyDetailsLabel(String society);

  /// No description provided for @todayAtGate.
  ///
  /// In en, this message translates to:
  /// **'Today at the gate'**
  String get todayAtGate;

  /// No description provided for @statTodayVisitors.
  ///
  /// In en, this message translates to:
  /// **'Today\'s visitors'**
  String get statTodayVisitors;

  /// No description provided for @statPendingApprovals.
  ///
  /// In en, this message translates to:
  /// **'Pending approvals'**
  String get statPendingApprovals;

  /// No description provided for @statApprovedVisitors.
  ///
  /// In en, this message translates to:
  /// **'Approved visitors'**
  String get statApprovedVisitors;

  /// No description provided for @statInsideNow.
  ///
  /// In en, this message translates to:
  /// **'Inside now'**
  String get statInsideNow;

  /// No description provided for @statDeliveryEntries.
  ///
  /// In en, this message translates to:
  /// **'Delivery entries'**
  String get statDeliveryEntries;

  /// No description provided for @statStaffInside.
  ///
  /// In en, this message translates to:
  /// **'Staff inside'**
  String get statStaffInside;

  /// No description provided for @quickActions.
  ///
  /// In en, this message translates to:
  /// **'Quick actions'**
  String get quickActions;

  /// No description provided for @recentActivity.
  ///
  /// In en, this message translates to:
  /// **'Recent activity'**
  String get recentActivity;

  /// No description provided for @historyAction.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get historyAction;

  /// No description provided for @newEntryTitle.
  ///
  /// In en, this message translates to:
  /// **'New entry'**
  String get newEntryTitle;

  /// No description provided for @offDutyTitle.
  ///
  /// In en, this message translates to:
  /// **'You\'re off duty'**
  String get offDutyTitle;

  /// No description provided for @offDutyMessage.
  ///
  /// In en, this message translates to:
  /// **'Start your shift before recording entries.'**
  String get offDutyMessage;

  /// No description provided for @startShift.
  ///
  /// In en, this message translates to:
  /// **'Start shift'**
  String get startShift;

  /// No description provided for @whatRecording.
  ///
  /// In en, this message translates to:
  /// **'What are you recording?'**
  String get whatRecording;

  /// No description provided for @preApprovedQuestion.
  ///
  /// In en, this message translates to:
  /// **'Pre-approved visitor?'**
  String get preApprovedQuestion;

  /// No description provided for @verifyInviteCode.
  ///
  /// In en, this message translates to:
  /// **'Verify invite code'**
  String get verifyInviteCode;

  /// No description provided for @verifyInviteCodeSub.
  ///
  /// In en, this message translates to:
  /// **'Enter the 6-digit code shared by the resident'**
  String get verifyInviteCodeSub;

  /// No description provided for @entryHistoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Entry history'**
  String get entryHistoryTitle;

  /// No description provided for @historyVisitors.
  ///
  /// In en, this message translates to:
  /// **'Visitors'**
  String get historyVisitors;

  /// No description provided for @historyDeliveries.
  ///
  /// In en, this message translates to:
  /// **'Deliveries'**
  String get historyDeliveries;

  /// No description provided for @historyStaff.
  ///
  /// In en, this message translates to:
  /// **'Staff'**
  String get historyStaff;

  /// No description provided for @searchVisitorsHint.
  ///
  /// In en, this message translates to:
  /// **'Search name, mobile, flat or vehicle'**
  String get searchVisitorsHint;

  /// No description provided for @searchDeliveriesHint.
  ///
  /// In en, this message translates to:
  /// **'Search company, agent or flat'**
  String get searchDeliveriesHint;

  /// No description provided for @rangeToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get rangeToday;

  /// No description provided for @rangeWeek.
  ///
  /// In en, this message translates to:
  /// **'Last 7 days'**
  String get rangeWeek;

  /// No description provided for @rangeAll.
  ///
  /// In en, this message translates to:
  /// **'All time'**
  String get rangeAll;

  /// No description provided for @noVisitorEntries.
  ///
  /// In en, this message translates to:
  /// **'No visitor entries'**
  String get noVisitorEntries;

  /// No description provided for @noDeliveryEntries.
  ///
  /// In en, this message translates to:
  /// **'No delivery entries'**
  String get noDeliveryEntries;

  /// No description provided for @noStaffAttendance.
  ///
  /// In en, this message translates to:
  /// **'No staff attendance'**
  String get noStaffAttendance;

  /// No description provided for @tryLongerRange.
  ///
  /// In en, this message translates to:
  /// **'Try a longer date range.'**
  String get tryLongerRange;

  /// No description provided for @profileTitle.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profileTitle;

  /// No description provided for @editProfile.
  ///
  /// In en, this message translates to:
  /// **'Edit profile'**
  String get editProfile;

  /// No description provided for @securityStaff.
  ///
  /// In en, this message translates to:
  /// **'Security staff'**
  String get securityStaff;

  /// No description provided for @permissions.
  ///
  /// In en, this message translates to:
  /// **'Permissions'**
  String get permissions;

  /// No description provided for @assignedBySupervisor.
  ///
  /// In en, this message translates to:
  /// **'Assigned by your supervisor'**
  String get assignedBySupervisor;

  /// No description provided for @permVisitorEntry.
  ///
  /// In en, this message translates to:
  /// **'Visitor entry & exit'**
  String get permVisitorEntry;

  /// No description provided for @permDeliveryEntry.
  ///
  /// In en, this message translates to:
  /// **'Delivery entry'**
  String get permDeliveryEntry;

  /// No description provided for @permStaffAttendance.
  ///
  /// In en, this message translates to:
  /// **'Domestic staff attendance'**
  String get permStaffAttendance;

  /// No description provided for @permVehicleEntry.
  ///
  /// In en, this message translates to:
  /// **'Vehicle entry, exit & parking'**
  String get permVehicleEntry;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @notificationPreferences.
  ///
  /// In en, this message translates to:
  /// **'Notification preferences'**
  String get notificationPreferences;

  /// No description provided for @helpSupport.
  ///
  /// In en, this message translates to:
  /// **'Help & Support'**
  String get helpSupport;

  /// No description provided for @theme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get theme;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @languagePhone.
  ///
  /// In en, this message translates to:
  /// **'Phone language'**
  String get languagePhone;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @languageHindi.
  ///
  /// In en, this message translates to:
  /// **'हिन्दी'**
  String get languageHindi;

  /// No description provided for @logOut.
  ///
  /// In en, this message translates to:
  /// **'Log out'**
  String get logOut;

  /// No description provided for @logOutQuestion.
  ///
  /// In en, this message translates to:
  /// **'Log out?'**
  String get logOutQuestion;

  /// No description provided for @logOutMessage.
  ///
  /// In en, this message translates to:
  /// **'You will stop receiving gate notifications on this device until you sign in again.'**
  String get logOutMessage;

  /// No description provided for @statusSemantics.
  ///
  /// In en, this message translates to:
  /// **'Status: {label}'**
  String statusSemantics(String label);

  /// No description provided for @approvalsTitle.
  ///
  /// In en, this message translates to:
  /// **'Approvals'**
  String get approvalsTitle;

  /// No description provided for @tabWaiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting'**
  String get tabWaiting;

  /// No description provided for @tabReadyForEntry.
  ///
  /// In en, this message translates to:
  /// **'Ready for entry'**
  String get tabReadyForEntry;

  /// No description provided for @approvalsNothingWaiting.
  ///
  /// In en, this message translates to:
  /// **'Nothing waiting'**
  String get approvalsNothingWaiting;

  /// No description provided for @approvalsNothingWaitingMessage.
  ///
  /// In en, this message translates to:
  /// **'Requests you send to residents appear here until they respond.'**
  String get approvalsNothingWaitingMessage;

  /// No description provided for @approvalsNoneCleared.
  ///
  /// In en, this message translates to:
  /// **'No one cleared yet'**
  String get approvalsNoneCleared;

  /// No description provided for @approvalsNoneClearedMessage.
  ///
  /// In en, this message translates to:
  /// **'Approved and pre-invited visitors appear here, ready to mark entry.'**
  String get approvalsNoneClearedMessage;

  /// No description provided for @verifyCodeError.
  ///
  /// In en, this message translates to:
  /// **'Enter the 6-digit invite code'**
  String get verifyCodeError;

  /// No description provided for @verifyCodeButton.
  ///
  /// In en, this message translates to:
  /// **'Verify code'**
  String get verifyCodeButton;

  /// No description provided for @verifyAnotherCode.
  ///
  /// In en, this message translates to:
  /// **'Verify another code'**
  String get verifyAnotherCode;

  /// No description provided for @verifyCodeInstructions.
  ///
  /// In en, this message translates to:
  /// **'Ask the visitor for the 6-digit code shared by the resident.'**
  String get verifyCodeInstructions;

  /// No description provided for @inviteCodeLabel.
  ///
  /// In en, this message translates to:
  /// **'Invite code'**
  String get inviteCodeLabel;

  /// No description provided for @notValid.
  ///
  /// In en, this message translates to:
  /// **'Not valid'**
  String get notValid;

  /// No description provided for @validInvite.
  ///
  /// In en, this message translates to:
  /// **'Valid invite'**
  String get validInvite;

  /// No description provided for @validInviteMessage.
  ///
  /// In en, this message translates to:
  /// **'Pre-approved by the resident. Check the visitor matches, then mark entry.'**
  String get validInviteMessage;

  /// No description provided for @visitorExitTitle.
  ///
  /// In en, this message translates to:
  /// **'Visitor exit'**
  String get visitorExitTitle;

  /// No description provided for @visitorExitTitleCount.
  ///
  /// In en, this message translates to:
  /// **'Visitor exit · {count} inside'**
  String visitorExitTitleCount(int count);

  /// No description provided for @noVisitorsInside.
  ///
  /// In en, this message translates to:
  /// **'No visitors inside'**
  String get noVisitorsInside;

  /// No description provided for @noMatchingVisitorsInside.
  ///
  /// In en, this message translates to:
  /// **'No matching visitors inside'**
  String get noMatchingVisitorsInside;

  /// No description provided for @visitorsInsideEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Visitors appear here after their entry is recorded.'**
  String get visitorsInsideEmptyMessage;

  /// No description provided for @tryAnotherSearch.
  ///
  /// In en, this message translates to:
  /// **'Try another name, flat or mobile number.'**
  String get tryAnotherSearch;

  /// No description provided for @domesticHelpTitle.
  ///
  /// In en, this message translates to:
  /// **'Domestic help'**
  String get domesticHelpTitle;

  /// No description provided for @searchStaffHint.
  ///
  /// In en, this message translates to:
  /// **'Search name, flat, mobile or pass no.'**
  String get searchStaffHint;

  /// No description provided for @staffAll.
  ///
  /// In en, this message translates to:
  /// **'All staff'**
  String get staffAll;

  /// No description provided for @staffInside.
  ///
  /// In en, this message translates to:
  /// **'Inside'**
  String get staffInside;

  /// No description provided for @staffOutside.
  ///
  /// In en, this message translates to:
  /// **'Outside'**
  String get staffOutside;

  /// No description provided for @staffNoPermission.
  ///
  /// In en, this message translates to:
  /// **'You can view staff, but recording their attendance needs permission from your supervisor.'**
  String get staffNoPermission;

  /// No description provided for @noStaffFound.
  ///
  /// In en, this message translates to:
  /// **'No staff found'**
  String get noStaffFound;

  /// No description provided for @noStaffMatch.
  ///
  /// In en, this message translates to:
  /// **'No staff match \"{query}\"'**
  String noStaffMatch(String query);

  /// No description provided for @staffRegisteredOnly.
  ///
  /// In en, this message translates to:
  /// **'Only staff registered by the society office can be checked in.'**
  String get staffRegisteredOnly;

  /// No description provided for @gatePassCodeError.
  ///
  /// In en, this message translates to:
  /// **'Enter the 6-digit gate pass code'**
  String get gatePassCodeError;

  /// No description provided for @gatePassTitle.
  ///
  /// In en, this message translates to:
  /// **'Gate pass'**
  String get gatePassTitle;

  /// No description provided for @gatePassInstructions.
  ///
  /// In en, this message translates to:
  /// **'Ask the person carrying the items for the 6-digit code.'**
  String get gatePassInstructions;

  /// No description provided for @gatePassCodeLabel.
  ///
  /// In en, this message translates to:
  /// **'Gate pass code'**
  String get gatePassCodeLabel;

  /// No description provided for @checkCode.
  ///
  /// In en, this message translates to:
  /// **'Check code'**
  String get checkCode;

  /// No description provided for @noGatePassesToday.
  ///
  /// In en, this message translates to:
  /// **'No gate passes for today'**
  String get noGatePassesToday;

  /// No description provided for @noGatePassWarning.
  ///
  /// In en, this message translates to:
  /// **'No pass? Do not let furniture, appliances or boxes out. Call the flat.'**
  String get noGatePassWarning;

  /// No description provided for @sectionValidNow.
  ///
  /// In en, this message translates to:
  /// **'Valid now'**
  String get sectionValidNow;

  /// No description provided for @sectionLater.
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get sectionLater;

  /// No description provided for @kidExitTitle.
  ///
  /// In en, this message translates to:
  /// **'Kid exit'**
  String get kidExitTitle;

  /// No description provided for @searchChildHint.
  ///
  /// In en, this message translates to:
  /// **'Search child or flat'**
  String get searchChildHint;

  /// No description provided for @kidPassRule.
  ///
  /// In en, this message translates to:
  /// **'Let a child leave only on a pass that is valid now. No pass? Keep them at the gate and call the flat.'**
  String get kidPassRule;

  /// No description provided for @noKidPasses.
  ///
  /// In en, this message translates to:
  /// **'No kid passes right now'**
  String get noKidPasses;

  /// No description provided for @noKidPassesMatch.
  ///
  /// In en, this message translates to:
  /// **'No passes match \"{query}\"'**
  String noKidPassesMatch(String query);

  /// No description provided for @kidPassesFromParents.
  ///
  /// In en, this message translates to:
  /// **'Passes created by parents appear here.'**
  String get kidPassesFromParents;

  /// No description provided for @sectionOutNow.
  ///
  /// In en, this message translates to:
  /// **'Out now'**
  String get sectionOutNow;

  /// No description provided for @markReturn.
  ///
  /// In en, this message translates to:
  /// **'Mark return'**
  String get markReturn;

  /// No description provided for @sectionCanLeaveNow.
  ///
  /// In en, this message translates to:
  /// **'Can leave now'**
  String get sectionCanLeaveNow;

  /// No description provided for @markExit.
  ///
  /// In en, this message translates to:
  /// **'Mark exit'**
  String get markExit;

  /// No description provided for @emergencyAlertsTitle.
  ///
  /// In en, this message translates to:
  /// **'Emergency alerts'**
  String get emergencyAlertsTitle;

  /// No description provided for @raiseAlert.
  ///
  /// In en, this message translates to:
  /// **'Raise alert'**
  String get raiseAlert;

  /// No description provided for @noEmergencyAlerts.
  ///
  /// In en, this message translates to:
  /// **'No emergency alerts'**
  String get noEmergencyAlerts;

  /// No description provided for @alertsEmptyGuard.
  ///
  /// In en, this message translates to:
  /// **'Alerts raised by residents appear here and on your home screen.'**
  String get alertsEmptyGuard;

  /// No description provided for @alertsEmptyResident.
  ///
  /// In en, this message translates to:
  /// **'In an emergency, raise an alert to reach security at every gate instantly.'**
  String get alertsEmptyResident;

  /// No description provided for @newVisitorTitle.
  ///
  /// In en, this message translates to:
  /// **'New visitor entry'**
  String get newVisitorTitle;

  /// No description provided for @sendForApproval.
  ///
  /// In en, this message translates to:
  /// **'Send for approval'**
  String get sendForApproval;

  /// No description provided for @requestSentTo.
  ///
  /// In en, this message translates to:
  /// **'Request sent to {flat}. Waiting for approval.'**
  String requestSentTo(String flat);

  /// No description provided for @gateLabel.
  ///
  /// In en, this message translates to:
  /// **'Gate'**
  String get gateLabel;

  /// No description provided for @yourAssignedGate.
  ///
  /// In en, this message translates to:
  /// **'{gate} (your assigned gate)'**
  String yourAssignedGate(String gate);

  /// No description provided for @visitorName.
  ///
  /// In en, this message translates to:
  /// **'Visitor name'**
  String get visitorName;

  /// No description provided for @fullNameHint.
  ///
  /// In en, this message translates to:
  /// **'Full name'**
  String get fullNameHint;

  /// No description provided for @mobileNumber.
  ///
  /// In en, this message translates to:
  /// **'Mobile number'**
  String get mobileNumber;

  /// No description provided for @visitorCategory.
  ///
  /// In en, this message translates to:
  /// **'Visitor category'**
  String get visitorCategory;

  /// No description provided for @purposeOfVisit.
  ///
  /// In en, this message translates to:
  /// **'Purpose of visit'**
  String get purposeOfVisit;

  /// No description provided for @orTypePurpose.
  ///
  /// In en, this message translates to:
  /// **'Or type the purpose'**
  String get orTypePurpose;

  /// No description provided for @visitorPhoto.
  ///
  /// In en, this message translates to:
  /// **'Visitor photo'**
  String get visitorPhoto;

  /// No description provided for @takeVisitorPhoto.
  ///
  /// In en, this message translates to:
  /// **'Take a photo of the visitor'**
  String get takeVisitorPhoto;

  /// No description provided for @vehicleNumberOptional.
  ///
  /// In en, this message translates to:
  /// **'Vehicle number (optional)'**
  String get vehicleNumberOptional;

  /// No description provided for @selectDeliveryType.
  ///
  /// In en, this message translates to:
  /// **'Select a delivery type'**
  String get selectDeliveryType;

  /// No description provided for @deliverySentForApproval.
  ///
  /// In en, this message translates to:
  /// **'Sent to {flat} for approval.'**
  String deliverySentForApproval(String flat);

  /// No description provided for @deliveryNoApproval.
  ///
  /// In en, this message translates to:
  /// **'No approval needed. Mark entry when the agent goes in.'**
  String get deliveryNoApproval;

  /// No description provided for @deliveryEntryTitle.
  ///
  /// In en, this message translates to:
  /// **'Delivery entry'**
  String get deliveryEntryTitle;

  /// No description provided for @registerDelivery.
  ///
  /// In en, this message translates to:
  /// **'Register delivery'**
  String get registerDelivery;

  /// No description provided for @deliveryType.
  ///
  /// In en, this message translates to:
  /// **'Delivery type'**
  String get deliveryType;

  /// No description provided for @company.
  ///
  /// In en, this message translates to:
  /// **'Company'**
  String get company;

  /// No description provided for @orTypeCompany.
  ///
  /// In en, this message translates to:
  /// **'Or type the company name'**
  String get orTypeCompany;

  /// No description provided for @agentName.
  ///
  /// In en, this message translates to:
  /// **'Agent name'**
  String get agentName;

  /// No description provided for @agentNameHint.
  ///
  /// In en, this message translates to:
  /// **'Delivery agent name'**
  String get agentNameHint;

  /// No description provided for @agentMobileOptional.
  ///
  /// In en, this message translates to:
  /// **'Agent mobile (optional)'**
  String get agentMobileOptional;

  /// No description provided for @packages.
  ///
  /// In en, this message translates to:
  /// **'Packages'**
  String get packages;

  /// No description provided for @fewerPackages.
  ///
  /// In en, this message translates to:
  /// **'Fewer packages'**
  String get fewerPackages;

  /// No description provided for @morePackages.
  ///
  /// In en, this message translates to:
  /// **'More packages'**
  String get morePackages;

  /// No description provided for @notesOptional.
  ///
  /// In en, this message translates to:
  /// **'Notes (optional)'**
  String get notesOptional;

  /// No description provided for @todayAt.
  ///
  /// In en, this message translates to:
  /// **'Today, {time}'**
  String todayAt(String time);

  /// No description provided for @yesterdayAt.
  ///
  /// In en, this message translates to:
  /// **'Yesterday, {time}'**
  String yesterdayAt(String time);

  /// No description provided for @tomorrowAt.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow, {time}'**
  String tomorrowAt(String time);

  /// No description provided for @justNow.
  ///
  /// In en, this message translates to:
  /// **'Just now'**
  String get justNow;

  /// No description provided for @minutesAgo.
  ///
  /// In en, this message translates to:
  /// **'{count} min ago'**
  String minutesAgo(int count);

  /// No description provided for @hoursAgo.
  ///
  /// In en, this message translates to:
  /// **'{count} h ago'**
  String hoursAgo(int count);

  /// No description provided for @yesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get yesterday;

  /// No description provided for @durationUnderMinute.
  ///
  /// In en, this message translates to:
  /// **'under a minute'**
  String get durationUnderMinute;

  /// No description provided for @durationMinutes.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min'**
  String durationMinutes(int minutes);

  /// No description provided for @durationHours.
  ///
  /// In en, this message translates to:
  /// **'{hours} h'**
  String durationHours(int hours);

  /// No description provided for @durationHoursMinutes.
  ///
  /// In en, this message translates to:
  /// **'{hours} h {minutes} min'**
  String durationHoursMinutes(int hours, int minutes);

  /// No description provided for @validationRequired.
  ///
  /// In en, this message translates to:
  /// **'{field} is required'**
  String validationRequired(String field);

  /// No description provided for @validationThisField.
  ///
  /// In en, this message translates to:
  /// **'This field'**
  String get validationThisField;

  /// No description provided for @validationEnterMobile.
  ///
  /// In en, this message translates to:
  /// **'Enter a mobile number'**
  String get validationEnterMobile;

  /// No description provided for @validationMobileDigits.
  ///
  /// In en, this message translates to:
  /// **'Mobile number must be 10 digits'**
  String get validationMobileDigits;

  /// No description provided for @validationMobileInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid Indian mobile number'**
  String get validationMobileInvalid;

  /// No description provided for @validationEnterOtp.
  ///
  /// In en, this message translates to:
  /// **'Enter the 6-digit code'**
  String get validationEnterOtp;

  /// No description provided for @validationOtpDigits.
  ///
  /// In en, this message translates to:
  /// **'The code must be 6 digits'**
  String get validationOtpDigits;

  /// No description provided for @validationName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get validationName;

  /// No description provided for @validationTooShort.
  ///
  /// In en, this message translates to:
  /// **'{field} is too short'**
  String validationTooShort(String field);

  /// No description provided for @validationTooLong.
  ///
  /// In en, this message translates to:
  /// **'{field} is too long'**
  String validationTooLong(String field);

  /// No description provided for @validationLettersOnly.
  ///
  /// In en, this message translates to:
  /// **'{field} can only contain letters'**
  String validationLettersOnly(String field);

  /// No description provided for @validationEmail.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address'**
  String get validationEmail;

  /// No description provided for @validationVehicleNumber.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid vehicle number'**
  String get validationVehicleNumber;

  /// No description provided for @validationMinChars.
  ///
  /// In en, this message translates to:
  /// **'{field} must be at least {min} characters'**
  String validationMinChars(String field, int min);

  /// No description provided for @validationMaxChars.
  ///
  /// In en, this message translates to:
  /// **'{field} must be under {max} characters'**
  String validationMaxChars(String field, int max);

  /// No description provided for @takePhoto.
  ///
  /// In en, this message translates to:
  /// **'Take photo'**
  String get takePhoto;

  /// No description provided for @chooseFromGallery.
  ///
  /// In en, this message translates to:
  /// **'Choose from gallery'**
  String get chooseFromGallery;

  /// No description provided for @cameraUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Could not open the camera or gallery. Check app permissions.'**
  String get cameraUnavailable;

  /// No description provided for @photoAdded.
  ///
  /// In en, this message translates to:
  /// **'Photo added'**
  String get photoAdded;

  /// No description provided for @tapToAddPhoto.
  ///
  /// In en, this message translates to:
  /// **'Tap to add a photo'**
  String get tapToAddPhoto;

  /// No description provided for @remove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get remove;

  /// No description provided for @selectHint.
  ///
  /// In en, this message translates to:
  /// **'Select'**
  String get selectHint;

  /// No description provided for @noMatches.
  ///
  /// In en, this message translates to:
  /// **'No matches'**
  String get noMatches;

  /// No description provided for @verificationCode.
  ///
  /// In en, this message translates to:
  /// **'Verification code'**
  String get verificationCode;

  /// No description provided for @codeInputSemantics.
  ///
  /// In en, this message translates to:
  /// **'{label}, {length} digits'**
  String codeInputSemantics(String label, int length);

  /// No description provided for @addReasonOptional.
  ///
  /// In en, this message translates to:
  /// **'Add a reason (optional)'**
  String get addReasonOptional;

  /// No description provided for @noActivityToday.
  ///
  /// In en, this message translates to:
  /// **'No activity yet today.'**
  String get noActivityToday;

  /// No description provided for @destinationTower.
  ///
  /// In en, this message translates to:
  /// **'Destination tower'**
  String get destinationTower;

  /// No description provided for @towerLabel.
  ///
  /// In en, this message translates to:
  /// **'Tower {tower}'**
  String towerLabel(String tower);

  /// No description provided for @destinationFlat.
  ///
  /// In en, this message translates to:
  /// **'Destination flat'**
  String get destinationFlat;

  /// No description provided for @selectFlat.
  ///
  /// In en, this message translates to:
  /// **'Select flat'**
  String get selectFlat;

  /// No description provided for @flatOption.
  ///
  /// In en, this message translates to:
  /// **'Flat {number}  ·  {label}'**
  String flatOption(String number, String label);

  /// No description provided for @selectDestinationFlat.
  ///
  /// In en, this message translates to:
  /// **'Select the destination flat'**
  String get selectDestinationFlat;

  /// No description provided for @pageNotFound.
  ///
  /// In en, this message translates to:
  /// **'Page not found'**
  String get pageNotFound;

  /// No description provided for @pageNotFoundMessage.
  ///
  /// In en, this message translates to:
  /// **'This page doesn\'t exist or you don\'t have access to it.'**
  String get pageNotFoundMessage;

  /// No description provided for @goToHome.
  ///
  /// In en, this message translates to:
  /// **'Go to home'**
  String get goToHome;

  /// No description provided for @loginTagline.
  ///
  /// In en, this message translates to:
  /// **'Gate approvals, deliveries, daily help and society updates — all in one app.'**
  String get loginTagline;

  /// No description provided for @residentsLabel.
  ///
  /// In en, this message translates to:
  /// **'Residents'**
  String get residentsLabel;

  /// No description provided for @welcome.
  ///
  /// In en, this message translates to:
  /// **'Welcome'**
  String get welcome;

  /// No description provided for @loginPrompt.
  ///
  /// In en, this message translates to:
  /// **'Sign in with the mobile number registered with your society.'**
  String get loginPrompt;

  /// No description provided for @continueWithMobile.
  ///
  /// In en, this message translates to:
  /// **'Continue with mobile number'**
  String get continueWithMobile;

  /// No description provided for @loginRolesNote.
  ///
  /// In en, this message translates to:
  /// **'Residents and security staff use the same app. Your access and role are set up by your society office.'**
  String get loginRolesNote;

  /// No description provided for @sendVerificationCode.
  ///
  /// In en, this message translates to:
  /// **'Send verification code'**
  String get sendVerificationCode;

  /// No description provided for @enterMobileTitle.
  ///
  /// In en, this message translates to:
  /// **'Enter your mobile number'**
  String get enterMobileTitle;

  /// No description provided for @enterMobileSubtitle.
  ///
  /// In en, this message translates to:
  /// **'We\'ll send a 6-digit code to verify it\'s you.'**
  String get enterMobileSubtitle;

  /// No description provided for @mobileOnRecordNote.
  ///
  /// In en, this message translates to:
  /// **'Use the number your society office has on record. Standard SMS charges may apply.'**
  String get mobileOnRecordNote;

  /// No description provided for @codeResentTo.
  ///
  /// In en, this message translates to:
  /// **'A new code has been sent to {mobile}'**
  String codeResentTo(String mobile);

  /// No description provided for @codeExpired.
  ///
  /// In en, this message translates to:
  /// **'Your code has expired'**
  String get codeExpired;

  /// No description provided for @codeExpiredMessage.
  ///
  /// In en, this message translates to:
  /// **'Request a new verification code to continue.'**
  String get codeExpiredMessage;

  /// No description provided for @enterMobileNumber.
  ///
  /// In en, this message translates to:
  /// **'Enter mobile number'**
  String get enterMobileNumber;

  /// No description provided for @verifyAndContinue.
  ///
  /// In en, this message translates to:
  /// **'Verify and continue'**
  String get verifyAndContinue;

  /// No description provided for @verifyYourNumber.
  ///
  /// In en, this message translates to:
  /// **'Verify your number'**
  String get verifyYourNumber;

  /// No description provided for @otpSentTo.
  ///
  /// In en, this message translates to:
  /// **'Enter the {length}-digit code sent to {mobile}'**
  String otpSentTo(int length, String mobile);

  /// No description provided for @changeNumber.
  ///
  /// In en, this message translates to:
  /// **'Change number'**
  String get changeNumber;

  /// No description provided for @didntGetCode.
  ///
  /// In en, this message translates to:
  /// **'Didn\'t get the code?'**
  String get didntGetCode;

  /// No description provided for @resendIn.
  ///
  /// In en, this message translates to:
  /// **'Resend in 0:{seconds}'**
  String resendIn(String seconds);

  /// No description provided for @resendCode.
  ///
  /// In en, this message translates to:
  /// **'Resend code'**
  String get resendCode;

  /// No description provided for @onboarding1Title.
  ///
  /// In en, this message translates to:
  /// **'Know who\'s at your gate'**
  String get onboarding1Title;

  /// No description provided for @onboarding1Message.
  ///
  /// In en, this message translates to:
  /// **'Approve or decline visitors in a tap, from anywhere. Invite guests in advance with a one-time code.'**
  String get onboarding1Message;

  /// No description provided for @chipApproved.
  ///
  /// In en, this message translates to:
  /// **'Approved'**
  String get chipApproved;

  /// No description provided for @onboarding2Title.
  ///
  /// In en, this message translates to:
  /// **'Deliveries and daily help, sorted'**
  String get onboarding2Title;

  /// No description provided for @onboarding2Message.
  ///
  /// In en, this message translates to:
  /// **'Get notified when parcels arrive and see when your domestic staff check in and out.'**
  String get onboarding2Message;

  /// No description provided for @chipParcelAtGate.
  ///
  /// In en, this message translates to:
  /// **'Parcel at gate'**
  String get chipParcelAtGate;

  /// No description provided for @chipCheckedInSample.
  ///
  /// In en, this message translates to:
  /// **'Checked in 8:05 AM'**
  String get chipCheckedInSample;

  /// No description provided for @onboarding3Title.
  ///
  /// In en, this message translates to:
  /// **'Your society, in one place'**
  String get onboarding3Title;

  /// No description provided for @onboarding3Message.
  ///
  /// In en, this message translates to:
  /// **'Read notices from the society office and raise complaints you can track to resolution.'**
  String get onboarding3Message;

  /// No description provided for @chipNewNotice.
  ///
  /// In en, this message translates to:
  /// **'New notice'**
  String get chipNewNotice;

  /// No description provided for @chipInProgress.
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get chipInProgress;

  /// No description provided for @skip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get skip;

  /// No description provided for @getStarted.
  ///
  /// In en, this message translates to:
  /// **'Get started'**
  String get getStarted;

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// No description provided for @profileUpdated.
  ///
  /// In en, this message translates to:
  /// **'Profile updated'**
  String get profileUpdated;

  /// No description provided for @saveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save changes'**
  String get saveChanges;

  /// No description provided for @continueLabel.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueLabel;

  /// No description provided for @completeProfile.
  ///
  /// In en, this message translates to:
  /// **'Complete your profile'**
  String get completeProfile;

  /// No description provided for @profileSetupSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Signed in as {mobile}. Tell us your name so security staff and neighbours recognise you.'**
  String profileSetupSubtitle(String mobile);

  /// No description provided for @fullName.
  ///
  /// In en, this message translates to:
  /// **'Full name'**
  String get fullName;

  /// No description provided for @nameExampleHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Priya Sharma'**
  String get nameExampleHint;

  /// No description provided for @emailOptional.
  ///
  /// In en, this message translates to:
  /// **'Email address (optional)'**
  String get emailOptional;

  /// No description provided for @profileManagedByOffice.
  ///
  /// In en, this message translates to:
  /// **'Society, flat and role details are managed by your society office. Contact them if anything looks wrong.'**
  String get profileManagedByOffice;

  /// No description provided for @settingUp.
  ///
  /// In en, this message translates to:
  /// **'Setting things up'**
  String get settingUp;

  /// No description provided for @verifyingAccount.
  ///
  /// In en, this message translates to:
  /// **'Verifying your account and loading your society details…'**
  String get verifyingAccount;

  /// No description provided for @couldNotSignIn.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t sign you in'**
  String get couldNotSignIn;

  /// No description provided for @backToLogin.
  ///
  /// In en, this message translates to:
  /// **'Back to login'**
  String get backToLogin;

  /// No description provided for @towerFlatValue.
  ///
  /// In en, this message translates to:
  /// **'Tower {tower}, Flat {number}'**
  String towerFlatValue(String tower, String number);

  /// No description provided for @visitorStatusPending.
  ///
  /// In en, this message translates to:
  /// **'Awaiting approval'**
  String get visitorStatusPending;

  /// No description provided for @visitorStatusApproved.
  ///
  /// In en, this message translates to:
  /// **'Approved'**
  String get visitorStatusApproved;

  /// No description provided for @visitorStatusRejected.
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get visitorStatusRejected;

  /// No description provided for @visitorStatusPreApproved.
  ///
  /// In en, this message translates to:
  /// **'Pre-approved'**
  String get visitorStatusPreApproved;

  /// No description provided for @visitorStatusInside.
  ///
  /// In en, this message translates to:
  /// **'Inside'**
  String get visitorStatusInside;

  /// No description provided for @visitorStatusExited.
  ///
  /// In en, this message translates to:
  /// **'Exited'**
  String get visitorStatusExited;

  /// No description provided for @visitorStatusCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get visitorStatusCancelled;

  /// No description provided for @visitorStatusExpired.
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get visitorStatusExpired;

  /// No description provided for @waitingSince.
  ///
  /// In en, this message translates to:
  /// **'Waiting since {time}'**
  String waitingSince(String time);

  /// No description provided for @inviteActive.
  ///
  /// In en, this message translates to:
  /// **'Invite active'**
  String get inviteActive;

  /// No description provided for @validUntil.
  ///
  /// In en, this message translates to:
  /// **'Valid until {time}'**
  String validUntil(String time);

  /// No description provided for @enteredAt.
  ///
  /// In en, this message translates to:
  /// **'Entered {time}'**
  String enteredAt(String time);

  /// No description provided for @exitedAt.
  ///
  /// In en, this message translates to:
  /// **'Exited {time}'**
  String exitedAt(String time);

  /// No description provided for @rejectVisitorQuestion.
  ///
  /// In en, this message translates to:
  /// **'Reject {name}?'**
  String rejectVisitorQuestion(String name);

  /// No description provided for @rejectVisitor.
  ///
  /// In en, this message translates to:
  /// **'Reject visitor'**
  String get rejectVisitor;

  /// No description provided for @reasonNotExpecting.
  ///
  /// In en, this message translates to:
  /// **'Not expecting anyone'**
  String get reasonNotExpecting;

  /// No description provided for @reasonNotAtHome.
  ///
  /// In en, this message translates to:
  /// **'Not at home'**
  String get reasonNotAtHome;

  /// No description provided for @reasonUnknownPerson.
  ///
  /// In en, this message translates to:
  /// **'Unknown person'**
  String get reasonUnknownPerson;

  /// No description provided for @reject.
  ///
  /// In en, this message translates to:
  /// **'Reject'**
  String get reject;

  /// No description provided for @approve.
  ///
  /// In en, this message translates to:
  /// **'Approve'**
  String get approve;

  /// No description provided for @markEntry.
  ///
  /// In en, this message translates to:
  /// **'Mark entry'**
  String get markEntry;

  /// No description provided for @entryRecordedFor.
  ///
  /// In en, this message translates to:
  /// **'Entry recorded for {name}.'**
  String entryRecordedFor(String name);

  /// No description provided for @recordExit.
  ///
  /// In en, this message translates to:
  /// **'Record exit'**
  String get recordExit;

  /// No description provided for @recordExitQuestion.
  ///
  /// In en, this message translates to:
  /// **'Record exit?'**
  String get recordExitQuestion;

  /// No description provided for @leavingNow.
  ///
  /// In en, this message translates to:
  /// **'{name} ({flat}) is leaving the premises now.'**
  String leavingNow(String name, String flat);

  /// No description provided for @exitRecordedFor.
  ///
  /// In en, this message translates to:
  /// **'Exit recorded for {name}.'**
  String exitRecordedFor(String name);

  /// No description provided for @inviteCodeSemantics.
  ///
  /// In en, this message translates to:
  /// **'Invite code {digits}'**
  String inviteCodeSemantics(String digits);

  /// No description provided for @copyInviteMessage.
  ///
  /// In en, this message translates to:
  /// **'Copy invite message'**
  String get copyInviteMessage;

  /// No description provided for @inviteMessageCopiedPaste.
  ///
  /// In en, this message translates to:
  /// **'Invite message copied. Paste it in any chat app.'**
  String get inviteMessageCopiedPaste;

  /// No description provided for @validFromTo.
  ///
  /// In en, this message translates to:
  /// **'Valid {from} – {until}'**
  String validFromTo(String from, String until);

  /// No description provided for @inviteNoApprovalNeeded.
  ///
  /// In en, this message translates to:
  /// **'The guard verifies this code at the gate. No approval call needed.'**
  String get inviteNoApprovalNeeded;

  /// No description provided for @visitorDetails.
  ///
  /// In en, this message translates to:
  /// **'Visitor details'**
  String get visitorDetails;

  /// No description provided for @details.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get details;

  /// No description provided for @visitorId.
  ///
  /// In en, this message translates to:
  /// **'Visitor ID'**
  String get visitorId;

  /// No description provided for @callName.
  ///
  /// In en, this message translates to:
  /// **'Call {name}'**
  String callName(String name);

  /// No description provided for @visitorType.
  ///
  /// In en, this message translates to:
  /// **'Visitor type'**
  String get visitorType;

  /// No description provided for @purpose.
  ///
  /// In en, this message translates to:
  /// **'Purpose'**
  String get purpose;

  /// No description provided for @vehicle.
  ///
  /// In en, this message translates to:
  /// **'Vehicle'**
  String get vehicle;

  /// No description provided for @guests.
  ///
  /// In en, this message translates to:
  /// **'Guests'**
  String get guests;

  /// No description provided for @invited.
  ///
  /// In en, this message translates to:
  /// **'Invited'**
  String get invited;

  /// No description provided for @requested.
  ///
  /// In en, this message translates to:
  /// **'Requested'**
  String get requested;

  /// No description provided for @byName.
  ///
  /// In en, this message translates to:
  /// **'by {name}'**
  String byName(String name);

  /// No description provided for @entry.
  ///
  /// In en, this message translates to:
  /// **'Entry'**
  String get entry;

  /// No description provided for @exit.
  ///
  /// In en, this message translates to:
  /// **'Exit'**
  String get exit;

  /// No description provided for @insideFor.
  ///
  /// In en, this message translates to:
  /// **'Inside for'**
  String get insideFor;

  /// No description provided for @timeInside.
  ///
  /// In en, this message translates to:
  /// **'Time inside'**
  String get timeInside;

  /// No description provided for @activity.
  ///
  /// In en, this message translates to:
  /// **'Activity'**
  String get activity;

  /// No description provided for @noResponseYet.
  ///
  /// In en, this message translates to:
  /// **'No response yet'**
  String get noResponseYet;

  /// No description provided for @noResponseMessage.
  ///
  /// In en, this message translates to:
  /// **'Waiting {duration}. You can call the resident or cancel this request.'**
  String noResponseMessage(String duration);

  /// No description provided for @waitingForFlat.
  ///
  /// In en, this message translates to:
  /// **'Waiting for {flat}'**
  String waitingForFlat(String flat);

  /// No description provided for @residentNotified.
  ///
  /// In en, this message translates to:
  /// **'The resident has been notified. This screen updates automatically.'**
  String get residentNotified;

  /// No description provided for @waitingAtGate.
  ///
  /// In en, this message translates to:
  /// **'Waiting at {gate}'**
  String waitingAtGate(String gate);

  /// No description provided for @theGate.
  ///
  /// In en, this message translates to:
  /// **'the gate'**
  String get theGate;

  /// No description provided for @approveOrReject.
  ///
  /// In en, this message translates to:
  /// **'Approve to let security allow entry, or reject to deny it.'**
  String get approveOrReject;

  /// No description provided for @approvedByResident.
  ///
  /// In en, this message translates to:
  /// **'Approved by resident'**
  String get approvedByResident;

  /// No description provided for @markEntryWhenWalksIn.
  ///
  /// In en, this message translates to:
  /// **'Mark entry when the visitor walks in.'**
  String get markEntryWhenWalksIn;

  /// No description provided for @entryNotPermitted.
  ///
  /// In en, this message translates to:
  /// **'Entry not permitted'**
  String get entryNotPermitted;

  /// No description provided for @residentDeclined.
  ///
  /// In en, this message translates to:
  /// **'The resident declined this visitor.'**
  String get residentDeclined;

  /// No description provided for @reasonValue.
  ///
  /// In en, this message translates to:
  /// **'Reason: {reason}'**
  String reasonValue(String reason);

  /// No description provided for @currentlyInside.
  ///
  /// In en, this message translates to:
  /// **'Currently inside'**
  String get currentlyInside;

  /// No description provided for @cancelInviteQuestion.
  ///
  /// In en, this message translates to:
  /// **'Cancel this invite?'**
  String get cancelInviteQuestion;

  /// No description provided for @cancelRequestQuestion.
  ///
  /// In en, this message translates to:
  /// **'Cancel this request?'**
  String get cancelRequestQuestion;

  /// No description provided for @inviteCancelMessage.
  ///
  /// In en, this message translates to:
  /// **'{name} will no longer be able to enter with code {code}.'**
  String inviteCancelMessage(String name, String code);

  /// No description provided for @requestWithdrawMessage.
  ///
  /// In en, this message translates to:
  /// **'The request for {name} will be withdrawn and the resident will no longer be asked.'**
  String requestWithdrawMessage(String name);

  /// No description provided for @cancelInvite.
  ///
  /// In en, this message translates to:
  /// **'Cancel invite'**
  String get cancelInvite;

  /// No description provided for @cancelRequest.
  ///
  /// In en, this message translates to:
  /// **'Cancel request'**
  String get cancelRequest;

  /// No description provided for @keep.
  ///
  /// In en, this message translates to:
  /// **'Keep'**
  String get keep;

  /// No description provided for @inviteCancelled.
  ///
  /// In en, this message translates to:
  /// **'Invite cancelled.'**
  String get inviteCancelled;

  /// No description provided for @requestCancelled.
  ///
  /// In en, this message translates to:
  /// **'Request cancelled.'**
  String get requestCancelled;

  /// No description provided for @copyInvite.
  ///
  /// In en, this message translates to:
  /// **'Copy invite'**
  String get copyInvite;

  /// No description provided for @inviteMessageCopied.
  ///
  /// In en, this message translates to:
  /// **'Invite message copied.'**
  String get inviteMessageCopied;

  /// No description provided for @deliveryStatusPending.
  ///
  /// In en, this message translates to:
  /// **'Awaiting approval'**
  String get deliveryStatusPending;

  /// No description provided for @deliveryStatusApproved.
  ///
  /// In en, this message translates to:
  /// **'Approved'**
  String get deliveryStatusApproved;

  /// No description provided for @deliveryStatusRejected.
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get deliveryStatusRejected;

  /// No description provided for @deliveryStatusLeftAtGate.
  ///
  /// In en, this message translates to:
  /// **'At security desk'**
  String get deliveryStatusLeftAtGate;

  /// No description provided for @deliveryStatusEntered.
  ///
  /// In en, this message translates to:
  /// **'Agent inside'**
  String get deliveryStatusEntered;

  /// No description provided for @deliveryStatusCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get deliveryStatusCompleted;

  /// No description provided for @deliveryStatusCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get deliveryStatusCancelled;

  /// No description provided for @packagesCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 package} other{{count} packages}}'**
  String packagesCount(int count);

  /// No description provided for @rejectDeliveryQuestion.
  ///
  /// In en, this message translates to:
  /// **'Reject this delivery?'**
  String get rejectDeliveryQuestion;

  /// No description provided for @rejectDeliveryMessage.
  ///
  /// In en, this message translates to:
  /// **'Security will turn away the {company} agent.'**
  String rejectDeliveryMessage(String company);

  /// No description provided for @deliveryRejected.
  ///
  /// In en, this message translates to:
  /// **'Delivery rejected.'**
  String get deliveryRejected;

  /// No description provided for @atGate.
  ///
  /// In en, this message translates to:
  /// **'At gate'**
  String get atGate;

  /// No description provided for @keptAtGateMessage.
  ///
  /// In en, this message translates to:
  /// **'Security will keep it at the gate.'**
  String get keptAtGateMessage;

  /// No description provided for @deliveryApproved.
  ///
  /// In en, this message translates to:
  /// **'Delivery approved.'**
  String get deliveryApproved;

  /// No description provided for @entryRecorded.
  ///
  /// In en, this message translates to:
  /// **'Entry recorded.'**
  String get entryRecorded;

  /// No description provided for @exitRecorded.
  ///
  /// In en, this message translates to:
  /// **'Exit recorded.'**
  String get exitRecorded;

  /// No description provided for @deliveryDetails.
  ///
  /// In en, this message translates to:
  /// **'Delivery details'**
  String get deliveryDetails;

  /// No description provided for @deliveryAtGate.
  ///
  /// In en, this message translates to:
  /// **'Delivery at the gate'**
  String get deliveryAtGate;

  /// No description provided for @deliveryApproveOptions.
  ///
  /// In en, this message translates to:
  /// **'Approve to let the agent come up, ask security to keep it at the gate, or reject it.'**
  String get deliveryApproveOptions;

  /// No description provided for @keptAtSecurityDesk.
  ///
  /// In en, this message translates to:
  /// **'Kept at the security desk'**
  String get keptAtSecurityDesk;

  /// No description provided for @handOverWhenCollected.
  ///
  /// In en, this message translates to:
  /// **'Hand it over when the resident collects it.'**
  String get handOverWhenCollected;

  /// No description provided for @collectFromDesk.
  ///
  /// In en, this message translates to:
  /// **'Collect it from the security desk at {gate}.'**
  String collectFromDesk(String gate);

  /// No description provided for @residentRejectedDelivery.
  ///
  /// In en, this message translates to:
  /// **'The resident rejected this delivery.'**
  String get residentRejectedDelivery;

  /// No description provided for @allowedBySocietyRules.
  ///
  /// In en, this message translates to:
  /// **'Allowed by society rules'**
  String get allowedBySocietyRules;

  /// No description provided for @markEntryWhenAgentGoesIn.
  ///
  /// In en, this message translates to:
  /// **'Mark entry when the agent goes in.'**
  String get markEntryWhenAgentGoesIn;

  /// No description provided for @deliveryId.
  ///
  /// In en, this message translates to:
  /// **'Delivery ID'**
  String get deliveryId;

  /// No description provided for @category.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get category;

  /// No description provided for @deliveryAgent.
  ///
  /// In en, this message translates to:
  /// **'Delivery agent'**
  String get deliveryAgent;

  /// No description provided for @callAgent.
  ///
  /// In en, this message translates to:
  /// **'Call agent'**
  String get callAgent;

  /// No description provided for @flat.
  ///
  /// In en, this message translates to:
  /// **'Flat'**
  String get flat;

  /// No description provided for @approval.
  ///
  /// In en, this message translates to:
  /// **'Approval'**
  String get approval;

  /// No description provided for @approvalRequired.
  ///
  /// In en, this message translates to:
  /// **'Resident approval required'**
  String get approvalRequired;

  /// No description provided for @approvalNotRequired.
  ///
  /// In en, this message translates to:
  /// **'Not required for this category'**
  String get approvalNotRequired;

  /// No description provided for @notes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get notes;

  /// No description provided for @arrived.
  ///
  /// In en, this message translates to:
  /// **'Arrived'**
  String get arrived;

  /// No description provided for @statusHistory.
  ///
  /// In en, this message translates to:
  /// **'Status history'**
  String get statusHistory;

  /// No description provided for @checkedInAt.
  ///
  /// In en, this message translates to:
  /// **'Checked in {time}'**
  String checkedInAt(String time);

  /// No description provided for @leftAt.
  ///
  /// In en, this message translates to:
  /// **'Left {time}'**
  String leftAt(String time);

  /// No description provided for @noRecentEntries.
  ///
  /// In en, this message translates to:
  /// **'No recent entries'**
  String get noRecentEntries;

  /// No description provided for @noStaffPermission.
  ///
  /// In en, this message translates to:
  /// **'You do not have permission to record staff attendance.'**
  String get noStaffPermission;

  /// No description provided for @checkOut.
  ///
  /// In en, this message translates to:
  /// **'Check out'**
  String get checkOut;

  /// No description provided for @checkIn.
  ///
  /// In en, this message translates to:
  /// **'Check in'**
  String get checkIn;

  /// No description provided for @staffCheckedOut.
  ///
  /// In en, this message translates to:
  /// **'{name} checked out.'**
  String staffCheckedOut(String name);

  /// No description provided for @staffCheckedIn.
  ///
  /// In en, this message translates to:
  /// **'{name} checked in.'**
  String staffCheckedIn(String name);

  /// No description provided for @nowLabel.
  ///
  /// In en, this message translates to:
  /// **'now'**
  String get nowLabel;

  /// No description provided for @staffProfile.
  ///
  /// In en, this message translates to:
  /// **'Staff profile'**
  String get staffProfile;

  /// No description provided for @currentStatus.
  ///
  /// In en, this message translates to:
  /// **'Current status'**
  String get currentStatus;

  /// No description provided for @mobile.
  ///
  /// In en, this message translates to:
  /// **'Mobile'**
  String get mobile;

  /// No description provided for @assignedFlats.
  ///
  /// In en, this message translates to:
  /// **'Assigned flats'**
  String get assignedFlats;

  /// No description provided for @staffPass.
  ///
  /// In en, this message translates to:
  /// **'Staff pass'**
  String get staffPass;

  /// No description provided for @workingSince.
  ///
  /// In en, this message translates to:
  /// **'Working since'**
  String get workingSince;

  /// No description provided for @attendanceHistory.
  ///
  /// In en, this message translates to:
  /// **'Attendance history'**
  String get attendanceHistory;

  /// No description provided for @attendanceHistorySub.
  ///
  /// In en, this message translates to:
  /// **'Entries and exits recorded at the gate'**
  String get attendanceHistorySub;

  /// No description provided for @noAttendanceYet.
  ///
  /// In en, this message translates to:
  /// **'No attendance recorded yet.'**
  String get noAttendanceYet;

  /// No description provided for @loadingEllipsis.
  ///
  /// In en, this message translates to:
  /// **'Loading…'**
  String get loadingEllipsis;

  /// No description provided for @showMore.
  ///
  /// In en, this message translates to:
  /// **'Show more'**
  String get showMore;

  /// No description provided for @statusCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get statusCancelled;

  /// No description provided for @statusExpired.
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get statusExpired;

  /// No description provided for @startsLater.
  ///
  /// In en, this message translates to:
  /// **'Starts later'**
  String get startsLater;

  /// No description provided for @notValidYet.
  ///
  /// In en, this message translates to:
  /// **'Not valid yet'**
  String get notValidYet;

  /// No description provided for @validFrom.
  ///
  /// In en, this message translates to:
  /// **'Valid from {time}.'**
  String validFrom(String time);

  /// No description provided for @gpPhaseExited.
  ///
  /// In en, this message translates to:
  /// **'Items let out'**
  String get gpPhaseExited;

  /// No description provided for @gpPhaseRejected.
  ///
  /// In en, this message translates to:
  /// **'Stopped at gate'**
  String get gpPhaseRejected;

  /// No description provided for @gpPurposeShifting.
  ///
  /// In en, this message translates to:
  /// **'Shifting out'**
  String get gpPurposeShifting;

  /// No description provided for @gpPurposeRepair.
  ///
  /// In en, this message translates to:
  /// **'Repair / service'**
  String get gpPurposeRepair;

  /// No description provided for @gpPurposeSale.
  ///
  /// In en, this message translates to:
  /// **'Sold'**
  String get gpPurposeSale;

  /// No description provided for @gpPurposeDonation.
  ///
  /// In en, this message translates to:
  /// **'Donation'**
  String get gpPurposeDonation;

  /// No description provided for @gpPurposeOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get gpPurposeOther;

  /// No description provided for @codeValue.
  ///
  /// In en, this message translates to:
  /// **'Code {code}'**
  String codeValue(String code);

  /// No description provided for @gatePassCodeSemantics.
  ///
  /// In en, this message translates to:
  /// **'Gate pass code {digits}'**
  String gatePassCodeSemantics(String digits);

  /// No description provided for @copyMessageFor.
  ///
  /// In en, this message translates to:
  /// **'Copy message for {name}'**
  String copyMessageFor(String name);

  /// No description provided for @messageCopiedSendTo.
  ///
  /// In en, this message translates to:
  /// **'Message copied. Send it to {name} in any chat app.'**
  String messageCopiedSendTo(String name);

  /// No description provided for @gpShareWith.
  ///
  /// In en, this message translates to:
  /// **'Share it with {name}. Security checks the code and the items before letting them out.'**
  String gpShareWith(String name);

  /// No description provided for @gpCancelQuestion.
  ///
  /// In en, this message translates to:
  /// **'Cancel this gate pass?'**
  String get gpCancelQuestion;

  /// No description provided for @gpCancelMessage.
  ///
  /// In en, this message translates to:
  /// **'Security will not let the items out with code {code}.'**
  String gpCancelMessage(String code);

  /// No description provided for @cancelPass.
  ///
  /// In en, this message translates to:
  /// **'Cancel pass'**
  String get cancelPass;

  /// No description provided for @keepIt.
  ///
  /// In en, this message translates to:
  /// **'Keep it'**
  String get keepIt;

  /// No description provided for @gpCancelled.
  ///
  /// In en, this message translates to:
  /// **'Gate pass cancelled.'**
  String get gpCancelled;

  /// No description provided for @gpStopQuestion.
  ///
  /// In en, this message translates to:
  /// **'Stop these items?'**
  String get gpStopQuestion;

  /// No description provided for @stopAtGate.
  ///
  /// In en, this message translates to:
  /// **'Stop at gate'**
  String get stopAtGate;

  /// No description provided for @gpStopHint.
  ///
  /// In en, this message translates to:
  /// **'Why? The resident will see this.'**
  String get gpStopHint;

  /// No description provided for @gpReasonMismatch.
  ///
  /// In en, this message translates to:
  /// **'Items do not match the pass'**
  String get gpReasonMismatch;

  /// No description provided for @gpReasonWrongPerson.
  ///
  /// In en, this message translates to:
  /// **'Not the person named on the pass'**
  String get gpReasonWrongPerson;

  /// No description provided for @gpReasonMoreItems.
  ///
  /// In en, this message translates to:
  /// **'More items than listed'**
  String get gpReasonMoreItems;

  /// No description provided for @gpAddReason.
  ///
  /// In en, this message translates to:
  /// **'Add a reason so the resident knows what to fix.'**
  String get gpAddReason;

  /// No description provided for @gpItemsStopped.
  ///
  /// In en, this message translates to:
  /// **'Items stopped. The resident has been told why.'**
  String get gpItemsStopped;

  /// No description provided for @stop.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get stop;

  /// No description provided for @allowExit.
  ///
  /// In en, this message translates to:
  /// **'Allow exit'**
  String get allowExit;

  /// No description provided for @gpItemsLetOut.
  ///
  /// In en, this message translates to:
  /// **'Items let out. The resident has been notified.'**
  String get gpItemsLetOut;

  /// No description provided for @gpCheckItemsMatch.
  ///
  /// In en, this message translates to:
  /// **'Check that the items and the person match the pass, then allow the exit.'**
  String get gpCheckItemsMatch;

  /// No description provided for @stoppedAtGate.
  ///
  /// In en, this message translates to:
  /// **'Stopped at the gate'**
  String get stoppedAtGate;

  /// No description provided for @noReasonGiven.
  ///
  /// In en, this message translates to:
  /// **'No reason given'**
  String get noReasonGiven;

  /// No description provided for @gpCreateNewPass.
  ///
  /// In en, this message translates to:
  /// **'Create a new pass if the items still need to go out.'**
  String get gpCreateNewPass;

  /// No description provided for @gpNotValidMessage.
  ///
  /// In en, this message translates to:
  /// **'Do not let these items out. Call the flat.'**
  String get gpNotValidMessage;

  /// No description provided for @items.
  ///
  /// In en, this message translates to:
  /// **'Items'**
  String get items;

  /// No description provided for @itemsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 item} other{{count} items}}'**
  String itemsCount(int count);

  /// No description provided for @valid.
  ///
  /// In en, this message translates to:
  /// **'Valid'**
  String get valid;

  /// No description provided for @carriedBy.
  ///
  /// In en, this message translates to:
  /// **'Carried by'**
  String get carriedBy;

  /// No description provided for @createdBy.
  ///
  /// In en, this message translates to:
  /// **'Created by'**
  String get createdBy;

  /// No description provided for @stopped.
  ///
  /// In en, this message translates to:
  /// **'Stopped'**
  String get stopped;

  /// No description provided for @letOut.
  ///
  /// In en, this message translates to:
  /// **'Let out'**
  String get letOut;

  /// No description provided for @kidAlone.
  ///
  /// In en, this message translates to:
  /// **'Alone'**
  String get kidAlone;

  /// No description provided for @kidWith.
  ///
  /// In en, this message translates to:
  /// **'With {name}'**
  String kidWith(String name);

  /// No description provided for @kidOverdue.
  ///
  /// In en, this message translates to:
  /// **'Overdue'**
  String get kidOverdue;

  /// No description provided for @kidBackHome.
  ///
  /// In en, this message translates to:
  /// **'Back home'**
  String get kidBackHome;

  /// No description provided for @kidLeftBackBy.
  ///
  /// In en, this message translates to:
  /// **'Left {time} · back by {back}'**
  String kidLeftBackBy(String time, String back);

  /// No description provided for @kidNotBackYet.
  ///
  /// In en, this message translates to:
  /// **'{name} is not back yet'**
  String kidNotBackYet(String name);

  /// No description provided for @kidIsOut.
  ///
  /// In en, this message translates to:
  /// **'{name} is out'**
  String kidIsOut(String name);

  /// No description provided for @kidCancelQuestion.
  ///
  /// In en, this message translates to:
  /// **'Cancel this pass?'**
  String get kidCancelQuestion;

  /// No description provided for @kidCancelMessage.
  ///
  /// In en, this message translates to:
  /// **'Security will not let {name} leave on it.'**
  String kidCancelMessage(String name);

  /// No description provided for @passCancelled.
  ///
  /// In en, this message translates to:
  /// **'Pass cancelled.'**
  String get passCancelled;

  /// No description provided for @kidExitPassTitle.
  ///
  /// In en, this message translates to:
  /// **'Kid exit pass'**
  String get kidExitPassTitle;

  /// No description provided for @kidExitRecorded.
  ///
  /// In en, this message translates to:
  /// **'{name}\'s exit recorded. The parents are notified.'**
  String kidExitRecorded(String name);

  /// No description provided for @kidReturnRecorded.
  ///
  /// In en, this message translates to:
  /// **'{name} is back. The parents are notified.'**
  String kidReturnRecorded(String name);

  /// No description provided for @callParent.
  ///
  /// In en, this message translates to:
  /// **'Call parent'**
  String get callParent;

  /// No description provided for @kidCanLeaveNow.
  ///
  /// In en, this message translates to:
  /// **'{name} can leave now'**
  String kidCanLeaveNow(String name);

  /// No description provided for @kidSecurityWillLetOut.
  ///
  /// In en, this message translates to:
  /// **'Security will let {name} out until {time}.'**
  String kidSecurityWillLetOut(String name, String time);

  /// No description provided for @kidAskToWait.
  ///
  /// In en, this message translates to:
  /// **'Ask {name} to wait or call the parent.'**
  String kidAskToWait(String name);

  /// No description provided for @kidLeftAt.
  ///
  /// In en, this message translates to:
  /// **'Left at {time}. Expected back by {back}.'**
  String kidLeftAt(String time, String back);

  /// No description provided for @kidLeftAtThrough.
  ///
  /// In en, this message translates to:
  /// **'Left at {time} through {gate}. Expected back by {back}.'**
  String kidLeftAtThrough(String time, String gate, String back);

  /// No description provided for @kidOverdueGuard.
  ///
  /// In en, this message translates to:
  /// **'Was expected back by {time}. Call the parent.'**
  String kidOverdueGuard(String time);

  /// No description provided for @kidOverdueParent.
  ///
  /// In en, this message translates to:
  /// **'Was expected back by {time}. Call {name} or security.'**
  String kidOverdueParent(String time, String name);

  /// No description provided for @kidNotValidMessage.
  ///
  /// In en, this message translates to:
  /// **'Do not let the child leave on this pass. Keep them at the gate and call the flat.'**
  String get kidNotValidMessage;

  /// No description provided for @going.
  ///
  /// In en, this message translates to:
  /// **'Going'**
  String get going;

  /// No description provided for @whereTo.
  ///
  /// In en, this message translates to:
  /// **'Where to'**
  String get whereTo;

  /// No description provided for @leftLabel.
  ///
  /// In en, this message translates to:
  /// **'Left'**
  String get leftLabel;

  /// No description provided for @backLabel.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get backLabel;

  /// No description provided for @alertTitleMedical.
  ///
  /// In en, this message translates to:
  /// **'Medical emergency'**
  String get alertTitleMedical;

  /// No description provided for @alertTitleFire.
  ///
  /// In en, this message translates to:
  /// **'Fire'**
  String get alertTitleFire;

  /// No description provided for @alertTitleSecurity.
  ///
  /// In en, this message translates to:
  /// **'Security threat'**
  String get alertTitleSecurity;

  /// No description provided for @alertTitleLiftStuck.
  ///
  /// In en, this message translates to:
  /// **'Lift stuck'**
  String get alertTitleLiftStuck;

  /// No description provided for @alertTitleAnimal.
  ///
  /// In en, this message translates to:
  /// **'Animal / pest'**
  String get alertTitleAnimal;

  /// No description provided for @alertTitleOther.
  ///
  /// In en, this message translates to:
  /// **'Emergency'**
  String get alertTitleOther;

  /// No description provided for @alertCategoryMedical.
  ///
  /// In en, this message translates to:
  /// **'Medical'**
  String get alertCategoryMedical;

  /// No description provided for @alertCategoryOther.
  ///
  /// In en, this message translates to:
  /// **'Other emergency'**
  String get alertCategoryOther;

  /// No description provided for @alertStatusWaiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting for security'**
  String get alertStatusWaiting;

  /// No description provided for @alertStatusSeen.
  ///
  /// In en, this message translates to:
  /// **'Seen by security'**
  String get alertStatusSeen;

  /// No description provided for @alertStatusOnTheWay.
  ///
  /// In en, this message translates to:
  /// **'Security on the way'**
  String get alertStatusOnTheWay;

  /// No description provided for @alertStatusResolved.
  ///
  /// In en, this message translates to:
  /// **'Resolved'**
  String get alertStatusResolved;

  /// No description provided for @alertGuardNew.
  ///
  /// In en, this message translates to:
  /// **'New · not acknowledged'**
  String get alertGuardNew;

  /// No description provided for @alertGuardAcknowledged.
  ///
  /// In en, this message translates to:
  /// **'Acknowledged'**
  String get alertGuardAcknowledged;

  /// No description provided for @alertGuardResponding.
  ///
  /// In en, this message translates to:
  /// **'Responding'**
  String get alertGuardResponding;

  /// No description provided for @raisedBy.
  ///
  /// In en, this message translates to:
  /// **'Raised by {name}'**
  String raisedBy(String name);

  /// No description provided for @alertStepSent.
  ///
  /// In en, this message translates to:
  /// **'Alert sent to security'**
  String get alertStepSent;

  /// No description provided for @alertStatusSemantics.
  ///
  /// In en, this message translates to:
  /// **'Alert status: {status}'**
  String alertStatusSemantics(String status);

  /// No description provided for @cancelledByResident.
  ///
  /// In en, this message translates to:
  /// **'Cancelled by the resident'**
  String get cancelledByResident;

  /// No description provided for @cancelledByResidentAt.
  ///
  /// In en, this message translates to:
  /// **'Cancelled by the resident at {time}'**
  String cancelledByResidentAt(String time);

  /// No description provided for @activeEmergencies.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Active emergency} other{{count} active emergencies}}'**
  String activeEmergencies(int count);

  /// No description provided for @viewAll.
  ///
  /// In en, this message translates to:
  /// **'View all'**
  String get viewAll;

  /// No description provided for @alertAtFlatSemantics.
  ///
  /// In en, this message translates to:
  /// **'{title} at {flat}, {detail}'**
  String alertAtFlatSemantics(String title, String flat, String detail);

  /// No description provided for @alertCancelQuestion.
  ///
  /// In en, this message translates to:
  /// **'Cancel this alert?'**
  String get alertCancelQuestion;

  /// No description provided for @cancelAlert.
  ///
  /// In en, this message translates to:
  /// **'Cancel alert'**
  String get cancelAlert;

  /// No description provided for @reasonOptional.
  ///
  /// In en, this message translates to:
  /// **'Reason (optional)'**
  String get reasonOptional;

  /// No description provided for @alertReasonFalseAlarm.
  ///
  /// In en, this message translates to:
  /// **'False alarm'**
  String get alertReasonFalseAlarm;

  /// No description provided for @alertReasonNoLongerNeeded.
  ///
  /// In en, this message translates to:
  /// **'Help is no longer needed'**
  String get alertReasonNoLongerNeeded;

  /// No description provided for @alertReasonMistake.
  ///
  /// In en, this message translates to:
  /// **'Sent by mistake'**
  String get alertReasonMistake;

  /// No description provided for @alertCancelledMsg.
  ///
  /// In en, this message translates to:
  /// **'Alert cancelled. Security has been told to stand down.'**
  String get alertCancelledMsg;

  /// No description provided for @closeAlertTitle.
  ///
  /// In en, this message translates to:
  /// **'Close this alert'**
  String get closeAlertTitle;

  /// No description provided for @markResolved.
  ///
  /// In en, this message translates to:
  /// **'Mark resolved'**
  String get markResolved;

  /// No description provided for @whatWasDone.
  ///
  /// In en, this message translates to:
  /// **'What was done? (optional)'**
  String get whatWasDone;

  /// No description provided for @alertNoteUnderControl.
  ///
  /// In en, this message translates to:
  /// **'Situation under control'**
  String get alertNoteUnderControl;

  /// No description provided for @alertNoteAmbulance.
  ///
  /// In en, this message translates to:
  /// **'Ambulance called'**
  String get alertNoteAmbulance;

  /// No description provided for @alertNoteLiftTechnician.
  ///
  /// In en, this message translates to:
  /// **'Lift technician called'**
  String get alertNoteLiftTechnician;

  /// No description provided for @alertNoteFireBrigade.
  ///
  /// In en, this message translates to:
  /// **'Fire brigade called'**
  String get alertNoteFireBrigade;

  /// No description provided for @alertResolvedMsg.
  ///
  /// In en, this message translates to:
  /// **'Alert resolved. The family has been informed.'**
  String get alertResolvedMsg;

  /// No description provided for @alertAcknowledgedMsg.
  ///
  /// In en, this message translates to:
  /// **'Acknowledged. The family can see you are on it.'**
  String get alertAcknowledgedMsg;

  /// No description provided for @emergencyAlertTitle.
  ///
  /// In en, this message translates to:
  /// **'Emergency alert'**
  String get emergencyAlertTitle;

  /// No description provided for @callSecurity.
  ///
  /// In en, this message translates to:
  /// **'Call security'**
  String get callSecurity;

  /// No description provided for @imOnMyWay.
  ///
  /// In en, this message translates to:
  /// **'I\'m on my way'**
  String get imOnMyWay;

  /// No description provided for @familyToldOnWay.
  ///
  /// In en, this message translates to:
  /// **'The family has been told you are on the way.'**
  String get familyToldOnWay;

  /// No description provided for @call.
  ///
  /// In en, this message translates to:
  /// **'Call'**
  String get call;

  /// No description provided for @alertingSecurity.
  ///
  /// In en, this message translates to:
  /// **'Alerting security…'**
  String get alertingSecurity;

  /// No description provided for @seenYourAlert.
  ///
  /// In en, this message translates to:
  /// **'{name} has seen your alert'**
  String seenYourAlert(String name);

  /// No description provided for @isOnTheWay.
  ///
  /// In en, this message translates to:
  /// **'{name} is on the way'**
  String isOnTheWay(String name);

  /// No description provided for @securityLabel.
  ///
  /// In en, this message translates to:
  /// **'Security'**
  String get securityLabel;

  /// No description provided for @stayWhereYouAre.
  ///
  /// In en, this message translates to:
  /// **'Stay where you are if it is safe. This screen updates automatically.'**
  String get stayWhereYouAre;

  /// No description provided for @raisedByLabel.
  ///
  /// In en, this message translates to:
  /// **'Raised by'**
  String get raisedByLabel;

  /// No description provided for @raisedLabel.
  ///
  /// In en, this message translates to:
  /// **'Raised'**
  String get raisedLabel;

  /// No description provided for @familyAlerted.
  ///
  /// In en, this message translates to:
  /// **'Family alerted'**
  String get familyAlerted;

  /// No description provided for @cancellationReason.
  ///
  /// In en, this message translates to:
  /// **'Cancellation reason'**
  String get cancellationReason;

  /// No description provided for @resolution.
  ///
  /// In en, this message translates to:
  /// **'Resolution'**
  String get resolution;

  /// No description provided for @acknowledge.
  ///
  /// In en, this message translates to:
  /// **'Acknowledge'**
  String get acknowledge;

  /// No description provided for @notifTypeVisitorRequests.
  ///
  /// In en, this message translates to:
  /// **'Visitor approval requests'**
  String get notifTypeVisitorRequests;

  /// No description provided for @notifTypeVisitorApproved.
  ///
  /// In en, this message translates to:
  /// **'Visitor approved'**
  String get notifTypeVisitorApproved;

  /// No description provided for @notifTypeVisitorRejected.
  ///
  /// In en, this message translates to:
  /// **'Visitor rejected'**
  String get notifTypeVisitorRejected;

  /// No description provided for @notifTypeVisitorEntered.
  ///
  /// In en, this message translates to:
  /// **'Visitor entered'**
  String get notifTypeVisitorEntered;

  /// No description provided for @notifTypeDeliveries.
  ///
  /// In en, this message translates to:
  /// **'Deliveries'**
  String get notifTypeDeliveries;

  /// No description provided for @notifTypeDomesticHelp.
  ///
  /// In en, this message translates to:
  /// **'Domestic help arrival'**
  String get notifTypeDomesticHelp;

  /// No description provided for @notifTypeComplaints.
  ///
  /// In en, this message translates to:
  /// **'Complaint updates'**
  String get notifTypeComplaints;

  /// No description provided for @notifTypeAnnouncements.
  ///
  /// In en, this message translates to:
  /// **'Society announcements'**
  String get notifTypeAnnouncements;

  /// No description provided for @notifTypeParking.
  ///
  /// In en, this message translates to:
  /// **'Vehicles & parking'**
  String get notifTypeParking;

  /// No description provided for @notifTypeEmergency.
  ///
  /// In en, this message translates to:
  /// **'Emergency alerts'**
  String get notifTypeEmergency;

  /// No description provided for @notifTypeEmergencyUpdates.
  ///
  /// In en, this message translates to:
  /// **'Emergency alert updates'**
  String get notifTypeEmergencyUpdates;

  /// No description provided for @notifTypeKidExit.
  ///
  /// In en, this message translates to:
  /// **'Kids leaving & returning'**
  String get notifTypeKidExit;

  /// No description provided for @notifTypeGatePass.
  ///
  /// In en, this message translates to:
  /// **'Gate pass checks'**
  String get notifTypeGatePass;

  /// No description provided for @notifTypePolls.
  ///
  /// In en, this message translates to:
  /// **'New polls'**
  String get notifTypePolls;

  /// No description provided for @notifTypeEvents.
  ///
  /// In en, this message translates to:
  /// **'Society events'**
  String get notifTypeEvents;

  /// No description provided for @notifTypeAmenityBookings.
  ///
  /// In en, this message translates to:
  /// **'Amenity bookings'**
  String get notifTypeAmenityBookings;

  /// No description provided for @notifTypeMaintenanceBills.
  ///
  /// In en, this message translates to:
  /// **'Maintenance bills'**
  String get notifTypeMaintenanceBills;

  /// No description provided for @notifTypeOther.
  ///
  /// In en, this message translates to:
  /// **'Other updates'**
  String get notifTypeOther;

  /// No description provided for @notificationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notificationsTitle;

  /// No description provided for @markAllRead.
  ///
  /// In en, this message translates to:
  /// **'Mark all read'**
  String get markAllRead;

  /// No description provided for @allCaughtUp.
  ///
  /// In en, this message translates to:
  /// **'You\'re all caught up'**
  String get allCaughtUp;

  /// No description provided for @notificationsEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Visitor requests, deliveries and society updates will show up here.'**
  String get notificationsEmptyMessage;

  /// No description provided for @unreadNotification.
  ///
  /// In en, this message translates to:
  /// **'Unread notification'**
  String get unreadNotification;

  /// No description provided for @notificationsUnread.
  ///
  /// In en, this message translates to:
  /// **'Notifications, {count} unread'**
  String notificationsUnread(int count);

  /// No description provided for @newNotification.
  ///
  /// In en, this message translates to:
  /// **'New notification'**
  String get newNotification;

  /// No description provided for @view.
  ///
  /// In en, this message translates to:
  /// **'View'**
  String get view;

  /// No description provided for @pushOn.
  ///
  /// In en, this message translates to:
  /// **'Push notifications are on for this device.'**
  String get pushOn;

  /// No description provided for @pushBlocked.
  ///
  /// In en, this message translates to:
  /// **'Notifications are blocked. Turn them on in your phone settings.'**
  String get pushBlocked;

  /// No description provided for @pushUnsupported.
  ///
  /// In en, this message translates to:
  /// **'Push notifications are not configured for this build.'**
  String get pushUnsupported;

  /// No description provided for @pushNotGranted.
  ///
  /// In en, this message translates to:
  /// **'Notification permission was not granted.'**
  String get pushNotGranted;

  /// No description provided for @pushUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Push notifications unavailable'**
  String get pushUnavailable;

  /// No description provided for @pushUnavailableMessage.
  ///
  /// In en, this message translates to:
  /// **'Firebase is not configured for this build. Notifications still appear in the in-app list.'**
  String get pushUnavailableMessage;

  /// No description provided for @deviceNotifications.
  ///
  /// In en, this message translates to:
  /// **'Device notifications'**
  String get deviceNotifications;

  /// No description provided for @allowNotificationsMessage.
  ///
  /// In en, this message translates to:
  /// **'Allow notifications so you never miss someone at the gate.'**
  String get allowNotificationsMessage;

  /// No description provided for @allowNotifications.
  ///
  /// In en, this message translates to:
  /// **'Allow notifications'**
  String get allowNotifications;

  /// No description provided for @notifyMeAbout.
  ///
  /// In en, this message translates to:
  /// **'Notify me about'**
  String get notifyMeAbout;

  /// No description provided for @alwaysOnSafety.
  ///
  /// In en, this message translates to:
  /// **'Always on — needed for your safety'**
  String get alwaysOnSafety;

  /// No description provided for @alwaysOnApprovals.
  ///
  /// In en, this message translates to:
  /// **'Always on — needed for gate approvals'**
  String get alwaysOnApprovals;

  /// No description provided for @societyAndFlat.
  ///
  /// In en, this message translates to:
  /// **'Society & flat'**
  String get societyAndFlat;

  /// No description provided for @assignment.
  ///
  /// In en, this message translates to:
  /// **'Assignment'**
  String get assignment;

  /// No description provided for @verified.
  ///
  /// In en, this message translates to:
  /// **'Verified'**
  String get verified;

  /// No description provided for @society.
  ///
  /// In en, this message translates to:
  /// **'Society'**
  String get society;

  /// No description provided for @towerWing.
  ///
  /// In en, this message translates to:
  /// **'Tower / wing'**
  String get towerWing;

  /// No description provided for @flats.
  ///
  /// In en, this message translates to:
  /// **'Flats'**
  String get flats;

  /// No description provided for @occupancy.
  ///
  /// In en, this message translates to:
  /// **'Occupancy'**
  String get occupancy;

  /// No description provided for @owner.
  ///
  /// In en, this message translates to:
  /// **'Owner'**
  String get owner;

  /// No description provided for @tenant.
  ///
  /// In en, this message translates to:
  /// **'Tenant'**
  String get tenant;

  /// No description provided for @assignedGate.
  ///
  /// In en, this message translates to:
  /// **'Assigned gate'**
  String get assignedGate;

  /// No description provided for @shift.
  ///
  /// In en, this message translates to:
  /// **'Shift'**
  String get shift;

  /// No description provided for @societyDetailsSwitch.
  ///
  /// In en, this message translates to:
  /// **'Society details & switch society'**
  String get societyDetailsSwitch;

  /// No description provided for @societyDetailsParking.
  ///
  /// In en, this message translates to:
  /// **'Society details & parking rules'**
  String get societyDetailsParking;

  /// No description provided for @switchToSociety.
  ///
  /// In en, this message translates to:
  /// **'Switch to {name}?'**
  String switchToSociety(String name);

  /// No description provided for @switchSocietyMessage.
  ///
  /// In en, this message translates to:
  /// **'The app will show your {role} account, flats and parking in {society}.'**
  String switchSocietyMessage(String role, String society);

  /// No description provided for @switchSociety.
  ///
  /// In en, this message translates to:
  /// **'Switch society'**
  String get switchSociety;

  /// No description provided for @nowUsingSociety.
  ///
  /// In en, this message translates to:
  /// **'Now using {name}.'**
  String nowUsingSociety(String name);

  /// No description provided for @switchingNote.
  ///
  /// In en, this message translates to:
  /// **'Switching changes which society the app works in. Your access in each society is decided by its office.'**
  String get switchingNote;

  /// No description provided for @membershipActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get membershipActive;

  /// No description provided for @membershipPending.
  ///
  /// In en, this message translates to:
  /// **'Awaiting approval'**
  String get membershipPending;

  /// No description provided for @membershipInactive.
  ///
  /// In en, this message translates to:
  /// **'Inactive'**
  String get membershipInactive;

  /// No description provided for @current.
  ///
  /// In en, this message translates to:
  /// **'Current'**
  String get current;

  /// No description provided for @managedFromAdmin.
  ///
  /// In en, this message translates to:
  /// **'Managed from the admin dashboard'**
  String get managedFromAdmin;

  /// No description provided for @switchLabel.
  ///
  /// In en, this message translates to:
  /// **'Switch'**
  String get switchLabel;

  /// No description provided for @mySociety.
  ///
  /// In en, this message translates to:
  /// **'My society'**
  String get mySociety;

  /// No description provided for @addressContacts.
  ///
  /// In en, this message translates to:
  /// **'Address & contacts'**
  String get addressContacts;

  /// No description provided for @yourAssignment.
  ///
  /// In en, this message translates to:
  /// **'Your assignment'**
  String get yourAssignment;

  /// No description provided for @yourFlats.
  ///
  /// In en, this message translates to:
  /// **'Your flats'**
  String get yourFlats;

  /// No description provided for @yourFlat.
  ///
  /// In en, this message translates to:
  /// **'Your flat'**
  String get yourFlat;

  /// No description provided for @societyMemberships.
  ///
  /// In en, this message translates to:
  /// **'Society memberships'**
  String get societyMemberships;

  /// No description provided for @parkingRules.
  ///
  /// In en, this message translates to:
  /// **'Parking rules'**
  String get parkingRules;

  /// No description provided for @openVehiclesParking.
  ///
  /// In en, this message translates to:
  /// **'Open vehicles & parking'**
  String get openVehiclesParking;

  /// No description provided for @manageParkingVehicles.
  ///
  /// In en, this message translates to:
  /// **'Manage parking & vehicles'**
  String get manageParkingVehicles;

  /// No description provided for @residentLabel.
  ///
  /// In en, this message translates to:
  /// **'Resident'**
  String get residentLabel;

  /// No description provided for @activeMember.
  ///
  /// In en, this message translates to:
  /// **'Active member'**
  String get activeMember;

  /// No description provided for @membershipPendingLabel.
  ///
  /// In en, this message translates to:
  /// **'Membership pending'**
  String get membershipPendingLabel;

  /// No description provided for @address.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get address;

  /// No description provided for @societyOffice.
  ///
  /// In en, this message translates to:
  /// **'Society office'**
  String get societyOffice;

  /// No description provided for @callSocietyOffice.
  ///
  /// In en, this message translates to:
  /// **'Call the society office'**
  String get callSocietyOffice;

  /// No description provided for @email.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @officeHours.
  ///
  /// In en, this message translates to:
  /// **'Office hours'**
  String get officeHours;

  /// No description provided for @societyCode.
  ///
  /// In en, this message translates to:
  /// **'Society code'**
  String get societyCode;

  /// No description provided for @floorsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 floor} other{{count} floors}}'**
  String floorsCount(int count);

  /// No description provided for @wingsList.
  ///
  /// In en, this message translates to:
  /// **'wings {list}'**
  String wingsList(String list);

  /// No description provided for @flatValue.
  ///
  /// In en, this message translates to:
  /// **'Flat {label}'**
  String flatValue(String label);

  /// No description provided for @primary.
  ///
  /// In en, this message translates to:
  /// **'Primary'**
  String get primary;

  /// No description provided for @tower.
  ///
  /// In en, this message translates to:
  /// **'Tower'**
  String get tower;

  /// No description provided for @wing.
  ///
  /// In en, this message translates to:
  /// **'Wing'**
  String get wing;

  /// No description provided for @floor.
  ///
  /// In en, this message translates to:
  /// **'Floor'**
  String get floor;

  /// No description provided for @flatNumber.
  ///
  /// In en, this message translates to:
  /// **'Flat number'**
  String get flatNumber;

  /// No description provided for @typeAndSize.
  ///
  /// In en, this message translates to:
  /// **'Type & size'**
  String get typeAndSize;

  /// No description provided for @areaSqft.
  ///
  /// In en, this message translates to:
  /// **'{value} sq ft'**
  String areaSqft(String value);

  /// No description provided for @noParkingRules.
  ///
  /// In en, this message translates to:
  /// **'No parking rules published yet.'**
  String get noParkingRules;

  /// No description provided for @visitorParkingOffered.
  ///
  /// In en, this message translates to:
  /// **'Visitor parking offered'**
  String get visitorParkingOffered;

  /// No description provided for @noVisitorParking.
  ///
  /// In en, this message translates to:
  /// **'No visitor parking'**
  String get noVisitorParking;

  /// No description provided for @paidParkingOffered.
  ///
  /// In en, this message translates to:
  /// **'Paid parking offered'**
  String get paidParkingOffered;

  /// No description provided for @noPaidParking.
  ///
  /// In en, this message translates to:
  /// **'No paid parking'**
  String get noPaidParking;

  /// No description provided for @maxVehiclesPerFlat.
  ///
  /// In en, this message translates to:
  /// **'Up to {count} vehicles per flat'**
  String maxVehiclesPerFlat(int count);

  /// No description provided for @parkingAreas.
  ///
  /// In en, this message translates to:
  /// **'Parking areas'**
  String get parkingAreas;

  /// No description provided for @configuredByOffice.
  ///
  /// In en, this message translates to:
  /// **'Configured by the society office'**
  String get configuredByOffice;

  /// No description provided for @levelValue.
  ///
  /// In en, this message translates to:
  /// **'Level {level}'**
  String levelValue(String level);

  /// No description provided for @reserved.
  ///
  /// In en, this message translates to:
  /// **'Reserved'**
  String get reserved;

  /// No description provided for @slotsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 slot} other{{count} slots}}'**
  String slotsCount(int count);

  /// No description provided for @pkVehicleCar.
  ///
  /// In en, this message translates to:
  /// **'Car'**
  String get pkVehicleCar;

  /// No description provided for @pkVehicleBike.
  ///
  /// In en, this message translates to:
  /// **'Bike'**
  String get pkVehicleBike;

  /// No description provided for @pkVehicleScooter.
  ///
  /// In en, this message translates to:
  /// **'Scooter'**
  String get pkVehicleScooter;

  /// No description provided for @pkVehicleOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get pkVehicleOther;

  /// No description provided for @pkRegNotSubmitted.
  ///
  /// In en, this message translates to:
  /// **'Not submitted'**
  String get pkRegNotSubmitted;

  /// No description provided for @pkRegPending.
  ///
  /// In en, this message translates to:
  /// **'Pending approval'**
  String get pkRegPending;

  /// No description provided for @pkRegApproved.
  ///
  /// In en, this message translates to:
  /// **'Approved'**
  String get pkRegApproved;

  /// No description provided for @pkRegRejected.
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get pkRegRejected;

  /// No description provided for @pkRegSuspended.
  ///
  /// In en, this message translates to:
  /// **'Suspended'**
  String get pkRegSuspended;

  /// No description provided for @pkUsageResident.
  ///
  /// In en, this message translates to:
  /// **'Resident'**
  String get pkUsageResident;

  /// No description provided for @pkUsageVisitor.
  ///
  /// In en, this message translates to:
  /// **'Visitor'**
  String get pkUsageVisitor;

  /// No description provided for @pkUsagePaid.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get pkUsagePaid;

  /// No description provided for @pkUsageSociety.
  ///
  /// In en, this message translates to:
  /// **'Society vehicles'**
  String get pkUsageSociety;

  /// No description provided for @pkUsageStaff.
  ///
  /// In en, this message translates to:
  /// **'Management staff'**
  String get pkUsageStaff;

  /// No description provided for @pkUsageService.
  ///
  /// In en, this message translates to:
  /// **'Service & maintenance'**
  String get pkUsageService;

  /// No description provided for @pkUsageEmergency.
  ///
  /// In en, this message translates to:
  /// **'Emergency'**
  String get pkUsageEmergency;

  /// No description provided for @pkUsageCommon.
  ///
  /// In en, this message translates to:
  /// **'Common use'**
  String get pkUsageCommon;

  /// No description provided for @pkUsageReserved.
  ///
  /// In en, this message translates to:
  /// **'Reserved'**
  String get pkUsageReserved;

  /// No description provided for @pkCategoryResident.
  ///
  /// In en, this message translates to:
  /// **'Resident'**
  String get pkCategoryResident;

  /// No description provided for @pkCategoryVisitor.
  ///
  /// In en, this message translates to:
  /// **'Visitor'**
  String get pkCategoryVisitor;

  /// No description provided for @pkCategoryPaid.
  ///
  /// In en, this message translates to:
  /// **'Paid parking'**
  String get pkCategoryPaid;

  /// No description provided for @pkCategorySociety.
  ///
  /// In en, this message translates to:
  /// **'Society vehicle'**
  String get pkCategorySociety;

  /// No description provided for @pkCategoryStaff.
  ///
  /// In en, this message translates to:
  /// **'Staff'**
  String get pkCategoryStaff;

  /// No description provided for @pkCategoryService.
  ///
  /// In en, this message translates to:
  /// **'Service'**
  String get pkCategoryService;

  /// No description provided for @pkCategoryEmergency.
  ///
  /// In en, this message translates to:
  /// **'Emergency'**
  String get pkCategoryEmergency;

  /// No description provided for @pkAllocPermanent.
  ///
  /// In en, this message translates to:
  /// **'Permanent'**
  String get pkAllocPermanent;

  /// No description provided for @pkAllocTemporary.
  ///
  /// In en, this message translates to:
  /// **'Temporary'**
  String get pkAllocTemporary;

  /// No description provided for @pkAllocVisitor.
  ///
  /// In en, this message translates to:
  /// **'Visitor'**
  String get pkAllocVisitor;

  /// No description provided for @pkAllocPaid.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get pkAllocPaid;

  /// No description provided for @pkAllocSociety.
  ///
  /// In en, this message translates to:
  /// **'Society'**
  String get pkAllocSociety;

  /// No description provided for @pkAllocActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get pkAllocActive;

  /// No description provided for @pkAllocPending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get pkAllocPending;

  /// No description provided for @pkAllocExpired.
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get pkAllocExpired;

  /// No description provided for @pkAllocRevoked.
  ///
  /// In en, this message translates to:
  /// **'Revoked'**
  String get pkAllocRevoked;

  /// No description provided for @pkAllocSuspended.
  ///
  /// In en, this message translates to:
  /// **'Suspended'**
  String get pkAllocSuspended;

  /// No description provided for @pkPermitResident.
  ///
  /// In en, this message translates to:
  /// **'Resident permit'**
  String get pkPermitResident;

  /// No description provided for @pkPermitTemporary.
  ///
  /// In en, this message translates to:
  /// **'Temporary permit'**
  String get pkPermitTemporary;

  /// No description provided for @pkPermitVisitor.
  ///
  /// In en, this message translates to:
  /// **'Visitor permit'**
  String get pkPermitVisitor;

  /// No description provided for @pkPermitPaidMonthly.
  ///
  /// In en, this message translates to:
  /// **'Monthly paid permit'**
  String get pkPermitPaidMonthly;

  /// No description provided for @pkPermitSociety.
  ///
  /// In en, this message translates to:
  /// **'Society vehicle permit'**
  String get pkPermitSociety;

  /// No description provided for @pkPermitStaff.
  ///
  /// In en, this message translates to:
  /// **'Staff permit'**
  String get pkPermitStaff;

  /// No description provided for @pkPermitService.
  ///
  /// In en, this message translates to:
  /// **'Service permit'**
  String get pkPermitService;

  /// No description provided for @pkPermitEmergency.
  ///
  /// In en, this message translates to:
  /// **'Emergency permit'**
  String get pkPermitEmergency;

  /// No description provided for @pkPermitActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get pkPermitActive;

  /// No description provided for @pkPermitPendingPayment.
  ///
  /// In en, this message translates to:
  /// **'Payment pending'**
  String get pkPermitPendingPayment;

  /// No description provided for @pkPermitExpired.
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get pkPermitExpired;

  /// No description provided for @pkPermitRevoked.
  ///
  /// In en, this message translates to:
  /// **'Revoked'**
  String get pkPermitRevoked;

  /// No description provided for @pkPermitSuspended.
  ///
  /// In en, this message translates to:
  /// **'Suspended'**
  String get pkPermitSuspended;

  /// No description provided for @pkRequestAdditionalSlot.
  ///
  /// In en, this message translates to:
  /// **'Additional permanent slot'**
  String get pkRequestAdditionalSlot;

  /// No description provided for @pkRequestTemporaryPermit.
  ///
  /// In en, this message translates to:
  /// **'Temporary parking permit'**
  String get pkRequestTemporaryPermit;

  /// No description provided for @pkRequestVisitorSlot.
  ///
  /// In en, this message translates to:
  /// **'Visitor parking'**
  String get pkRequestVisitorSlot;

  /// No description provided for @pkRequestPaidPermit.
  ///
  /// In en, this message translates to:
  /// **'Monthly paid permit'**
  String get pkRequestPaidPermit;

  /// No description provided for @pkRequestPending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get pkRequestPending;

  /// No description provided for @pkRequestApproved.
  ///
  /// In en, this message translates to:
  /// **'Approved'**
  String get pkRequestApproved;

  /// No description provided for @pkRequestRejected.
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get pkRequestRejected;

  /// No description provided for @pkRequestExpired.
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get pkRequestExpired;

  /// No description provided for @pkRequestCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get pkRequestCancelled;

  /// No description provided for @pkSessionInside.
  ///
  /// In en, this message translates to:
  /// **'Inside'**
  String get pkSessionInside;

  /// No description provided for @pkSessionOverstay.
  ///
  /// In en, this message translates to:
  /// **'Overstay'**
  String get pkSessionOverstay;

  /// No description provided for @pkSessionExited.
  ///
  /// In en, this message translates to:
  /// **'Exited'**
  String get pkSessionExited;

  /// No description provided for @pkSessionCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get pkSessionCancelled;

  /// No description provided for @pkPayNoCharge.
  ///
  /// In en, this message translates to:
  /// **'No charge'**
  String get pkPayNoCharge;

  /// No description provided for @pkPayPending.
  ///
  /// In en, this message translates to:
  /// **'Payment pending'**
  String get pkPayPending;

  /// No description provided for @pkPayPaid.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get pkPayPaid;

  /// No description provided for @pkPayFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed'**
  String get pkPayFailed;

  /// No description provided for @pkPayRefunded.
  ///
  /// In en, this message translates to:
  /// **'Refunded'**
  String get pkPayRefunded;

  /// No description provided for @pkPayWaived.
  ///
  /// In en, this message translates to:
  /// **'Waived'**
  String get pkPayWaived;

  /// No description provided for @pkMethodCash.
  ///
  /// In en, this message translates to:
  /// **'Cash'**
  String get pkMethodCash;

  /// No description provided for @pkMethodUpiAtGate.
  ///
  /// In en, this message translates to:
  /// **'UPI at the gate'**
  String get pkMethodUpiAtGate;

  /// No description provided for @pkMethodCardAtGate.
  ///
  /// In en, this message translates to:
  /// **'Card at the gate'**
  String get pkMethodCardAtGate;

  /// No description provided for @pkMethodUpi.
  ///
  /// In en, this message translates to:
  /// **'UPI'**
  String get pkMethodUpi;

  /// No description provided for @pkMethodBankTransfer.
  ///
  /// In en, this message translates to:
  /// **'Bank transfer'**
  String get pkMethodBankTransfer;

  /// No description provided for @pkMethodOnline.
  ///
  /// In en, this message translates to:
  /// **'Online'**
  String get pkMethodOnline;

  /// No description provided for @pkMethodWaiver.
  ///
  /// In en, this message translates to:
  /// **'Waiver'**
  String get pkMethodWaiver;

  /// No description provided for @pkPerHour.
  ///
  /// In en, this message translates to:
  /// **'per hour'**
  String get pkPerHour;

  /// No description provided for @pkPerDay.
  ///
  /// In en, this message translates to:
  /// **'per day'**
  String get pkPerDay;

  /// No description provided for @pkPerMonth.
  ///
  /// In en, this message translates to:
  /// **'per month'**
  String get pkPerMonth;

  /// No description provided for @pkDecisionAllowed.
  ///
  /// In en, this message translates to:
  /// **'Entry authorised'**
  String get pkDecisionAllowed;

  /// No description provided for @pkDecisionAlreadyInside.
  ///
  /// In en, this message translates to:
  /// **'Already inside'**
  String get pkDecisionAlreadyInside;

  /// No description provided for @pkDecisionNeedsApproval.
  ///
  /// In en, this message translates to:
  /// **'Needs resident approval'**
  String get pkDecisionNeedsApproval;

  /// No description provided for @pkDecisionNotRegistered.
  ///
  /// In en, this message translates to:
  /// **'Not registered'**
  String get pkDecisionNotRegistered;

  /// No description provided for @pkDecisionDenied.
  ///
  /// In en, this message translates to:
  /// **'Entry not allowed'**
  String get pkDecisionDenied;

  /// No description provided for @pkSlotFree.
  ///
  /// In en, this message translates to:
  /// **'Free'**
  String get pkSlotFree;

  /// No description provided for @pkSlotOccupied.
  ///
  /// In en, this message translates to:
  /// **'Occupied'**
  String get pkSlotOccupied;

  /// No description provided for @pkSlotReserved.
  ///
  /// In en, this message translates to:
  /// **'Allotted / booked'**
  String get pkSlotReserved;

  /// No description provided for @pkSlotClosed.
  ///
  /// In en, this message translates to:
  /// **'Closed'**
  String get pkSlotClosed;

  /// No description provided for @vehicleEntryTitle.
  ///
  /// In en, this message translates to:
  /// **'Vehicle entry'**
  String get vehicleEntryTitle;

  /// No description provided for @confirmEntryQuestion.
  ///
  /// In en, this message translates to:
  /// **'Confirm entry?'**
  String get confirmEntryQuestion;

  /// No description provided for @startPaidParkingQuestion.
  ///
  /// In en, this message translates to:
  /// **'Start paid parking?'**
  String get startPaidParkingQuestion;

  /// No description provided for @confirmEnteringThrough.
  ///
  /// In en, this message translates to:
  /// **'Confirm {vehicle} is entering through {gate} now.'**
  String confirmEnteringThrough(String vehicle, String gate);

  /// No description provided for @directToSlot.
  ///
  /// In en, this message translates to:
  /// **'Direct it to slot {slot}.'**
  String directToSlot(String slot);

  /// No description provided for @chargesCalculatedAtExit.
  ///
  /// In en, this message translates to:
  /// **'Charges at {amount} {unit} are calculated by the server at exit.'**
  String chargesCalculatedAtExit(String amount, String unit);

  /// No description provided for @recordEntry.
  ///
  /// In en, this message translates to:
  /// **'Record entry'**
  String get recordEntry;

  /// No description provided for @startPaidParking.
  ///
  /// In en, this message translates to:
  /// **'Start paid parking'**
  String get startPaidParking;

  /// No description provided for @vehicleNumber.
  ///
  /// In en, this message translates to:
  /// **'Vehicle number'**
  String get vehicleNumber;

  /// No description provided for @verifyVehicle.
  ///
  /// In en, this message translates to:
  /// **'Verify vehicle'**
  String get verifyVehicle;

  /// No description provided for @serverChecksNote.
  ///
  /// In en, this message translates to:
  /// **'The server checks registration, permits, visitor approval and parking capacity before entry.'**
  String get serverChecksNote;

  /// No description provided for @verifyAgain.
  ///
  /// In en, this message translates to:
  /// **'Verify again'**
  String get verifyAgain;

  /// No description provided for @confirmEntry.
  ///
  /// In en, this message translates to:
  /// **'Confirm entry'**
  String get confirmEntry;

  /// No description provided for @openSessionRecordExit.
  ///
  /// In en, this message translates to:
  /// **'Open session · record exit'**
  String get openSessionRecordExit;

  /// No description provided for @openVisitorRequest.
  ///
  /// In en, this message translates to:
  /// **'Open visitor request'**
  String get openVisitorRequest;

  /// No description provided for @registerVisitorForApproval.
  ///
  /// In en, this message translates to:
  /// **'Register visitor for approval'**
  String get registerVisitorForApproval;

  /// No description provided for @doNotAllowEntry.
  ///
  /// In en, this message translates to:
  /// **'Do not allow entry'**
  String get doNotAllowEntry;

  /// No description provided for @serverNotAuthorised.
  ///
  /// In en, this message translates to:
  /// **'The server did not authorise this vehicle. Contact your supervisor if the driver disputes it.'**
  String get serverNotAuthorised;

  /// No description provided for @paidParking.
  ///
  /// In en, this message translates to:
  /// **'Paid parking'**
  String get paidParking;

  /// No description provided for @ratesBySociety.
  ///
  /// In en, this message translates to:
  /// **'Rates configured by the society'**
  String get ratesBySociety;

  /// No description provided for @estimateTwoHours.
  ///
  /// In en, this message translates to:
  /// **'Estimate for 2 hours'**
  String get estimateTwoHours;

  /// No description provided for @showEstimateTwoHours.
  ///
  /// In en, this message translates to:
  /// **'Show estimate for 2 hours'**
  String get showEstimateTwoHours;

  /// No description provided for @visitorLabel.
  ///
  /// In en, this message translates to:
  /// **'Visitor'**
  String get visitorLabel;

  /// No description provided for @slot.
  ///
  /// In en, this message translates to:
  /// **'Slot'**
  String get slot;

  /// No description provided for @permit.
  ///
  /// In en, this message translates to:
  /// **'Permit'**
  String get permit;

  /// No description provided for @allowedUntil.
  ///
  /// In en, this message translates to:
  /// **'Allowed until'**
  String get allowedUntil;

  /// No description provided for @checkValidUntil.
  ///
  /// In en, this message translates to:
  /// **'This check is valid until {time}.'**
  String checkValidUntil(String time);

  /// No description provided for @entryRecordedTitle.
  ///
  /// In en, this message translates to:
  /// **'Entry recorded'**
  String get entryRecordedTitle;

  /// No description provided for @atServerTime.
  ///
  /// In en, this message translates to:
  /// **'At {time} (server time)'**
  String atServerTime(String time);

  /// No description provided for @assignedSlot.
  ///
  /// In en, this message translates to:
  /// **'Assigned slot'**
  String get assignedSlot;

  /// No description provided for @anyFreeSlot.
  ///
  /// In en, this message translates to:
  /// **'Any free slot in the area'**
  String get anyFreeSlot;

  /// No description provided for @validParkingPeriod.
  ///
  /// In en, this message translates to:
  /// **'Valid parking period'**
  String get validParkingPeriod;

  /// No description provided for @untilTime.
  ///
  /// In en, this message translates to:
  /// **'Until {time}'**
  String untilTime(String time);

  /// No description provided for @type.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get type;

  /// No description provided for @visitorCheckInRecorded.
  ///
  /// In en, this message translates to:
  /// **'The visitor check-in was recorded with this entry.'**
  String get visitorCheckInRecorded;

  /// No description provided for @chargesCollectedAtExit.
  ///
  /// In en, this message translates to:
  /// **'Charges: {amount} {unit}, collected at exit.'**
  String chargesCollectedAtExit(String amount, String unit);

  /// No description provided for @openSession.
  ///
  /// In en, this message translates to:
  /// **'Open session'**
  String get openSession;

  /// No description provided for @vehiclesAndParking.
  ///
  /// In en, this message translates to:
  /// **'Vehicles & parking'**
  String get vehiclesAndParking;

  /// No description provided for @searchVehicles.
  ///
  /// In en, this message translates to:
  /// **'Search vehicles'**
  String get searchVehicles;

  /// No description provided for @vehicleActions.
  ///
  /// In en, this message translates to:
  /// **'Vehicle actions'**
  String get vehicleActions;

  /// No description provided for @vehiclesInside.
  ///
  /// In en, this message translates to:
  /// **'Vehicles inside'**
  String get vehiclesInside;

  /// No description provided for @todaysEntries.
  ///
  /// In en, this message translates to:
  /// **'Today\'s entries'**
  String get todaysEntries;

  /// No description provided for @todaysExits.
  ///
  /// In en, this message translates to:
  /// **'Today\'s exits'**
  String get todaysExits;

  /// No description provided for @visitorVehiclesExpected.
  ///
  /// In en, this message translates to:
  /// **'Visitor vehicles expected'**
  String get visitorVehiclesExpected;

  /// No description provided for @slotsFree.
  ///
  /// In en, this message translates to:
  /// **'Slots free'**
  String get slotsFree;

  /// No description provided for @pendingParkingRequests.
  ///
  /// In en, this message translates to:
  /// **'Pending parking requests'**
  String get pendingParkingRequests;

  /// No description provided for @paidSessions.
  ///
  /// In en, this message translates to:
  /// **'Paid sessions'**
  String get paidSessions;

  /// No description provided for @overstays.
  ///
  /// In en, this message translates to:
  /// **'Overstays'**
  String get overstays;

  /// No description provided for @parkingAvailability.
  ///
  /// In en, this message translates to:
  /// **'Parking availability'**
  String get parkingAvailability;

  /// No description provided for @slotMap.
  ///
  /// In en, this message translates to:
  /// **'Slot map'**
  String get slotMap;

  /// No description provided for @recentVehicleMovements.
  ///
  /// In en, this message translates to:
  /// **'Recent vehicle movements'**
  String get recentVehicleMovements;

  /// No description provided for @allSessions.
  ///
  /// In en, this message translates to:
  /// **'All sessions'**
  String get allSessions;

  /// No description provided for @noVehicleMovements.
  ///
  /// In en, this message translates to:
  /// **'No vehicle movements yet'**
  String get noVehicleMovements;

  /// No description provided for @verifyThenRecord.
  ///
  /// In en, this message translates to:
  /// **'Verify, then record entry'**
  String get verifyThenRecord;

  /// No description provided for @vehicleExit.
  ///
  /// In en, this message translates to:
  /// **'Vehicle Exit'**
  String get vehicleExit;

  /// No description provided for @chargesAndExit.
  ///
  /// In en, this message translates to:
  /// **'Charges and exit'**
  String get chargesAndExit;

  /// No description provided for @searchVehicle.
  ///
  /// In en, this message translates to:
  /// **'Search Vehicle'**
  String get searchVehicle;

  /// No description provided for @searchVehicleSub.
  ///
  /// In en, this message translates to:
  /// **'Number, flat, slot, permit'**
  String get searchVehicleSub;

  /// No description provided for @societyVehicles.
  ///
  /// In en, this message translates to:
  /// **'Society Vehicles'**
  String get societyVehicles;

  /// No description provided for @societyVehiclesSub.
  ///
  /// In en, this message translates to:
  /// **'Society, staff, service'**
  String get societyVehiclesSub;

  /// No description provided for @offDutyParkingMessage.
  ///
  /// In en, this message translates to:
  /// **'Start your shift before verifying vehicles or recording entries and exits.'**
  String get offDutyParkingMessage;

  /// No description provided for @slotNumber.
  ///
  /// In en, this message translates to:
  /// **'Slot {number}'**
  String slotNumber(String number);

  /// No description provided for @searchHintVehicle.
  ///
  /// In en, this message translates to:
  /// **'Vehicle number, e.g. MH12AB'**
  String get searchHintVehicle;

  /// No description provided for @searchHintFlat.
  ///
  /// In en, this message translates to:
  /// **'Flat, e.g. A-1204'**
  String get searchHintFlat;

  /// No description provided for @searchHintSlot.
  ///
  /// In en, this message translates to:
  /// **'Slot, e.g. B1-012'**
  String get searchHintSlot;

  /// No description provided for @searchHintPermit.
  ///
  /// In en, this message translates to:
  /// **'Permit number, e.g. GW-RES-0142'**
  String get searchHintPermit;

  /// No description provided for @societyStaffVehicles.
  ///
  /// In en, this message translates to:
  /// **'Society & staff vehicles'**
  String get societyStaffVehicles;

  /// No description provided for @vehicleNo.
  ///
  /// In en, this message translates to:
  /// **'Vehicle no.'**
  String get vehicleNo;

  /// No description provided for @all.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get all;

  /// No description provided for @findSocietyVehicle.
  ///
  /// In en, this message translates to:
  /// **'Find a society or staff vehicle'**
  String get findSocietyVehicle;

  /// No description provided for @societySearchHelp.
  ///
  /// In en, this message translates to:
  /// **'Type part of the number or permit (e.g. \"MH12S\" or \"GW-STF\"). Society, staff, service and emergency vehicles are authorised by their permit.'**
  String get societySearchHelp;

  /// No description provided for @searchMinChars.
  ///
  /// In en, this message translates to:
  /// **'Type at least 2 characters. Only details security needs are shown.'**
  String get searchMinChars;

  /// No description provided for @noVehicleFound.
  ///
  /// In en, this message translates to:
  /// **'No vehicle found'**
  String get noVehicleFound;

  /// No description provided for @checkNumberOrVerify.
  ///
  /// In en, this message translates to:
  /// **'Check the number, or verify it at Vehicle Entry to see what the server says.'**
  String get checkNumberOrVerify;

  /// No description provided for @untilLower.
  ///
  /// In en, this message translates to:
  /// **'until {date}'**
  String untilLower(String date);

  /// No description provided for @openSessionExit.
  ///
  /// In en, this message translates to:
  /// **'Open session · exit'**
  String get openSessionExit;

  /// No description provided for @verifyForEntry.
  ///
  /// In en, this message translates to:
  /// **'Verify for entry'**
  String get verifyForEntry;

  /// No description provided for @vehicleExitTitle.
  ///
  /// In en, this message translates to:
  /// **'Vehicle exit'**
  String get vehicleExitTitle;

  /// No description provided for @parkingSessions.
  ///
  /// In en, this message translates to:
  /// **'Parking sessions'**
  String get parkingSessions;

  /// No description provided for @searchSessionsHint.
  ///
  /// In en, this message translates to:
  /// **'Search number, flat, slot or visitor'**
  String get searchSessionsHint;

  /// No description provided for @allTypes.
  ///
  /// In en, this message translates to:
  /// **'All types'**
  String get allTypes;

  /// No description provided for @chargeableOnly.
  ///
  /// In en, this message translates to:
  /// **'Chargeable only'**
  String get chargeableOnly;

  /// No description provided for @noVehiclesHere.
  ///
  /// In en, this message translates to:
  /// **'No vehicles here'**
  String get noVehiclesHere;

  /// No description provided for @noMatchingVehicles.
  ///
  /// In en, this message translates to:
  /// **'No matching vehicles'**
  String get noMatchingVehicles;

  /// No description provided for @vehiclesAppearAfterEntry.
  ///
  /// In en, this message translates to:
  /// **'Vehicles appear here after their entry is recorded.'**
  String get vehiclesAppearAfterEntry;

  /// No description provided for @tryAnotherFilter.
  ///
  /// In en, this message translates to:
  /// **'Try another filter.'**
  String get tryAnotherFilter;

  /// No description provided for @collectChargesExit.
  ///
  /// In en, this message translates to:
  /// **'Collect charges · exit'**
  String get collectChargesExit;

  /// No description provided for @vehicleNumberSemantics.
  ///
  /// In en, this message translates to:
  /// **'Vehicle number {number}'**
  String vehicleNumberSemantics(String number);

  /// No description provided for @permissionRequired.
  ///
  /// In en, this message translates to:
  /// **'Permission required'**
  String get permissionRequired;

  /// No description provided for @vehiclePermissionMessage.
  ///
  /// In en, this message translates to:
  /// **'Vehicle entry and parking need the \"Vehicle entry\" permission. Ask your supervisor to enable it.'**
  String get vehiclePermissionMessage;

  /// No description provided for @feeEstimate.
  ///
  /// In en, this message translates to:
  /// **'Fee estimate'**
  String get feeEstimate;

  /// No description provided for @fromServer.
  ///
  /// In en, this message translates to:
  /// **'From server'**
  String get fromServer;

  /// No description provided for @subtotal.
  ///
  /// In en, this message translates to:
  /// **'Subtotal'**
  String get subtotal;

  /// No description provided for @tax.
  ///
  /// In en, this message translates to:
  /// **'Tax'**
  String get tax;

  /// No description provided for @total.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get total;

  /// No description provided for @quoteFootnote.
  ///
  /// In en, this message translates to:
  /// **'Calculated by the society server at {time}. The final amount is confirmed by the server.'**
  String quoteFootnote(String time);

  /// No description provided for @quoteFootnoteWithExpiry.
  ///
  /// In en, this message translates to:
  /// **'Calculated by the society server at {time}, valid until {until}. The final amount is confirmed by the server.'**
  String quoteFootnoteWithExpiry(String time, String until);

  /// No description provided for @pkKindPaid.
  ///
  /// In en, this message translates to:
  /// **'paid'**
  String get pkKindPaid;

  /// No description provided for @availabilityNone.
  ///
  /// In en, this message translates to:
  /// **'No {kind} parking free for this time'**
  String availabilityNone(String kind);

  /// No description provided for @slotFreesAround.
  ///
  /// In en, this message translates to:
  /// **'A slot frees up around {time}.'**
  String slotFreesAround(String time);

  /// No description provided for @paidAlternative.
  ///
  /// In en, this message translates to:
  /// **'Paid parking is available instead.'**
  String get paidAlternative;

  /// No description provided for @tryDifferentTime.
  ///
  /// In en, this message translates to:
  /// **'Try a different time.'**
  String get tryDifferentTime;

  /// No description provided for @twoWheeler.
  ///
  /// In en, this message translates to:
  /// **'two-wheeler'**
  String get twoWheeler;

  /// No description provided for @slotsFreeOf.
  ///
  /// In en, this message translates to:
  /// **'{available} of {total} {kind} {type} slots free'**
  String slotsFreeOf(int available, int total, String kind, String type);

  /// No description provided for @parkingSession.
  ///
  /// In en, this message translates to:
  /// **'Parking session'**
  String get parkingSession;

  /// No description provided for @charges.
  ///
  /// In en, this message translates to:
  /// **'Charges'**
  String get charges;

  /// No description provided for @parkingSlot.
  ///
  /// In en, this message translates to:
  /// **'Parking slot'**
  String get parkingSlot;

  /// No description provided for @notAssigned.
  ///
  /// In en, this message translates to:
  /// **'Not assigned'**
  String get notAssigned;

  /// No description provided for @duration.
  ///
  /// In en, this message translates to:
  /// **'Duration'**
  String get duration;

  /// No description provided for @authorisedUntil.
  ///
  /// In en, this message translates to:
  /// **'Authorised until'**
  String get authorisedUntil;

  /// No description provided for @recordedBy.
  ///
  /// In en, this message translates to:
  /// **'Recorded by'**
  String get recordedBy;

  /// No description provided for @noChargeForVehicle.
  ///
  /// In en, this message translates to:
  /// **'No charge for this vehicle'**
  String get noChargeForVehicle;

  /// No description provided for @rate.
  ///
  /// In en, this message translates to:
  /// **'Rate'**
  String get rate;

  /// No description provided for @dueNowEstimate.
  ///
  /// In en, this message translates to:
  /// **'Due now (server estimate)'**
  String get dueNowEstimate;

  /// No description provided for @paidSoFar.
  ///
  /// In en, this message translates to:
  /// **'Paid so far'**
  String get paidSoFar;

  /// No description provided for @paymentStatus.
  ///
  /// In en, this message translates to:
  /// **'Payment status'**
  String get paymentStatus;

  /// No description provided for @viewReceipt.
  ///
  /// In en, this message translates to:
  /// **'View receipt'**
  String get viewReceipt;

  /// No description provided for @recordAmountReceivedQuestion.
  ///
  /// In en, this message translates to:
  /// **'Record {amount} received?'**
  String recordAmountReceivedQuestion(String amount);

  /// No description provided for @confirmCollected.
  ///
  /// In en, this message translates to:
  /// **'Confirm you collected {amount} by {method} from the driver of {vehicle}. The server issues the receipt.'**
  String confirmCollected(String amount, String method, String vehicle);

  /// No description provided for @recordPayment.
  ///
  /// In en, this message translates to:
  /// **'Record payment'**
  String get recordPayment;

  /// No description provided for @recordExitForQuestion.
  ///
  /// In en, this message translates to:
  /// **'Record exit for {vehicle}?'**
  String recordExitForQuestion(String vehicle);

  /// No description provided for @exitTimeByServer.
  ///
  /// In en, this message translates to:
  /// **'The exit time is set by the server.'**
  String get exitTimeByServer;

  /// No description provided for @visitorExitRecordedToo.
  ///
  /// In en, this message translates to:
  /// **'{name}\'s visitor exit is recorded too.'**
  String visitorExitRecordedToo(String name);

  /// No description provided for @slotBecomesFree.
  ///
  /// In en, this message translates to:
  /// **'Slot {number} becomes free.'**
  String slotBecomesFree(String number);

  /// No description provided for @exitRecordedAt.
  ///
  /// In en, this message translates to:
  /// **'Exit recorded at {time}.'**
  String exitRecordedAt(String time);

  /// No description provided for @exitPermissionMessage.
  ///
  /// In en, this message translates to:
  /// **'Recording vehicle exits needs the \"Vehicle entry\" permission. Ask your supervisor.'**
  String get exitPermissionMessage;

  /// No description provided for @offDutyExitMessage.
  ///
  /// In en, this message translates to:
  /// **'Start your shift before recording exits or payments.'**
  String get offDutyExitMessage;

  /// No description provided for @paymentRecorded.
  ///
  /// In en, this message translates to:
  /// **'Payment recorded'**
  String get paymentRecorded;

  /// No description provided for @collectChargesBeforeExit.
  ///
  /// In en, this message translates to:
  /// **'Collect charges before exit'**
  String get collectChargesBeforeExit;

  /// No description provided for @outstandingCharges.
  ///
  /// In en, this message translates to:
  /// **'The server reports outstanding charges for this vehicle.'**
  String get outstandingCharges;

  /// No description provided for @getCurrentCharge.
  ///
  /// In en, this message translates to:
  /// **'Get current charge'**
  String get getCurrentCharge;

  /// No description provided for @chargeToCollect.
  ///
  /// In en, this message translates to:
  /// **'Charge to collect'**
  String get chargeToCollect;

  /// No description provided for @collectedBy.
  ///
  /// In en, this message translates to:
  /// **'Collected by'**
  String get collectedBy;

  /// No description provided for @transactionReferenceOptional.
  ///
  /// In en, this message translates to:
  /// **'Transaction reference (optional)'**
  String get transactionReferenceOptional;

  /// No description provided for @recordAmountPayment.
  ///
  /// In en, this message translates to:
  /// **'Record {amount} payment'**
  String recordAmountPayment(String amount);

  /// No description provided for @onlyRecordReceived.
  ///
  /// In en, this message translates to:
  /// **'Only record money you have received. The app never marks a payment as paid by itself.'**
  String get onlyRecordReceived;

  /// No description provided for @exitUnlocksAfterPayment.
  ///
  /// In en, this message translates to:
  /// **'Exit unlocks after the server records the payment.'**
  String get exitUnlocksAfterPayment;

  /// No description provided for @receipt.
  ///
  /// In en, this message translates to:
  /// **'Receipt'**
  String get receipt;

  /// No description provided for @receiptPendingMessage.
  ///
  /// In en, this message translates to:
  /// **'A receipt is issued once the payment is recorded by the security desk or society office.'**
  String get receiptPendingMessage;

  /// No description provided for @noReceiptIssued.
  ///
  /// In en, this message translates to:
  /// **'No receipt was issued for this payment.'**
  String get noReceiptIssued;

  /// No description provided for @amount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get amount;

  /// No description provided for @paymentMethod.
  ///
  /// In en, this message translates to:
  /// **'Payment method'**
  String get paymentMethod;

  /// No description provided for @paymentDate.
  ///
  /// In en, this message translates to:
  /// **'Payment date'**
  String get paymentDate;

  /// No description provided for @parkingReceipt.
  ///
  /// In en, this message translates to:
  /// **'Parking receipt'**
  String get parkingReceipt;

  /// No description provided for @receiptNumber.
  ///
  /// In en, this message translates to:
  /// **'Receipt number'**
  String get receiptNumber;

  /// No description provided for @issuedAt.
  ///
  /// In en, this message translates to:
  /// **'Issued {time}'**
  String issuedAt(String time);

  /// No description provided for @issuedAtBy.
  ///
  /// In en, this message translates to:
  /// **'Issued {time} by {name}'**
  String issuedAtBy(String time, String name);

  /// No description provided for @receivedFrom.
  ///
  /// In en, this message translates to:
  /// **'Received from {name}'**
  String receivedFrom(String name);

  /// No description provided for @totalPaid.
  ///
  /// In en, this message translates to:
  /// **'Total paid'**
  String get totalPaid;

  /// No description provided for @receiptKeepNote.
  ///
  /// In en, this message translates to:
  /// **'Issued by the society server. Keep this receipt for your records.'**
  String get receiptKeepNote;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'hi'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'hi':
      return AppLocalizationsHi();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
