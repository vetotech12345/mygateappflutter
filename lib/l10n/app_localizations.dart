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
