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
}
