// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Hindi (`hi`).
class AppLocalizationsHi extends AppLocalizations {
  AppLocalizationsHi([String locale = 'hi']) : super(locale);

  @override
  String get navHome => 'होम';

  @override
  String get navNewEntry => 'नई एंट्री';

  @override
  String get navHistory => 'इतिहास';

  @override
  String get navProfile => 'प्रोफ़ाइल';

  @override
  String get tryAgain => 'फिर से कोशिश करें';

  @override
  String get retry => 'फिर से';

  @override
  String get cancel => 'रद्द करें';

  @override
  String get loading => 'लोड हो रहा है';

  @override
  String get loadMore => 'और दिखाएँ';

  @override
  String get search => 'खोजें';

  @override
  String get clearSearch => 'खोज साफ़ करें';

  @override
  String get errorNoInternet => 'इंटरनेट कनेक्शन नहीं है';

  @override
  String get errorTimeout => 'जवाब आने में बहुत देर हुई';

  @override
  String get errorAccessDenied => 'अनुमति नहीं है';

  @override
  String get errorNotFound => 'नहीं मिला';

  @override
  String get errorSessionExpired => 'सेशन खत्म हो गया';

  @override
  String get errorNotAvailable => 'अभी उपलब्ध नहीं';

  @override
  String get errorCouldNotLoad => 'यह लोड नहीं हो सका';

  @override
  String get errorMsgOffline =>
      'आप ऑफ़लाइन हैं। इंटरनेट कनेक्शन जाँचें और फिर से कोशिश करें।';

  @override
  String get errorMsgTimeout =>
      'सर्वर जवाब देने में बहुत समय ले रहा है। कृपया फिर से कोशिश करें।';

  @override
  String get errorMsgSessionExpired =>
      'आपका सेशन खत्म हो गया है। कृपया फिर से लॉग इन करें।';

  @override
  String get errorMsgForbidden => 'आपको यह करने की अनुमति नहीं है।';

  @override
  String get errorMsgNotFound => 'जो आप ढूँढ रहे थे, वह नहीं मिला।';

  @override
  String get errorMsgConflict =>
      'यह पहले ही बदल चुका है। रिफ़्रेश करके फिर से कोशिश करें।';

  @override
  String get errorMsgValidation => 'कृपया जानकारी जाँचें और फिर से कोशिश करें।';

  @override
  String get errorMsgFeatureUnavailable =>
      'यह सुविधा अभी आपकी सोसाइटी के सर्वर पर चालू नहीं है।';

  @override
  String get errorMsgServer =>
      'हमारी तरफ़ से कुछ गड़बड़ हुई। थोड़ी देर बाद फिर से कोशिश करें।';

  @override
  String get errorMsgUnknown => 'कुछ गड़बड़ हो गई। कृपया फिर से कोशिश करें।';

  @override
  String offlineShowingSaved(String time) {
    return 'आप ऑफ़लाइन हैं। $time बजे का सेव किया डेटा दिख रहा है।';
  }

  @override
  String get offlineNoSaved =>
      'आप ऑफ़लाइन हैं। नई एंट्री के लिए इंटरनेट चाहिए; जहाँ उपलब्ध है, सेव की गई सूची दिख रही है।';

  @override
  String serverUnreachableShowingSaved(String time) {
    return 'सर्वर से जुड़ नहीं पा रहे। $time बजे का सेव किया डेटा दिख रहा है।';
  }

  @override
  String get dutyStatus => 'ड्यूटी की स्थिति';

  @override
  String get onDuty => 'ड्यूटी पर';

  @override
  String get offDuty => 'ड्यूटी पर नहीं';

  @override
  String dutyRecordingAt(String gate) {
    return '$gate पर एंट्री दर्ज हो रही हैं';
  }

  @override
  String get dutyStartPrompt =>
      'गेट एंट्री दर्ज करने के लिए अपनी शिफ्ट शुरू करें।';

  @override
  String get shiftStarted => 'शिफ्ट शुरू हो गई। सतर्क रहें!';

  @override
  String get shiftEnded => 'शिफ्ट खत्म हो गई।';

  @override
  String get dutySwitchLabel => 'ड्यूटी पर';

  @override
  String get actionNewVisitor => 'नई विज़िटर एंट्री';

  @override
  String get actionNewVisitorSub => 'नाम दर्ज करें और मंज़ूरी माँगें';

  @override
  String get actionVisitorExit => 'विज़िटर का निकास';

  @override
  String get actionVisitorExitSub => 'बाहर जाने वालों को दर्ज करें';

  @override
  String insideNowCount(int count) {
    return 'अभी $count अंदर';
  }

  @override
  String get actionDelivery => 'डिलीवरी एंट्री';

  @override
  String get actionDeliverySub => 'खाना, कूरियर, पार्सल';

  @override
  String get actionStaff => 'घरेलू स्टाफ़ एंट्री';

  @override
  String get actionStaffSub => 'स्टाफ़ को अंदर या बाहर दर्ज करें';

  @override
  String get actionApprovals => 'बाकी मंज़ूरियाँ';

  @override
  String get actionApprovalsSub => 'निवासियों के जवाब का इंतज़ार';

  @override
  String get actionAlerts => 'इमरजेंसी अलर्ट';

  @override
  String get alertsNoneActive => 'कोई अलर्ट नहीं';

  @override
  String alertsActiveNow(int count) {
    return 'अभी $count चालू';
  }

  @override
  String get actionKidExit => 'बच्चों का निकास';

  @override
  String get kidNoPasses => 'अभी कोई पास नहीं';

  @override
  String kidReadyAndOut(int ready, int out) {
    return '$ready जा सकते हैं · $out बाहर';
  }

  @override
  String get actionGatePass => 'गेट पास';

  @override
  String get gatePassCheckItems => 'बाहर जा रहे सामान की जाँच';

  @override
  String gatePassValidNow(int count) {
    return 'अभी $count मान्य';
  }

  @override
  String get actionHistory => 'एंट्री इतिहास';

  @override
  String get actionHistorySub => 'विज़िटर, डिलीवरी, स्टाफ़';

  @override
  String get actionVehicleEntry => 'वाहन एंट्री';

  @override
  String get actionVehicleEntrySub => 'वाहन जाँचें और दर्ज करें';

  @override
  String get actionParking => 'वाहन और पार्किंग';

  @override
  String get actionParkingSub => 'निकास, सेशन, खाली जगह';

  @override
  String get greetingMorning => 'सुप्रभात';

  @override
  String get greetingAfternoon => 'नमस्ते';

  @override
  String get greetingEvening => 'शुभ संध्या';

  @override
  String societyDetailsLabel(String society) {
    return '$society, सोसाइटी की जानकारी';
  }

  @override
  String get todayAtGate => 'आज गेट पर';

  @override
  String get statTodayVisitors => 'आज के विज़िटर';

  @override
  String get statPendingApprovals => 'बाकी मंज़ूरियाँ';

  @override
  String get statApprovedVisitors => 'मंज़ूर विज़िटर';

  @override
  String get statInsideNow => 'अभी अंदर';

  @override
  String get statDeliveryEntries => 'डिलीवरी एंट्री';

  @override
  String get statStaffInside => 'अंदर स्टाफ़';

  @override
  String get quickActions => 'तुरंत काम';

  @override
  String get recentActivity => 'हाल की गतिविधि';

  @override
  String get historyAction => 'इतिहास';

  @override
  String get newEntryTitle => 'नई एंट्री';

  @override
  String get offDutyTitle => 'आप ड्यूटी पर नहीं हैं';

  @override
  String get offDutyMessage => 'एंट्री दर्ज करने से पहले अपनी शिफ्ट शुरू करें।';

  @override
  String get startShift => 'शिफ्ट शुरू करें';

  @override
  String get whatRecording => 'आप क्या दर्ज कर रहे हैं?';

  @override
  String get preApprovedQuestion => 'पहले से मंज़ूर विज़िटर?';

  @override
  String get verifyInviteCode => 'इनवाइट कोड जाँचें';

  @override
  String get verifyInviteCodeSub => 'निवासी का भेजा 6 अंकों का कोड डालें';

  @override
  String get entryHistoryTitle => 'एंट्री इतिहास';

  @override
  String get historyVisitors => 'विज़िटर';

  @override
  String get historyDeliveries => 'डिलीवरी';

  @override
  String get historyStaff => 'स्टाफ़';

  @override
  String get searchVisitorsHint => 'नाम, मोबाइल, फ़्लैट या वाहन खोजें';

  @override
  String get searchDeliveriesHint => 'कंपनी, एजेंट या फ़्लैट खोजें';

  @override
  String get rangeToday => 'आज';

  @override
  String get rangeWeek => 'पिछले 7 दिन';

  @override
  String get rangeAll => 'सभी';

  @override
  String get noVisitorEntries => 'कोई विज़िटर एंट्री नहीं';

  @override
  String get noDeliveryEntries => 'कोई डिलीवरी एंट्री नहीं';

  @override
  String get noStaffAttendance => 'स्टाफ़ की कोई हाज़िरी नहीं';

  @override
  String get tryLongerRange => 'लंबी तारीख़ चुनकर देखें।';

  @override
  String get profileTitle => 'प्रोफ़ाइल';

  @override
  String get editProfile => 'प्रोफ़ाइल बदलें';

  @override
  String get securityStaff => 'सुरक्षा स्टाफ़';

  @override
  String get permissions => 'अनुमतियाँ';

  @override
  String get assignedBySupervisor => 'आपके सुपरवाइज़र ने दी हैं';

  @override
  String get permVisitorEntry => 'विज़िटर एंट्री और निकास';

  @override
  String get permDeliveryEntry => 'डिलीवरी एंट्री';

  @override
  String get permStaffAttendance => 'घरेलू स्टाफ़ की हाज़िरी';

  @override
  String get permVehicleEntry => 'वाहन एंट्री, निकास और पार्किंग';

  @override
  String get settings => 'सेटिंग्स';

  @override
  String get notificationPreferences => 'नोटिफ़िकेशन सेटिंग्स';

  @override
  String get helpSupport => 'मदद और सहायता';

  @override
  String get theme => 'थीम';

  @override
  String get themeSystem => 'सिस्टम';

  @override
  String get themeLight => 'लाइट';

  @override
  String get themeDark => 'डार्क';

  @override
  String get language => 'भाषा';

  @override
  String get languagePhone => 'फ़ोन की भाषा';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageHindi => 'हिन्दी';

  @override
  String get logOut => 'लॉग आउट';

  @override
  String get logOutQuestion => 'लॉग आउट करें?';

  @override
  String get logOutMessage =>
      'दोबारा साइन इन करने तक इस फ़ोन पर गेट नोटिफ़िकेशन नहीं आएँगे।';

  @override
  String statusSemantics(String label) {
    return 'स्थिति: $label';
  }

  @override
  String get approvalsTitle => 'मंज़ूरियाँ';

  @override
  String get tabWaiting => 'इंतज़ार में';

  @override
  String get tabReadyForEntry => 'एंट्री के लिए तैयार';

  @override
  String get approvalsNothingWaiting => 'कोई इंतज़ार में नहीं';

  @override
  String get approvalsNothingWaitingMessage =>
      'निवासियों को भेजी गई रिक्वेस्ट उनके जवाब तक यहाँ दिखेंगी।';

  @override
  String get approvalsNoneCleared => 'अभी किसी को मंज़ूरी नहीं मिली';

  @override
  String get approvalsNoneClearedMessage =>
      'मंज़ूर और पहले से बुलाए गए विज़िटर यहाँ दिखेंगे, एंट्री दर्ज करने के लिए तैयार।';

  @override
  String get verifyCodeError => '6 अंकों का इनवाइट कोड डालें';

  @override
  String get verifyCodeButton => 'कोड जाँचें';

  @override
  String get verifyAnotherCode => 'दूसरा कोड जाँचें';

  @override
  String get verifyCodeInstructions =>
      'विज़िटर से निवासी का भेजा 6 अंकों का कोड पूछें।';

  @override
  String get inviteCodeLabel => 'इनवाइट कोड';

  @override
  String get notValid => 'मान्य नहीं';

  @override
  String get validInvite => 'मान्य इनवाइट';

  @override
  String get validInviteMessage =>
      'निवासी ने पहले से मंज़ूरी दी है। विज़िटर से मिलान करें, फिर एंट्री दर्ज करें।';

  @override
  String get visitorExitTitle => 'विज़िटर का निकास';

  @override
  String visitorExitTitleCount(int count) {
    return 'विज़िटर का निकास · $count अंदर';
  }

  @override
  String get noVisitorsInside => 'अंदर कोई विज़िटर नहीं';

  @override
  String get noMatchingVisitorsInside => 'अंदर ऐसा कोई विज़िटर नहीं';

  @override
  String get visitorsInsideEmptyMessage =>
      'एंट्री दर्ज होने के बाद विज़िटर यहाँ दिखेंगे।';

  @override
  String get tryAnotherSearch =>
      'कोई दूसरा नाम, फ़्लैट या मोबाइल नंबर आज़माएँ।';

  @override
  String get domesticHelpTitle => 'घरेलू स्टाफ़';

  @override
  String get searchStaffHint => 'नाम, फ़्लैट, मोबाइल या पास नंबर खोजें';

  @override
  String get staffAll => 'सारा स्टाफ़';

  @override
  String get staffInside => 'अंदर';

  @override
  String get staffOutside => 'बाहर';

  @override
  String get staffNoPermission =>
      'आप स्टाफ़ देख सकते हैं, पर हाज़िरी दर्ज करने के लिए सुपरवाइज़र की अनुमति चाहिए।';

  @override
  String get noStaffFound => 'कोई स्टाफ़ नहीं मिला';

  @override
  String noStaffMatch(String query) {
    return '\"$query\" से कोई स्टाफ़ नहीं मिला';
  }

  @override
  String get staffRegisteredOnly =>
      'सिर्फ़ सोसाइटी ऑफ़िस में रजिस्टर्ड स्टाफ़ को ही अंदर दर्ज किया जा सकता है।';

  @override
  String get gatePassCodeError => '6 अंकों का गेट पास कोड डालें';

  @override
  String get gatePassTitle => 'गेट पास';

  @override
  String get gatePassInstructions =>
      'सामान ले जाने वाले से 6 अंकों का कोड पूछें।';

  @override
  String get gatePassCodeLabel => 'गेट पास कोड';

  @override
  String get checkCode => 'कोड जाँचें';

  @override
  String get noGatePassesToday => 'आज कोई गेट पास नहीं';

  @override
  String get noGatePassWarning =>
      'पास नहीं है? फ़र्नीचर, उपकरण या डिब्बे बाहर न जाने दें। फ़्लैट में फ़ोन करें।';

  @override
  String get sectionValidNow => 'अभी मान्य';

  @override
  String get sectionLater => 'बाद में';

  @override
  String get kidExitTitle => 'बच्चों का निकास';

  @override
  String get searchChildHint => 'बच्चा या फ़्लैट खोजें';

  @override
  String get kidPassRule =>
      'बच्चे को सिर्फ़ अभी मान्य पास पर ही जाने दें। पास नहीं है? उसे गेट पर रोकें और फ़्लैट में फ़ोन करें।';

  @override
  String get noKidPasses => 'अभी कोई किड पास नहीं';

  @override
  String noKidPassesMatch(String query) {
    return '\"$query\" से कोई पास नहीं मिला';
  }

  @override
  String get kidPassesFromParents => 'माता-पिता के बनाए पास यहाँ दिखेंगे।';

  @override
  String get sectionOutNow => 'अभी बाहर';

  @override
  String get markReturn => 'वापसी दर्ज करें';

  @override
  String get sectionCanLeaveNow => 'अभी जा सकते हैं';

  @override
  String get markExit => 'निकास दर्ज करें';

  @override
  String get emergencyAlertsTitle => 'इमरजेंसी अलर्ट';

  @override
  String get raiseAlert => 'अलर्ट भेजें';

  @override
  String get noEmergencyAlerts => 'कोई इमरजेंसी अलर्ट नहीं';

  @override
  String get alertsEmptyGuard =>
      'निवासियों के भेजे अलर्ट यहाँ और आपकी होम स्क्रीन पर दिखेंगे।';

  @override
  String get alertsEmptyResident =>
      'इमरजेंसी में अलर्ट भेजें, यह हर गेट की सुरक्षा तक तुरंत पहुँचेगा।';

  @override
  String get newVisitorTitle => 'नई विज़िटर एंट्री';

  @override
  String get sendForApproval => 'मंज़ूरी के लिए भेजें';

  @override
  String requestSentTo(String flat) {
    return '$flat को रिक्वेस्ट भेजी गई। मंज़ूरी का इंतज़ार है।';
  }

  @override
  String get gateLabel => 'गेट';

  @override
  String yourAssignedGate(String gate) {
    return '$gate (आपका तय गेट)';
  }

  @override
  String get visitorName => 'विज़िटर का नाम';

  @override
  String get fullNameHint => 'पूरा नाम';

  @override
  String get mobileNumber => 'मोबाइल नंबर';

  @override
  String get visitorCategory => 'विज़िटर का प्रकार';

  @override
  String get purposeOfVisit => 'आने का कारण';

  @override
  String get orTypePurpose => 'या कारण लिखें';

  @override
  String get visitorPhoto => 'विज़िटर की फ़ोटो';

  @override
  String get takeVisitorPhoto => 'विज़िटर की फ़ोटो लें';

  @override
  String get vehicleNumberOptional => 'वाहन नंबर (वैकल्पिक)';

  @override
  String get selectDeliveryType => 'डिलीवरी का प्रकार चुनें';

  @override
  String deliverySentForApproval(String flat) {
    return 'मंज़ूरी के लिए $flat को भेजा गया।';
  }

  @override
  String get deliveryNoApproval =>
      'मंज़ूरी की ज़रूरत नहीं। एजेंट के अंदर जाते समय एंट्री दर्ज करें।';

  @override
  String get deliveryEntryTitle => 'डिलीवरी एंट्री';

  @override
  String get registerDelivery => 'डिलीवरी दर्ज करें';

  @override
  String get deliveryType => 'डिलीवरी का प्रकार';

  @override
  String get company => 'कंपनी';

  @override
  String get orTypeCompany => 'या कंपनी का नाम लिखें';

  @override
  String get agentName => 'एजेंट का नाम';

  @override
  String get agentNameHint => 'डिलीवरी एजेंट का नाम';

  @override
  String get agentMobileOptional => 'एजेंट का मोबाइल (वैकल्पिक)';

  @override
  String get packages => 'पैकेट';

  @override
  String get fewerPackages => 'कम पैकेट';

  @override
  String get morePackages => 'ज़्यादा पैकेट';

  @override
  String get notesOptional => 'नोट (वैकल्पिक)';

  @override
  String todayAt(String time) {
    return 'आज, $time';
  }

  @override
  String yesterdayAt(String time) {
    return 'कल, $time';
  }

  @override
  String tomorrowAt(String time) {
    return 'कल, $time';
  }

  @override
  String get justNow => 'अभी-अभी';

  @override
  String minutesAgo(int count) {
    return '$count मिनट पहले';
  }

  @override
  String hoursAgo(int count) {
    return '$count घंटे पहले';
  }

  @override
  String get yesterday => 'कल';

  @override
  String get durationUnderMinute => 'एक मिनट से कम';

  @override
  String durationMinutes(int minutes) {
    return '$minutes मिनट';
  }

  @override
  String durationHours(int hours) {
    return '$hours घंटे';
  }

  @override
  String durationHoursMinutes(int hours, int minutes) {
    return '$hours घंटे $minutes मिनट';
  }

  @override
  String validationRequired(String field) {
    return '$field ज़रूरी है';
  }

  @override
  String get validationThisField => 'यह जानकारी';

  @override
  String get validationEnterMobile => 'मोबाइल नंबर डालें';

  @override
  String get validationMobileDigits => 'मोबाइल नंबर 10 अंकों का होना चाहिए';

  @override
  String get validationMobileInvalid => 'सही भारतीय मोबाइल नंबर डालें';

  @override
  String get validationEnterOtp => '6 अंकों का कोड डालें';

  @override
  String get validationOtpDigits => 'कोड 6 अंकों का होना चाहिए';

  @override
  String get validationName => 'नाम';

  @override
  String validationTooShort(String field) {
    return '$field बहुत छोटा है';
  }

  @override
  String validationTooLong(String field) {
    return '$field बहुत लंबा है';
  }

  @override
  String validationLettersOnly(String field) {
    return '$field में सिर्फ़ अक्षर हो सकते हैं';
  }

  @override
  String get validationEmail => 'सही ईमेल पता डालें';

  @override
  String get validationVehicleNumber => 'सही वाहन नंबर डालें';

  @override
  String validationMinChars(String field, int min) {
    return '$field कम से कम $min अक्षर का होना चाहिए';
  }

  @override
  String validationMaxChars(String field, int max) {
    return '$field $max अक्षर से कम होना चाहिए';
  }

  @override
  String get takePhoto => 'फ़ोटो लें';

  @override
  String get chooseFromGallery => 'गैलरी से चुनें';

  @override
  String get cameraUnavailable =>
      'कैमरा या गैलरी नहीं खुल सकी। ऐप की अनुमतियाँ जाँचें।';

  @override
  String get photoAdded => 'फ़ोटो जुड़ गई';

  @override
  String get tapToAddPhoto => 'फ़ोटो जोड़ने के लिए टैप करें';

  @override
  String get remove => 'हटाएँ';

  @override
  String get selectHint => 'चुनें';

  @override
  String get noMatches => 'कुछ नहीं मिला';

  @override
  String get verificationCode => 'वेरिफ़िकेशन कोड';

  @override
  String codeInputSemantics(String label, int length) {
    return '$label, $length अंक';
  }

  @override
  String get addReasonOptional => 'कारण लिखें (वैकल्पिक)';

  @override
  String get noActivityToday => 'आज अभी कोई गतिविधि नहीं।';

  @override
  String get destinationTower => 'किस टावर में जाना है';

  @override
  String towerLabel(String tower) {
    return 'टावर $tower';
  }

  @override
  String get destinationFlat => 'किस फ़्लैट में जाना है';

  @override
  String get selectFlat => 'फ़्लैट चुनें';

  @override
  String flatOption(String number, String label) {
    return 'फ़्लैट $number  ·  $label';
  }

  @override
  String get selectDestinationFlat => 'जिस फ़्लैट में जाना है, उसे चुनें';

  @override
  String get pageNotFound => 'पेज नहीं मिला';

  @override
  String get pageNotFoundMessage =>
      'यह पेज मौजूद नहीं है या आपको इसकी अनुमति नहीं है।';

  @override
  String get goToHome => 'होम पर जाएँ';

  @override
  String get loginTagline =>
      'गेट मंज़ूरी, डिलीवरी, घरेलू स्टाफ़ और सोसाइटी की ख़बरें — सब एक ऐप में।';

  @override
  String get residentsLabel => 'निवासी';

  @override
  String get welcome => 'स्वागत है';

  @override
  String get loginPrompt =>
      'सोसाइटी में रजिस्टर्ड मोबाइल नंबर से साइन इन करें।';

  @override
  String get continueWithMobile => 'मोबाइल नंबर से आगे बढ़ें';

  @override
  String get loginRolesNote =>
      'निवासी और सुरक्षा स्टाफ़ एक ही ऐप इस्तेमाल करते हैं। आपकी पहुँच और भूमिका सोसाइटी ऑफ़िस तय करता है।';

  @override
  String get sendVerificationCode => 'वेरिफ़िकेशन कोड भेजें';

  @override
  String get enterMobileTitle => 'अपना मोबाइल नंबर डालें';

  @override
  String get enterMobileSubtitle =>
      'आपकी पहचान जाँचने के लिए हम 6 अंकों का कोड भेजेंगे।';

  @override
  String get mobileOnRecordNote =>
      'वही नंबर डालें जो सोसाइटी ऑफ़िस के रिकॉर्ड में है। सामान्य SMS शुल्क लग सकता है।';

  @override
  String codeResentTo(String mobile) {
    return '$mobile पर नया कोड भेजा गया है';
  }

  @override
  String get codeExpired => 'आपका कोड खत्म हो गया है';

  @override
  String get codeExpiredMessage =>
      'आगे बढ़ने के लिए नया वेरिफ़िकेशन कोड मँगाएँ।';

  @override
  String get enterMobileNumber => 'मोबाइल नंबर डालें';

  @override
  String get verifyAndContinue => 'जाँचें और आगे बढ़ें';

  @override
  String get verifyYourNumber => 'अपना नंबर वेरिफ़ाई करें';

  @override
  String otpSentTo(int length, String mobile) {
    return '$mobile पर भेजा गया $length अंकों का कोड डालें';
  }

  @override
  String get changeNumber => 'नंबर बदलें';

  @override
  String get didntGetCode => 'कोड नहीं मिला?';

  @override
  String resendIn(String seconds) {
    return '0:$seconds में फिर से भेजें';
  }

  @override
  String get resendCode => 'कोड फिर से भेजें';

  @override
  String get onboarding1Title => 'जानिए गेट पर कौन है';

  @override
  String get onboarding1Message =>
      'कहीं से भी एक टैप में विज़िटर को मंज़ूरी दें या मना करें। मेहमानों को पहले से एक बार के कोड से बुलाएँ।';

  @override
  String get chipApproved => 'मंज़ूर';

  @override
  String get onboarding2Title => 'डिलीवरी और घरेलू स्टाफ़, सब व्यवस्थित';

  @override
  String get onboarding2Message =>
      'पार्सल आने पर सूचना पाएँ और देखें कि आपका घरेलू स्टाफ़ कब आया और कब गया।';

  @override
  String get chipParcelAtGate => 'पार्सल गेट पर';

  @override
  String get chipCheckedInSample => '8:05 am पर अंदर आए';

  @override
  String get onboarding3Title => 'आपकी सोसाइटी, एक ही जगह';

  @override
  String get onboarding3Message =>
      'सोसाइटी ऑफ़िस के नोटिस पढ़ें और शिकायत दर्ज करके उसका हल होने तक देखें।';

  @override
  String get chipNewNotice => 'नया नोटिस';

  @override
  String get chipInProgress => 'काम चल रहा है';

  @override
  String get skip => 'छोड़ें';

  @override
  String get getStarted => 'शुरू करें';

  @override
  String get next => 'आगे';

  @override
  String get profileUpdated => 'प्रोफ़ाइल अपडेट हो गई';

  @override
  String get saveChanges => 'बदलाव सेव करें';

  @override
  String get continueLabel => 'आगे बढ़ें';

  @override
  String get completeProfile => 'अपनी प्रोफ़ाइल पूरी करें';

  @override
  String profileSetupSubtitle(String mobile) {
    return '$mobile से साइन इन किया है। अपना नाम बताएँ, ताकि सुरक्षा स्टाफ़ और पड़ोसी आपको पहचान सकें।';
  }

  @override
  String get fullName => 'पूरा नाम';

  @override
  String get nameExampleHint => 'जैसे प्रिया शर्मा';

  @override
  String get emailOptional => 'ईमेल पता (वैकल्पिक)';

  @override
  String get profileManagedByOffice =>
      'सोसाइटी, फ़्लैट और भूमिका की जानकारी सोसाइटी ऑफ़िस संभालता है। कुछ ग़लत लगे तो उनसे संपर्क करें।';

  @override
  String get settingUp => 'सब तैयार हो रहा है';

  @override
  String get verifyingAccount =>
      'आपका अकाउंट जाँचा जा रहा है और सोसाइटी की जानकारी लोड हो रही है…';

  @override
  String get couldNotSignIn => 'हम आपको साइन इन नहीं कर पाए';

  @override
  String get backToLogin => 'लॉगिन पर वापस जाएँ';

  @override
  String towerFlatValue(String tower, String number) {
    return 'टावर $tower, फ़्लैट $number';
  }

  @override
  String get visitorStatusPending => 'मंज़ूरी का इंतज़ार';

  @override
  String get visitorStatusApproved => 'मंज़ूर';

  @override
  String get visitorStatusRejected => 'मना किया';

  @override
  String get visitorStatusPreApproved => 'पहले से मंज़ूर';

  @override
  String get visitorStatusInside => 'अंदर';

  @override
  String get visitorStatusExited => 'बाहर गए';

  @override
  String get visitorStatusCancelled => 'रद्द';

  @override
  String get visitorStatusExpired => 'समय खत्म';

  @override
  String waitingSince(String time) {
    return '$time से इंतज़ार';
  }

  @override
  String get inviteActive => 'इनवाइट चालू';

  @override
  String validUntil(String time) {
    return '$time तक मान्य';
  }

  @override
  String enteredAt(String time) {
    return '$time पर अंदर आए';
  }

  @override
  String exitedAt(String time) {
    return '$time पर बाहर गए';
  }

  @override
  String rejectVisitorQuestion(String name) {
    return '$name को मना करें?';
  }

  @override
  String get rejectVisitor => 'विज़िटर को मना करें';

  @override
  String get reasonNotExpecting => 'किसी का इंतज़ार नहीं था';

  @override
  String get reasonNotAtHome => 'घर पर नहीं हूँ';

  @override
  String get reasonUnknownPerson => 'अनजान व्यक्ति';

  @override
  String get reject => 'मना करें';

  @override
  String get approve => 'मंज़ूरी दें';

  @override
  String get markEntry => 'एंट्री दर्ज करें';

  @override
  String entryRecordedFor(String name) {
    return '$name की एंट्री दर्ज हो गई।';
  }

  @override
  String get recordExit => 'निकास दर्ज करें';

  @override
  String get recordExitQuestion => 'निकास दर्ज करें?';

  @override
  String leavingNow(String name, String flat) {
    return '$name ($flat) अभी परिसर से बाहर जा रहे हैं।';
  }

  @override
  String exitRecordedFor(String name) {
    return '$name का निकास दर्ज हो गया।';
  }

  @override
  String inviteCodeSemantics(String digits) {
    return 'इनवाइट कोड $digits';
  }

  @override
  String get copyInviteMessage => 'इनवाइट मैसेज कॉपी करें';

  @override
  String get inviteMessageCopiedPaste =>
      'इनवाइट मैसेज कॉपी हो गया। इसे किसी भी चैट ऐप में पेस्ट करें।';

  @override
  String validFromTo(String from, String until) {
    return '$from – $until तक मान्य';
  }

  @override
  String get inviteNoApprovalNeeded =>
      'गार्ड गेट पर यह कोड जाँचेगा। मंज़ूरी के लिए फ़ोन की ज़रूरत नहीं।';

  @override
  String get visitorDetails => 'विज़िटर की जानकारी';

  @override
  String get details => 'जानकारी';

  @override
  String get visitorId => 'विज़िटर ID';

  @override
  String callName(String name) {
    return '$name को फ़ोन करें';
  }

  @override
  String get visitorType => 'विज़िटर का प्रकार';

  @override
  String get purpose => 'कारण';

  @override
  String get vehicle => 'वाहन';

  @override
  String get guests => 'मेहमान';

  @override
  String get invited => 'बुलाया गया';

  @override
  String get requested => 'रिक्वेस्ट की गई';

  @override
  String byName(String name) {
    return '$name द्वारा';
  }

  @override
  String get entry => 'एंट्री';

  @override
  String get exit => 'निकास';

  @override
  String get insideFor => 'कितनी देर से अंदर';

  @override
  String get timeInside => 'अंदर रहने का समय';

  @override
  String get activity => 'गतिविधि';

  @override
  String get noResponseYet => 'अभी कोई जवाब नहीं';

  @override
  String noResponseMessage(String duration) {
    return '$duration से इंतज़ार। आप निवासी को फ़ोन कर सकते हैं या यह रिक्वेस्ट रद्द कर सकते हैं।';
  }

  @override
  String waitingForFlat(String flat) {
    return '$flat के जवाब का इंतज़ार';
  }

  @override
  String get residentNotified =>
      'निवासी को सूचना भेज दी गई है। यह स्क्रीन अपने आप अपडेट होगी।';

  @override
  String waitingAtGate(String gate) {
    return '$gate पर इंतज़ार';
  }

  @override
  String get theGate => 'गेट';

  @override
  String get approveOrReject =>
      'मंज़ूरी दें तो सुरक्षा स्टाफ़ अंदर आने देगा, मना करें तो एंट्री नहीं होगी।';

  @override
  String get approvedByResident => 'निवासी ने मंज़ूरी दी';

  @override
  String get markEntryWhenWalksIn => 'विज़िटर अंदर आए तो एंट्री दर्ज करें।';

  @override
  String get entryNotPermitted => 'एंट्री की अनुमति नहीं';

  @override
  String get residentDeclined => 'निवासी ने इस विज़िटर को मना कर दिया।';

  @override
  String reasonValue(String reason) {
    return 'कारण: $reason';
  }

  @override
  String get currentlyInside => 'अभी अंदर है';

  @override
  String get cancelInviteQuestion => 'यह इनवाइट रद्द करें?';

  @override
  String get cancelRequestQuestion => 'यह रिक्वेस्ट रद्द करें?';

  @override
  String inviteCancelMessage(String name, String code) {
    return '$name अब कोड $code से अंदर नहीं आ पाएँगे।';
  }

  @override
  String requestWithdrawMessage(String name) {
    return '$name की रिक्वेस्ट वापस ले ली जाएगी और निवासी से अब नहीं पूछा जाएगा।';
  }

  @override
  String get cancelInvite => 'इनवाइट रद्द करें';

  @override
  String get cancelRequest => 'रिक्वेस्ट रद्द करें';

  @override
  String get keep => 'रहने दें';

  @override
  String get inviteCancelled => 'इनवाइट रद्द हो गया।';

  @override
  String get requestCancelled => 'रिक्वेस्ट रद्द हो गई।';

  @override
  String get copyInvite => 'इनवाइट कॉपी करें';

  @override
  String get inviteMessageCopied => 'इनवाइट मैसेज कॉपी हो गया।';

  @override
  String get deliveryStatusPending => 'मंज़ूरी का इंतज़ार';

  @override
  String get deliveryStatusApproved => 'मंज़ूर';

  @override
  String get deliveryStatusRejected => 'मना किया';

  @override
  String get deliveryStatusLeftAtGate => 'सुरक्षा डेस्क पर';

  @override
  String get deliveryStatusEntered => 'एजेंट अंदर';

  @override
  String get deliveryStatusCompleted => 'पूरी हुई';

  @override
  String get deliveryStatusCancelled => 'रद्द';

  @override
  String packagesCount(int count) {
    return '$count पैकेट';
  }

  @override
  String get rejectDeliveryQuestion => 'यह डिलीवरी मना करें?';

  @override
  String rejectDeliveryMessage(String company) {
    return 'सुरक्षा स्टाफ़ $company के एजेंट को लौटा देगा।';
  }

  @override
  String get deliveryRejected => 'डिलीवरी मना कर दी गई।';

  @override
  String get atGate => 'गेट पर रखें';

  @override
  String get keptAtGateMessage => 'सुरक्षा स्टाफ़ इसे गेट पर रखेगा।';

  @override
  String get deliveryApproved => 'डिलीवरी मंज़ूर हो गई।';

  @override
  String get entryRecorded => 'एंट्री दर्ज हो गई।';

  @override
  String get exitRecorded => 'निकास दर्ज हो गया।';

  @override
  String get deliveryDetails => 'डिलीवरी की जानकारी';

  @override
  String get deliveryAtGate => 'डिलीवरी गेट पर है';

  @override
  String get deliveryApproveOptions =>
      'एजेंट को ऊपर आने की मंज़ूरी दें, सुरक्षा स्टाफ़ से गेट पर रखवाएँ, या मना करें।';

  @override
  String get keptAtSecurityDesk => 'सुरक्षा डेस्क पर रखी है';

  @override
  String get handOverWhenCollected => 'निवासी लेने आएँ तो उन्हें दे दें।';

  @override
  String collectFromDesk(String gate) {
    return 'इसे $gate के सुरक्षा डेस्क से ले लें।';
  }

  @override
  String get residentRejectedDelivery => 'निवासी ने यह डिलीवरी मना कर दी।';

  @override
  String get allowedBySocietyRules => 'सोसाइटी के नियमों से अनुमति';

  @override
  String get markEntryWhenAgentGoesIn => 'एजेंट अंदर जाए तो एंट्री दर्ज करें।';

  @override
  String get deliveryId => 'डिलीवरी ID';

  @override
  String get category => 'श्रेणी';

  @override
  String get deliveryAgent => 'डिलीवरी एजेंट';

  @override
  String get callAgent => 'एजेंट को फ़ोन करें';

  @override
  String get flat => 'फ़्लैट';

  @override
  String get approval => 'मंज़ूरी';

  @override
  String get approvalRequired => 'निवासी की मंज़ूरी ज़रूरी';

  @override
  String get approvalNotRequired => 'इस श्रेणी के लिए ज़रूरी नहीं';

  @override
  String get notes => 'नोट';

  @override
  String get arrived => 'पहुँचा';

  @override
  String get statusHistory => 'स्थिति का इतिहास';

  @override
  String checkedInAt(String time) {
    return '$time पर अंदर आए';
  }

  @override
  String leftAt(String time) {
    return '$time पर गए';
  }

  @override
  String get noRecentEntries => 'हाल में कोई एंट्री नहीं';

  @override
  String get noStaffPermission =>
      'आपको स्टाफ़ की हाज़िरी दर्ज करने की अनुमति नहीं है।';

  @override
  String get checkOut => 'बाहर दर्ज करें';

  @override
  String get checkIn => 'अंदर दर्ज करें';

  @override
  String staffCheckedOut(String name) {
    return '$name बाहर दर्ज हुए।';
  }

  @override
  String staffCheckedIn(String name) {
    return '$name अंदर दर्ज हुए।';
  }

  @override
  String get nowLabel => 'अभी';

  @override
  String get staffProfile => 'स्टाफ़ प्रोफ़ाइल';

  @override
  String get currentStatus => 'अभी की स्थिति';

  @override
  String get mobile => 'मोबाइल';

  @override
  String get assignedFlats => 'जिन फ़्लैट में काम करते हैं';

  @override
  String get staffPass => 'स्टाफ़ पास';

  @override
  String get workingSince => 'कब से काम कर रहे हैं';

  @override
  String get attendanceHistory => 'हाज़िरी का इतिहास';

  @override
  String get attendanceHistorySub => 'गेट पर दर्ज एंट्री और निकास';

  @override
  String get noAttendanceYet => 'अभी कोई हाज़िरी दर्ज नहीं।';

  @override
  String get loadingEllipsis => 'लोड हो रहा है…';

  @override
  String get showMore => 'और दिखाएँ';

  @override
  String get statusCancelled => 'रद्द';

  @override
  String get statusExpired => 'समय खत्म';

  @override
  String get startsLater => 'बाद में शुरू होगा';

  @override
  String get notValidYet => 'अभी मान्य नहीं';

  @override
  String validFrom(String time) {
    return '$time से मान्य।';
  }

  @override
  String get gpPhaseExited => 'सामान बाहर गया';

  @override
  String get gpPhaseRejected => 'गेट पर रोका गया';

  @override
  String get gpPurposeShifting => 'घर बदलना (शिफ़्टिंग)';

  @override
  String get gpPurposeRepair => 'मरम्मत / सर्विस';

  @override
  String get gpPurposeSale => 'बेचा गया';

  @override
  String get gpPurposeDonation => 'दान';

  @override
  String get gpPurposeOther => 'अन्य';

  @override
  String codeValue(String code) {
    return 'कोड $code';
  }

  @override
  String gatePassCodeSemantics(String digits) {
    return 'गेट पास कोड $digits';
  }

  @override
  String copyMessageFor(String name) {
    return '$name के लिए मैसेज कॉपी करें';
  }

  @override
  String messageCopiedSendTo(String name) {
    return 'मैसेज कॉपी हो गया। इसे किसी भी चैट ऐप से $name को भेजें।';
  }

  @override
  String gpShareWith(String name) {
    return 'इसे $name के साथ शेयर करें। सुरक्षा स्टाफ़ बाहर जाने देने से पहले कोड और सामान जाँचेगा।';
  }

  @override
  String get gpCancelQuestion => 'यह गेट पास रद्द करें?';

  @override
  String gpCancelMessage(String code) {
    return 'सुरक्षा स्टाफ़ कोड $code से सामान बाहर नहीं जाने देगा।';
  }

  @override
  String get cancelPass => 'पास रद्द करें';

  @override
  String get keepIt => 'रहने दें';

  @override
  String get gpCancelled => 'गेट पास रद्द हो गया।';

  @override
  String get gpStopQuestion => 'यह सामान रोकें?';

  @override
  String get stopAtGate => 'गेट पर रोकें';

  @override
  String get gpStopHint => 'क्यों? निवासी यह देखेंगे।';

  @override
  String get gpReasonMismatch => 'सामान पास से मेल नहीं खाता';

  @override
  String get gpReasonWrongPerson => 'पास पर लिखा व्यक्ति नहीं है';

  @override
  String get gpReasonMoreItems => 'लिखे से ज़्यादा सामान';

  @override
  String get gpAddReason =>
      'कारण लिखें, ताकि निवासी जान सकें कि क्या ठीक करना है।';

  @override
  String get gpItemsStopped =>
      'सामान रोक दिया गया। निवासी को कारण बता दिया गया है।';

  @override
  String get stop => 'रोकें';

  @override
  String get allowExit => 'बाहर जाने दें';

  @override
  String get gpItemsLetOut =>
      'सामान बाहर जाने दिया। निवासी को सूचना भेज दी गई है।';

  @override
  String get gpCheckItemsMatch =>
      'देखें कि सामान और व्यक्ति पास से मेल खाते हैं, फिर बाहर जाने दें।';

  @override
  String get stoppedAtGate => 'गेट पर रोका गया';

  @override
  String get noReasonGiven => 'कोई कारण नहीं बताया';

  @override
  String get gpCreateNewPass =>
      'अगर सामान अब भी बाहर ले जाना है, तो नया पास बनाएँ।';

  @override
  String get gpNotValidMessage =>
      'यह सामान बाहर न जाने दें। फ़्लैट में फ़ोन करें।';

  @override
  String get items => 'सामान';

  @override
  String itemsCount(int count) {
    return '$count सामान';
  }

  @override
  String get valid => 'मान्य समय';

  @override
  String get carriedBy => 'ले जाने वाले';

  @override
  String get createdBy => 'बनाने वाले';

  @override
  String get stopped => 'रोका गया';

  @override
  String get letOut => 'बाहर जाने दिया';

  @override
  String get kidAlone => 'अकेले';

  @override
  String kidWith(String name) {
    return '$name के साथ';
  }

  @override
  String get kidOverdue => 'देर हो गई';

  @override
  String get kidBackHome => 'घर लौट आए';

  @override
  String kidLeftBackBy(String time, String back) {
    return '$time पर निकले · $back तक लौटना है';
  }

  @override
  String kidNotBackYet(String name) {
    return '$name अभी तक नहीं लौटे';
  }

  @override
  String kidIsOut(String name) {
    return '$name बाहर हैं';
  }

  @override
  String get kidCancelQuestion => 'यह पास रद्द करें?';

  @override
  String kidCancelMessage(String name) {
    return 'सुरक्षा स्टाफ़ इस पास पर $name को जाने नहीं देगा।';
  }

  @override
  String get passCancelled => 'पास रद्द हो गया।';

  @override
  String get kidExitPassTitle => 'बच्चे का निकास पास';

  @override
  String kidExitRecorded(String name) {
    return '$name का निकास दर्ज हो गया। माता-पिता को सूचना भेज दी गई है।';
  }

  @override
  String kidReturnRecorded(String name) {
    return '$name लौट आए। माता-पिता को सूचना भेज दी गई है।';
  }

  @override
  String get callParent => 'माता-पिता को फ़ोन करें';

  @override
  String kidCanLeaveNow(String name) {
    return '$name अभी जा सकते हैं';
  }

  @override
  String kidSecurityWillLetOut(String name, String time) {
    return 'सुरक्षा स्टाफ़ $name को $time तक बाहर जाने देगा।';
  }

  @override
  String kidAskToWait(String name) {
    return '$name से इंतज़ार करने को कहें या माता-पिता को फ़ोन करें।';
  }

  @override
  String kidLeftAt(String time, String back) {
    return '$time पर निकले। $back तक लौटना है।';
  }

  @override
  String kidLeftAtThrough(String time, String gate, String back) {
    return '$time पर $gate से निकले। $back तक लौटना है।';
  }

  @override
  String kidOverdueGuard(String time) {
    return '$time तक लौटना था। माता-पिता को फ़ोन करें।';
  }

  @override
  String kidOverdueParent(String time, String name) {
    return '$time तक लौटना था। $name या सुरक्षा स्टाफ़ को फ़ोन करें।';
  }

  @override
  String get kidNotValidMessage =>
      'इस पास पर बच्चे को जाने न दें। उन्हें गेट पर रोकें और फ़्लैट में फ़ोन करें।';

  @override
  String get going => 'साथ में';

  @override
  String get whereTo => 'कहाँ जा रहे हैं';

  @override
  String get leftLabel => 'निकले';

  @override
  String get backLabel => 'लौटे';

  @override
  String get alertTitleMedical => 'मेडिकल इमरजेंसी';

  @override
  String get alertTitleFire => 'आग';

  @override
  String get alertTitleSecurity => 'सुरक्षा ख़तरा';

  @override
  String get alertTitleLiftStuck => 'लिफ़्ट में फँसे';

  @override
  String get alertTitleAnimal => 'जानवर / कीड़े';

  @override
  String get alertTitleOther => 'इमरजेंसी';

  @override
  String get alertCategoryMedical => 'मेडिकल';

  @override
  String get alertCategoryOther => 'अन्य इमरजेंसी';

  @override
  String get alertStatusWaiting => 'सुरक्षा स्टाफ़ का इंतज़ार';

  @override
  String get alertStatusSeen => 'सुरक्षा स्टाफ़ ने देख लिया';

  @override
  String get alertStatusOnTheWay => 'सुरक्षा स्टाफ़ आ रहा है';

  @override
  String get alertStatusResolved => 'हल हो गया';

  @override
  String get alertGuardNew => 'नया · अभी देखा नहीं';

  @override
  String get alertGuardAcknowledged => 'देख लिया';

  @override
  String get alertGuardResponding => 'पहुँच रहे हैं';

  @override
  String raisedBy(String name) {
    return '$name ने भेजा';
  }

  @override
  String get alertStepSent => 'सुरक्षा स्टाफ़ को अलर्ट भेजा';

  @override
  String alertStatusSemantics(String status) {
    return 'अलर्ट की स्थिति: $status';
  }

  @override
  String get cancelledByResident => 'निवासी ने रद्द किया';

  @override
  String cancelledByResidentAt(String time) {
    return 'निवासी ने $time पर रद्द किया';
  }

  @override
  String activeEmergencies(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count चालू इमरजेंसी',
      one: 'चालू इमरजेंसी',
    );
    return '$_temp0';
  }

  @override
  String get viewAll => 'सब देखें';

  @override
  String alertAtFlatSemantics(String title, String flat, String detail) {
    return '$flat पर $title, $detail';
  }

  @override
  String get alertCancelQuestion => 'यह अलर्ट रद्द करें?';

  @override
  String get cancelAlert => 'अलर्ट रद्द करें';

  @override
  String get reasonOptional => 'कारण (वैकल्पिक)';

  @override
  String get alertReasonFalseAlarm => 'झूठा अलार्म';

  @override
  String get alertReasonNoLongerNeeded => 'अब मदद की ज़रूरत नहीं';

  @override
  String get alertReasonMistake => 'ग़लती से भेजा गया';

  @override
  String get alertCancelledMsg =>
      'अलर्ट रद्द हो गया। सुरक्षा स्टाफ़ को बता दिया गया है।';

  @override
  String get closeAlertTitle => 'यह अलर्ट बंद करें';

  @override
  String get markResolved => 'हल हुआ दर्ज करें';

  @override
  String get whatWasDone => 'क्या किया गया? (वैकल्पिक)';

  @override
  String get alertNoteUnderControl => 'स्थिति काबू में है';

  @override
  String get alertNoteAmbulance => 'एम्बुलेंस बुलाई गई';

  @override
  String get alertNoteLiftTechnician => 'लिफ़्ट टेक्नीशियन बुलाया गया';

  @override
  String get alertNoteFireBrigade => 'फ़ायर ब्रिगेड बुलाई गई';

  @override
  String get alertResolvedMsg =>
      'अलर्ट हल हो गया। परिवार को सूचना दे दी गई है।';

  @override
  String get alertAcknowledgedMsg =>
      'देख लिया। परिवार देख सकता है कि आप मदद कर रहे हैं।';

  @override
  String get emergencyAlertTitle => 'इमरजेंसी अलर्ट';

  @override
  String get callSecurity => 'सुरक्षा को फ़ोन करें';

  @override
  String get imOnMyWay => 'मैं आ रहा हूँ';

  @override
  String get familyToldOnWay => 'परिवार को बता दिया गया है कि आप आ रहे हैं।';

  @override
  String get call => 'फ़ोन करें';

  @override
  String get alertingSecurity => 'सुरक्षा स्टाफ़ को अलर्ट भेजा जा रहा है…';

  @override
  String seenYourAlert(String name) {
    return '$name ने आपका अलर्ट देख लिया';
  }

  @override
  String isOnTheWay(String name) {
    return '$name आ रहे हैं';
  }

  @override
  String get securityLabel => 'सुरक्षा स्टाफ़';

  @override
  String get stayWhereYouAre =>
      'सुरक्षित हों तो वहीं रहें। यह स्क्रीन अपने आप अपडेट होगी।';

  @override
  String get raisedByLabel => 'भेजने वाले';

  @override
  String get raisedLabel => 'कब भेजा';

  @override
  String get familyAlerted => 'परिवार को सूचना दी गई';

  @override
  String get cancellationReason => 'रद्द करने का कारण';

  @override
  String get resolution => 'क्या किया गया';

  @override
  String get acknowledge => 'स्वीकार करें';

  @override
  String get notifTypeVisitorRequests => 'विज़िटर मंज़ूरी की रिक्वेस्ट';

  @override
  String get notifTypeVisitorApproved => 'विज़िटर मंज़ूर';

  @override
  String get notifTypeVisitorRejected => 'विज़िटर को मना किया';

  @override
  String get notifTypeVisitorEntered => 'विज़िटर अंदर आए';

  @override
  String get notifTypeDeliveries => 'डिलीवरी';

  @override
  String get notifTypeDomesticHelp => 'घरेलू स्टाफ़ का आना';

  @override
  String get notifTypeComplaints => 'शिकायत की अपडेट';

  @override
  String get notifTypeAnnouncements => 'सोसाइटी की घोषणाएँ';

  @override
  String get notifTypeParking => 'वाहन और पार्किंग';

  @override
  String get notifTypeEmergency => 'इमरजेंसी अलर्ट';

  @override
  String get notifTypeEmergencyUpdates => 'इमरजेंसी अलर्ट की अपडेट';

  @override
  String get notifTypeKidExit => 'बच्चों का जाना और लौटना';

  @override
  String get notifTypeGatePass => 'गेट पास की जाँच';

  @override
  String get notifTypePolls => 'नए पोल';

  @override
  String get notifTypeEvents => 'सोसाइटी के कार्यक्रम';

  @override
  String get notifTypeAmenityBookings => 'सुविधा की बुकिंग';

  @override
  String get notifTypeMaintenanceBills => 'मेंटेनेंस बिल';

  @override
  String get notifTypeOther => 'अन्य अपडेट';

  @override
  String get notificationsTitle => 'नोटिफ़िकेशन';

  @override
  String get markAllRead => 'सब पढ़ा हुआ करें';

  @override
  String get allCaughtUp => 'सब देख लिया';

  @override
  String get notificationsEmptyMessage =>
      'विज़िटर रिक्वेस्ट, डिलीवरी और सोसाइटी की अपडेट यहाँ दिखेंगी।';

  @override
  String get unreadNotification => 'बिना पढ़ा नोटिफ़िकेशन';

  @override
  String notificationsUnread(int count) {
    return 'नोटिफ़िकेशन, $count बिना पढ़े';
  }

  @override
  String get newNotification => 'नया नोटिफ़िकेशन';

  @override
  String get view => 'देखें';

  @override
  String get pushOn => 'इस फ़ोन पर पुश नोटिफ़िकेशन चालू हैं।';

  @override
  String get pushBlocked =>
      'नोटिफ़िकेशन बंद हैं। फ़ोन की सेटिंग्स में इन्हें चालू करें।';

  @override
  String get pushUnsupported => 'इस बिल्ड में पुश नोटिफ़िकेशन सेट नहीं हैं।';

  @override
  String get pushNotGranted => 'नोटिफ़िकेशन की अनुमति नहीं मिली।';

  @override
  String get pushUnavailable => 'पुश नोटिफ़िकेशन उपलब्ध नहीं';

  @override
  String get pushUnavailableMessage =>
      'इस बिल्ड में Firebase सेट नहीं है। नोटिफ़िकेशन फिर भी ऐप की सूची में दिखेंगे।';

  @override
  String get deviceNotifications => 'फ़ोन के नोटिफ़िकेशन';

  @override
  String get allowNotificationsMessage =>
      'नोटिफ़िकेशन की अनुमति दें, ताकि गेट पर आया कोई भी छूटे नहीं।';

  @override
  String get allowNotifications => 'नोटिफ़िकेशन की अनुमति दें';

  @override
  String get notifyMeAbout => 'इनके बारे में बताएँ';

  @override
  String get alwaysOnSafety => 'हमेशा चालू — आपकी सुरक्षा के लिए ज़रूरी';

  @override
  String get alwaysOnApprovals => 'हमेशा चालू — गेट मंज़ूरी के लिए ज़रूरी';

  @override
  String get societyAndFlat => 'सोसाइटी और फ़्लैट';

  @override
  String get assignment => 'तैनाती';

  @override
  String get verified => 'सत्यापित';

  @override
  String get society => 'सोसाइटी';

  @override
  String get towerWing => 'टावर / विंग';

  @override
  String get flats => 'फ़्लैट';

  @override
  String get occupancy => 'रहने का प्रकार';

  @override
  String get owner => 'मालिक';

  @override
  String get tenant => 'किरायेदार';

  @override
  String get assignedGate => 'तय गेट';

  @override
  String get shift => 'शिफ्ट';

  @override
  String get societyDetailsSwitch => 'सोसाइटी की जानकारी और सोसाइटी बदलें';

  @override
  String get societyDetailsParking => 'सोसाइटी की जानकारी और पार्किंग नियम';

  @override
  String switchToSociety(String name) {
    return '$name पर जाएँ?';
  }

  @override
  String switchSocietyMessage(String role, String society) {
    return 'ऐप $society में आपका $role अकाउंट, फ़्लैट और पार्किंग दिखाएगा।';
  }

  @override
  String get switchSociety => 'सोसाइटी बदलें';

  @override
  String nowUsingSociety(String name) {
    return 'अब $name इस्तेमाल हो रही है।';
  }

  @override
  String get switchingNote =>
      'सोसाइटी बदलने पर ऐप उसी सोसाइटी में काम करेगा। हर सोसाइटी में आपकी पहुँच उसका ऑफ़िस तय करता है।';

  @override
  String get membershipActive => 'सक्रिय';

  @override
  String get membershipPending => 'मंज़ूरी का इंतज़ार';

  @override
  String get membershipInactive => 'निष्क्रिय';

  @override
  String get current => 'अभी वाली';

  @override
  String get managedFromAdmin => 'एडमिन डैशबोर्ड से संभाला जाता है';

  @override
  String get switchLabel => 'बदलें';

  @override
  String get mySociety => 'मेरी सोसाइटी';

  @override
  String get addressContacts => 'पता और संपर्क';

  @override
  String get yourAssignment => 'आपकी तैनाती';

  @override
  String get yourFlats => 'आपके फ़्लैट';

  @override
  String get yourFlat => 'आपका फ़्लैट';

  @override
  String get societyMemberships => 'सोसाइटी सदस्यताएँ';

  @override
  String get parkingRules => 'पार्किंग के नियम';

  @override
  String get openVehiclesParking => 'वाहन और पार्किंग खोलें';

  @override
  String get manageParkingVehicles => 'पार्किंग और वाहन संभालें';

  @override
  String get residentLabel => 'निवासी';

  @override
  String get activeMember => 'सक्रिय सदस्य';

  @override
  String get membershipPendingLabel => 'सदस्यता लंबित';

  @override
  String get address => 'पता';

  @override
  String get societyOffice => 'सोसाइटी ऑफ़िस';

  @override
  String get callSocietyOffice => 'सोसाइटी ऑफ़िस को फ़ोन करें';

  @override
  String get email => 'ईमेल';

  @override
  String get officeHours => 'ऑफ़िस का समय';

  @override
  String get societyCode => 'सोसाइटी कोड';

  @override
  String floorsCount(int count) {
    return '$count मंज़िल';
  }

  @override
  String wingsList(String list) {
    return 'विंग $list';
  }

  @override
  String flatValue(String label) {
    return 'फ़्लैट $label';
  }

  @override
  String get primary => 'मुख्य';

  @override
  String get tower => 'टावर';

  @override
  String get wing => 'विंग';

  @override
  String get floor => 'मंज़िल';

  @override
  String get flatNumber => 'फ़्लैट नंबर';

  @override
  String get typeAndSize => 'प्रकार और साइज़';

  @override
  String areaSqft(String value) {
    return '$value वर्ग फ़ुट';
  }

  @override
  String get noParkingRules => 'अभी कोई पार्किंग नियम नहीं।';

  @override
  String get visitorParkingOffered => 'विज़िटर पार्किंग उपलब्ध';

  @override
  String get noVisitorParking => 'विज़िटर पार्किंग नहीं';

  @override
  String get paidParkingOffered => 'पेड पार्किंग उपलब्ध';

  @override
  String get noPaidParking => 'पेड पार्किंग नहीं';

  @override
  String maxVehiclesPerFlat(int count) {
    return 'हर फ़्लैट में ज़्यादा से ज़्यादा $count वाहन';
  }

  @override
  String get parkingAreas => 'पार्किंग एरिया';

  @override
  String get configuredByOffice => 'सोसाइटी ऑफ़िस ने तय किए';

  @override
  String levelValue(String level) {
    return 'लेवल $level';
  }

  @override
  String get reserved => 'आरक्षित';

  @override
  String slotsCount(int count) {
    return '$count स्लॉट';
  }

  @override
  String get pkVehicleCar => 'कार';

  @override
  String get pkVehicleBike => 'बाइक';

  @override
  String get pkVehicleScooter => 'स्कूटर';

  @override
  String get pkVehicleOther => 'अन्य';

  @override
  String get pkRegNotSubmitted => 'जमा नहीं किया';

  @override
  String get pkRegPending => 'मंज़ूरी बाकी';

  @override
  String get pkRegApproved => 'मंज़ूर';

  @override
  String get pkRegRejected => 'मना किया';

  @override
  String get pkRegSuspended => 'निलंबित';

  @override
  String get pkUsageResident => 'निवासी';

  @override
  String get pkUsageVisitor => 'विज़िटर';

  @override
  String get pkUsagePaid => 'पेड';

  @override
  String get pkUsageSociety => 'सोसाइटी के वाहन';

  @override
  String get pkUsageStaff => 'मैनेजमेंट स्टाफ़';

  @override
  String get pkUsageService => 'सर्विस और रखरखाव';

  @override
  String get pkUsageEmergency => 'इमरजेंसी';

  @override
  String get pkUsageCommon => 'सबके लिए';

  @override
  String get pkUsageReserved => 'आरक्षित';

  @override
  String get pkCategoryResident => 'निवासी';

  @override
  String get pkCategoryVisitor => 'विज़िटर';

  @override
  String get pkCategoryPaid => 'पेड पार्किंग';

  @override
  String get pkCategorySociety => 'सोसाइटी का वाहन';

  @override
  String get pkCategoryStaff => 'स्टाफ़';

  @override
  String get pkCategoryService => 'सर्विस';

  @override
  String get pkCategoryEmergency => 'इमरजेंसी';

  @override
  String get pkAllocPermanent => 'स्थायी';

  @override
  String get pkAllocTemporary => 'अस्थायी';

  @override
  String get pkAllocVisitor => 'विज़िटर';

  @override
  String get pkAllocPaid => 'पेड';

  @override
  String get pkAllocSociety => 'सोसाइटी';

  @override
  String get pkAllocActive => 'सक्रिय';

  @override
  String get pkAllocPending => 'बाकी';

  @override
  String get pkAllocExpired => 'समय खत्म';

  @override
  String get pkAllocRevoked => 'रद्द किया गया';

  @override
  String get pkAllocSuspended => 'निलंबित';

  @override
  String get pkPermitResident => 'निवासी परमिट';

  @override
  String get pkPermitTemporary => 'अस्थायी परमिट';

  @override
  String get pkPermitVisitor => 'विज़िटर परमिट';

  @override
  String get pkPermitPaidMonthly => 'मासिक पेड परमिट';

  @override
  String get pkPermitSociety => 'सोसाइटी वाहन परमिट';

  @override
  String get pkPermitStaff => 'स्टाफ़ परमिट';

  @override
  String get pkPermitService => 'सर्विस परमिट';

  @override
  String get pkPermitEmergency => 'इमरजेंसी परमिट';

  @override
  String get pkPermitActive => 'सक्रिय';

  @override
  String get pkPermitPendingPayment => 'भुगतान बाकी';

  @override
  String get pkPermitExpired => 'समय खत्म';

  @override
  String get pkPermitRevoked => 'रद्द किया गया';

  @override
  String get pkPermitSuspended => 'निलंबित';

  @override
  String get pkRequestAdditionalSlot => 'एक और स्थायी स्लॉट';

  @override
  String get pkRequestTemporaryPermit => 'अस्थायी पार्किंग परमिट';

  @override
  String get pkRequestVisitorSlot => 'विज़िटर पार्किंग';

  @override
  String get pkRequestPaidPermit => 'मासिक पेड परमिट';

  @override
  String get pkRequestPending => 'बाकी';

  @override
  String get pkRequestApproved => 'मंज़ूर';

  @override
  String get pkRequestRejected => 'मना किया';

  @override
  String get pkRequestExpired => 'समय खत्म';

  @override
  String get pkRequestCancelled => 'रद्द';

  @override
  String get pkSessionInside => 'अंदर';

  @override
  String get pkSessionOverstay => 'तय समय से ज़्यादा';

  @override
  String get pkSessionExited => 'बाहर गए';

  @override
  String get pkSessionCancelled => 'रद्द';

  @override
  String get pkPayNoCharge => 'कोई शुल्क नहीं';

  @override
  String get pkPayPending => 'भुगतान बाकी';

  @override
  String get pkPayPaid => 'भुगतान हो गया';

  @override
  String get pkPayFailed => 'असफल';

  @override
  String get pkPayRefunded => 'वापस किया';

  @override
  String get pkPayWaived => 'माफ़ किया';

  @override
  String get pkMethodCash => 'नकद';

  @override
  String get pkMethodUpiAtGate => 'गेट पर UPI';

  @override
  String get pkMethodCardAtGate => 'गेट पर कार्ड';

  @override
  String get pkMethodUpi => 'UPI';

  @override
  String get pkMethodBankTransfer => 'बैंक ट्रांसफ़र';

  @override
  String get pkMethodOnline => 'ऑनलाइन';

  @override
  String get pkMethodWaiver => 'छूट';

  @override
  String get pkPerHour => 'प्रति घंटा';

  @override
  String get pkPerDay => 'प्रति दिन';

  @override
  String get pkPerMonth => 'प्रति महीना';

  @override
  String get pkDecisionAllowed => 'एंट्री की अनुमति';

  @override
  String get pkDecisionAlreadyInside => 'पहले से अंदर';

  @override
  String get pkDecisionNeedsApproval => 'निवासी की मंज़ूरी चाहिए';

  @override
  String get pkDecisionNotRegistered => 'रजिस्टर्ड नहीं';

  @override
  String get pkDecisionDenied => 'एंट्री की अनुमति नहीं';

  @override
  String get pkSlotFree => 'खाली';

  @override
  String get pkSlotOccupied => 'भरा';

  @override
  String get pkSlotReserved => 'आवंटित / बुक';

  @override
  String get pkSlotClosed => 'बंद';

  @override
  String get vehicleEntryTitle => 'वाहन एंट्री';

  @override
  String get confirmEntryQuestion => 'एंट्री पक्की करें?';

  @override
  String get startPaidParkingQuestion => 'पेड पार्किंग शुरू करें?';

  @override
  String confirmEnteringThrough(String vehicle, String gate) {
    return 'पक्का करें कि $vehicle अभी $gate से अंदर आ रहा है।';
  }

  @override
  String directToSlot(String slot) {
    return 'इसे स्लॉट $slot पर भेजें।';
  }

  @override
  String chargesCalculatedAtExit(String amount, String unit) {
    return '$amount $unit की दर से शुल्क निकास के समय सर्वर तय करेगा।';
  }

  @override
  String get recordEntry => 'एंट्री दर्ज करें';

  @override
  String get startPaidParking => 'पेड पार्किंग शुरू करें';

  @override
  String get vehicleNumber => 'वाहन नंबर';

  @override
  String get verifyVehicle => 'वाहन जाँचें';

  @override
  String get serverChecksNote =>
      'एंट्री से पहले सर्वर रजिस्ट्रेशन, परमिट, विज़िटर मंज़ूरी और पार्किंग की जगह जाँचता है।';

  @override
  String get verifyAgain => 'फिर से जाँचें';

  @override
  String get confirmEntry => 'एंट्री पक्की करें';

  @override
  String get openSessionRecordExit => 'सेशन खोलें · निकास दर्ज करें';

  @override
  String get openVisitorRequest => 'विज़िटर रिक्वेस्ट खोलें';

  @override
  String get registerVisitorForApproval =>
      'विज़िटर को मंज़ूरी के लिए दर्ज करें';

  @override
  String get doNotAllowEntry => 'एंट्री न दें';

  @override
  String get serverNotAuthorised =>
      'सर्वर ने इस वाहन को अनुमति नहीं दी। ड्राइवर बहस करे तो अपने सुपरवाइज़र से संपर्क करें।';

  @override
  String get paidParking => 'पेड पार्किंग';

  @override
  String get ratesBySociety => 'दरें सोसाइटी ने तय की हैं';

  @override
  String get estimateTwoHours => '2 घंटे का अनुमान';

  @override
  String get showEstimateTwoHours => '2 घंटे का अनुमान दिखाएँ';

  @override
  String get visitorLabel => 'विज़िटर';

  @override
  String get slot => 'स्लॉट';

  @override
  String get permit => 'परमिट';

  @override
  String get allowedUntil => 'कब तक अनुमति';

  @override
  String checkValidUntil(String time) {
    return 'यह जाँच $time तक मान्य है।';
  }

  @override
  String get entryRecordedTitle => 'एंट्री दर्ज हो गई';

  @override
  String atServerTime(String time) {
    return '$time पर (सर्वर का समय)';
  }

  @override
  String get assignedSlot => 'तय स्लॉट';

  @override
  String get anyFreeSlot => 'एरिया का कोई भी खाली स्लॉट';

  @override
  String get validParkingPeriod => 'पार्किंग की मान्य अवधि';

  @override
  String untilTime(String time) {
    return '$time तक';
  }

  @override
  String get type => 'प्रकार';

  @override
  String get visitorCheckInRecorded =>
      'इस एंट्री के साथ विज़िटर की चेक-इन भी दर्ज हो गई।';

  @override
  String chargesCollectedAtExit(String amount, String unit) {
    return 'शुल्क: $amount $unit, निकास पर लिया जाएगा।';
  }

  @override
  String get openSession => 'सेशन खोलें';

  @override
  String get vehiclesAndParking => 'वाहन और पार्किंग';

  @override
  String get searchVehicles => 'वाहन खोजें';

  @override
  String get vehicleActions => 'वाहन से जुड़े काम';

  @override
  String get vehiclesInside => 'अंदर वाहन';

  @override
  String get todaysEntries => 'आज की एंट्री';

  @override
  String get todaysExits => 'आज के निकास';

  @override
  String get visitorVehiclesExpected => 'आने वाले विज़िटर वाहन';

  @override
  String get slotsFree => 'खाली स्लॉट';

  @override
  String get pendingParkingRequests => 'बाकी पार्किंग रिक्वेस्ट';

  @override
  String get paidSessions => 'पेड सेशन';

  @override
  String get overstays => 'तय समय से ज़्यादा';

  @override
  String get parkingAvailability => 'पार्किंग की उपलब्धता';

  @override
  String get slotMap => 'स्लॉट मैप';

  @override
  String get recentVehicleMovements => 'हाल की वाहन आवाजाही';

  @override
  String get allSessions => 'सभी सेशन';

  @override
  String get noVehicleMovements => 'अभी कोई वाहन आवाजाही नहीं';

  @override
  String get verifyThenRecord => 'जाँचें, फिर एंट्री दर्ज करें';

  @override
  String get vehicleExit => 'वाहन निकास';

  @override
  String get chargesAndExit => 'शुल्क और निकास';

  @override
  String get searchVehicle => 'वाहन खोजें';

  @override
  String get searchVehicleSub => 'नंबर, फ़्लैट, स्लॉट, परमिट';

  @override
  String get societyVehicles => 'सोसाइटी के वाहन';

  @override
  String get societyVehiclesSub => 'सोसाइटी, स्टाफ़, सर्विस';

  @override
  String get offDutyParkingMessage =>
      'वाहन जाँचने या एंट्री-निकास दर्ज करने से पहले अपनी शिफ्ट शुरू करें।';

  @override
  String slotNumber(String number) {
    return 'स्लॉट $number';
  }

  @override
  String get searchHintVehicle => 'वाहन नंबर, जैसे MH12AB';

  @override
  String get searchHintFlat => 'फ़्लैट, जैसे A-1204';

  @override
  String get searchHintSlot => 'स्लॉट, जैसे B1-012';

  @override
  String get searchHintPermit => 'परमिट नंबर, जैसे GW-RES-0142';

  @override
  String get societyStaffVehicles => 'सोसाइटी और स्टाफ़ के वाहन';

  @override
  String get vehicleNo => 'वाहन नं.';

  @override
  String get all => 'सभी';

  @override
  String get findSocietyVehicle => 'सोसाइटी या स्टाफ़ का वाहन खोजें';

  @override
  String get societySearchHelp =>
      'नंबर या परमिट का हिस्सा लिखें (जैसे \"MH12S\" या \"GW-STF\")। सोसाइटी, स्टाफ़, सर्विस और इमरजेंसी वाहन अपने परमिट से अधिकृत होते हैं।';

  @override
  String get searchMinChars =>
      'कम से कम 2 अक्षर लिखें। सिर्फ़ वही जानकारी दिखेगी जो सुरक्षा के लिए ज़रूरी है।';

  @override
  String get noVehicleFound => 'कोई वाहन नहीं मिला';

  @override
  String get checkNumberOrVerify =>
      'नंबर जाँचें, या वाहन एंट्री में जाँचकर देखें कि सर्वर क्या कहता है।';

  @override
  String untilLower(String date) {
    return '$date तक';
  }

  @override
  String get openSessionExit => 'सेशन खोलें · निकास';

  @override
  String get verifyForEntry => 'एंट्री के लिए जाँचें';

  @override
  String get vehicleExitTitle => 'वाहन निकास';

  @override
  String get parkingSessions => 'पार्किंग सेशन';

  @override
  String get searchSessionsHint => 'नंबर, फ़्लैट, स्लॉट या विज़िटर खोजें';

  @override
  String get allTypes => 'सभी प्रकार';

  @override
  String get chargeableOnly => 'सिर्फ़ शुल्क वाले';

  @override
  String get noVehiclesHere => 'यहाँ कोई वाहन नहीं';

  @override
  String get noMatchingVehicles => 'ऐसा कोई वाहन नहीं';

  @override
  String get vehiclesAppearAfterEntry =>
      'एंट्री दर्ज होने के बाद वाहन यहाँ दिखेंगे।';

  @override
  String get tryAnotherFilter => 'कोई दूसरा फ़िल्टर आज़माएँ।';

  @override
  String get collectChargesExit => 'शुल्क लें · निकास';

  @override
  String vehicleNumberSemantics(String number) {
    return 'वाहन नंबर $number';
  }

  @override
  String get permissionRequired => 'अनुमति चाहिए';

  @override
  String get vehiclePermissionMessage =>
      'वाहन एंट्री और पार्किंग के लिए \"वाहन एंट्री\" की अनुमति चाहिए। अपने सुपरवाइज़र से इसे चालू करवाएँ।';

  @override
  String get feeEstimate => 'शुल्क का अनुमान';

  @override
  String get fromServer => 'सर्वर से';

  @override
  String get subtotal => 'उप-योग';

  @override
  String get tax => 'टैक्स';

  @override
  String get total => 'कुल';

  @override
  String quoteFootnote(String time) {
    return 'सोसाइटी सर्वर ने $time पर गणना की। अंतिम राशि सर्वर तय करेगा।';
  }

  @override
  String quoteFootnoteWithExpiry(String time, String until) {
    return 'सोसाइटी सर्वर ने $time पर गणना की, $until तक मान्य। अंतिम राशि सर्वर तय करेगा।';
  }

  @override
  String get pkKindPaid => 'पेड';

  @override
  String availabilityNone(String kind) {
    return 'इस समय $kind पार्किंग खाली नहीं';
  }

  @override
  String slotFreesAround(String time) {
    return 'लगभग $time तक एक स्लॉट खाली होगा।';
  }

  @override
  String get paidAlternative => 'इसके बदले पेड पार्किंग उपलब्ध है।';

  @override
  String get tryDifferentTime => 'कोई दूसरा समय चुनें।';

  @override
  String get twoWheeler => 'दोपहिया';

  @override
  String slotsFreeOf(int available, int total, String kind, String type) {
    return '$total में से $available $kind $type स्लॉट खाली';
  }

  @override
  String get parkingSession => 'पार्किंग सेशन';

  @override
  String get charges => 'शुल्क';

  @override
  String get parkingSlot => 'पार्किंग स्लॉट';

  @override
  String get notAssigned => 'तय नहीं';

  @override
  String get duration => 'कितनी देर';

  @override
  String get authorisedUntil => 'कब तक अनुमति';

  @override
  String get recordedBy => 'दर्ज करने वाले';

  @override
  String get noChargeForVehicle => 'इस वाहन का कोई शुल्क नहीं';

  @override
  String get rate => 'दर';

  @override
  String get dueNowEstimate => 'अभी देना है (सर्वर का अनुमान)';

  @override
  String get paidSoFar => 'अब तक भुगतान';

  @override
  String get paymentStatus => 'भुगतान की स्थिति';

  @override
  String get viewReceipt => 'रसीद देखें';

  @override
  String recordAmountReceivedQuestion(String amount) {
    return '$amount मिलना दर्ज करें?';
  }

  @override
  String confirmCollected(String amount, String method, String vehicle) {
    return 'पक्का करें कि आपने $vehicle के ड्राइवर से $method से $amount लिए हैं। रसीद सर्वर जारी करेगा।';
  }

  @override
  String get recordPayment => 'भुगतान दर्ज करें';

  @override
  String recordExitForQuestion(String vehicle) {
    return '$vehicle का निकास दर्ज करें?';
  }

  @override
  String get exitTimeByServer => 'निकास का समय सर्वर तय करेगा।';

  @override
  String visitorExitRecordedToo(String name) {
    return '$name (विज़िटर) का निकास भी दर्ज होगा।';
  }

  @override
  String slotBecomesFree(String number) {
    return 'स्लॉट $number खाली हो जाएगा।';
  }

  @override
  String exitRecordedAt(String time) {
    return '$time पर निकास दर्ज हुआ।';
  }

  @override
  String get exitPermissionMessage =>
      'वाहन का निकास दर्ज करने के लिए \"वाहन एंट्री\" की अनुमति चाहिए। अपने सुपरवाइज़र से कहें।';

  @override
  String get offDutyExitMessage =>
      'निकास या भुगतान दर्ज करने से पहले अपनी शिफ्ट शुरू करें।';

  @override
  String get paymentRecorded => 'भुगतान दर्ज हो गया';

  @override
  String get collectChargesBeforeExit => 'निकास से पहले शुल्क लें';

  @override
  String get outstandingCharges => 'सर्वर के अनुसार इस वाहन का शुल्क बाकी है।';

  @override
  String get getCurrentCharge => 'अभी का शुल्क देखें';

  @override
  String get chargeToCollect => 'लेने वाला शुल्क';

  @override
  String get collectedBy => 'किस तरह लिया';

  @override
  String get transactionReferenceOptional => 'ट्रांज़ैक्शन नंबर (वैकल्पिक)';

  @override
  String recordAmountPayment(String amount) {
    return '$amount का भुगतान दर्ज करें';
  }

  @override
  String get onlyRecordReceived =>
      'सिर्फ़ वही पैसा दर्ज करें जो आपको मिला है। ऐप अपने आप किसी भुगतान को पूरा नहीं मानता।';

  @override
  String get exitUnlocksAfterPayment =>
      'सर्वर पर भुगतान दर्ज होने के बाद ही निकास होगा।';

  @override
  String get receipt => 'रसीद';

  @override
  String get receiptPendingMessage =>
      'सुरक्षा डेस्क या सोसाइटी ऑफ़िस में भुगतान दर्ज होने पर रसीद जारी होगी।';

  @override
  String get noReceiptIssued => 'इस भुगतान की कोई रसीद जारी नहीं हुई।';

  @override
  String get amount => 'राशि';

  @override
  String get paymentMethod => 'भुगतान का तरीका';

  @override
  String get paymentDate => 'भुगतान की तारीख़';

  @override
  String get parkingReceipt => 'पार्किंग रसीद';

  @override
  String get receiptNumber => 'रसीद नंबर';

  @override
  String issuedAt(String time) {
    return '$time पर जारी';
  }

  @override
  String issuedAtBy(String time, String name) {
    return '$time पर $name ने जारी की';
  }

  @override
  String receivedFrom(String name) {
    return '$name से मिला';
  }

  @override
  String get totalPaid => 'कुल भुगतान';

  @override
  String get receiptKeepNote =>
      'सोसाइटी सर्वर ने जारी की। यह रसीद अपने रिकॉर्ड के लिए रखें।';
}
