// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Nepali (`ne`).
class AppLocalizationsNe extends AppLocalizations {
  AppLocalizationsNe([String locale = 'ne']) : super(locale);

  @override
  String get tryAgain => 'फेरि प्रयास गर्नुहोस्';

  @override
  String get errorCantReachServer => 'सर्भरसँग सम्पर्क हुन सकेन।';

  @override
  String get errorTimedOut => 'समय सकियो।';

  @override
  String get errorCheckInternet => 'आफ्नो इन्टरनेट जडान जाँच्नुहोस्।';

  @override
  String get errorPleaseTryAgain => 'फेरि प्रयास गर्नुहोस्।';

  @override
  String get errorSessionEnded =>
      'तपाईंको सेसन समाप्त भयो। फेरि साइन इन गर्नुहोस्।';

  @override
  String get errorUnexpectedResponse => 'सर्भरबाट अनपेक्षित जवाफ आयो।';

  @override
  String get errorGeneric => 'केही गडबड भयो। फेरि प्रयास गर्नुहोस्।';

  @override
  String get errorUnreadableResponse => 'सर्भरको जवाफ पढ्न सकिएन।';

  @override
  String get errorVerifySchool => 'संस्था पुष्टि गर्न सकिएन।';

  @override
  String get errorEnterSchoolCodeFirst => 'पहिले विद्यालयको कोड राख्नुहोस्।';

  @override
  String get errorSignInFailed => 'साइन इन हुन सकेन। फेरि प्रयास गर्नुहोस्।';

  @override
  String get splashCredit => 'Software Shark Tech · नेपालमा निर्मित';

  @override
  String get getStarted => 'सुरु गर्नुहोस्';

  @override
  String get signIn => 'साइन इन';

  @override
  String get schoolCode => 'विद्यालयको कोड';

  @override
  String get enterSchoolCode => 'विद्यालयको कोड राख्नुहोस्।';

  @override
  String get continueButton => 'अगाडि बढ्नुहोस्';

  @override
  String get email => 'इमेल';

  @override
  String get password => 'पासवर्ड';

  @override
  String get verificationCode => 'प्रमाणीकरण कोड';

  @override
  String get enterVerificationCode => 'प्रमाणीकरण कोड राख्नुहोस्।';

  @override
  String get emailCodeHint =>
      'हामीले ६ अङ्कको कोड इमेल गरेका छौँ। यो १० मिनेटसम्म चल्छ।';

  @override
  String get authenticatorCodeHint =>
      'अथेन्टिकेटर एपको कोड वा रिकभरी कोड राख्नुहोस्।';

  @override
  String get verifyAndSignIn => 'प्रमाणित गरी साइन इन गर्नुहोस्';

  @override
  String get useAnotherAccount => 'अर्को खाता प्रयोग गर्नुहोस्';

  @override
  String get resendCode => 'कोड फेरि पठाउनुहोस्';

  @override
  String get forgotPasswordQuestion => 'पासवर्ड बिर्सनुभयो?';

  @override
  String get forgotPassword => 'पासवर्ड बिर्सनुभयो';

  @override
  String get forgotPasswordIntro =>
      'आफ्नो इमेल राख्नुहोस्, नयाँ पासवर्ड राख्ने लिङ्क हामी पठाउँछौँ।';

  @override
  String get enterEmail => 'इमेल राख्नुहोस्।';

  @override
  String get sendResetLink => 'रिसेट लिङ्क पठाउनुहोस्';

  @override
  String get checkYourEmail => 'आफ्नो इमेल हेर्नुहोस्';

  @override
  String resetLinkSent(String email) {
    return '$email को तपाईंको विद्यालयमा खाता छ भने रिसेट लिङ्क आउँदैछ। त्यो खोलेर नयाँ पासवर्ड राख्नुहोस्, अनि यहाँ फर्केर साइन इन गर्नुहोस्।';
  }

  @override
  String get backToSignIn => 'साइन इनमा फर्कनुहोस्';

  @override
  String get home => 'होम';

  @override
  String get fees => 'शुल्क';

  @override
  String get notifications => 'नोटिफिकेसन';

  @override
  String get studentRecordMissing =>
      'तपाईंको विद्यार्थी विवरण अझै राखिएको छैन। विद्यालयको कार्यालयमा सम्पर्क गर्नुहोस्।';

  @override
  String get noChildrenLinkedHelp =>
      'तपाईंको खातामा अझै कुनै बच्चा जोडिएको छैन। अभिभावकका रूपमा जोड्न विद्यालयको कार्यालयमा सम्पर्क गर्नुहोस्।';

  @override
  String get noChildrenLinked => 'तपाईंको खातामा अझै कुनै बच्चा जोडिएको छैन।';

  @override
  String get allChildren => 'सबै बालबालिका';

  @override
  String childrenCount(String count) {
    return '$count बालबालिका';
  }

  @override
  String get loadDetailsFailed => 'तपाईंको विवरण खोल्न सकिएन।';

  @override
  String get loadChildrenFailed => 'बालबालिकाको विवरण खोल्न सकिएन।';

  @override
  String get loadClassFailed => 'तपाईंको कक्षा खोल्न सकिएन।';

  @override
  String get attendance => 'हाजिरी';

  @override
  String get homework => 'गृहकार्य';

  @override
  String get results => 'नतिजा';

  @override
  String get timetable => 'समय तालिका';

  @override
  String get notices => 'सूचना';

  @override
  String get leave => 'बिदा';

  @override
  String get calendar => 'पात्रो';

  @override
  String get switchChild => 'बच्चा बदल्नुहोस्';

  @override
  String get myClass => 'मेरो कक्षा';

  @override
  String get children => 'बालबालिका';

  @override
  String get settings => 'सेटिङ';

  @override
  String get language => 'भाषा';

  @override
  String get dateFormat => 'मिति ढाँचा';

  @override
  String get dateFormatBs => 'विक्रम संवत् (ई.सं. सहित)';

  @override
  String get dateFormatAd => 'ई.सं. मात्र';

  @override
  String get signOut => 'साइन आउट';

  @override
  String get loadAttendanceFailed => 'हाजिरी खोल्न सकिएन।';

  @override
  String get present => 'उपस्थित';

  @override
  String get absent => 'अनुपस्थित';

  @override
  String get lateLabel => 'ढिलो';

  @override
  String presentOfDays(String present, String total) {
    return '$total मध्ये $present दिन';
  }

  @override
  String lateCount(String count) {
    return '$count ढिलो';
  }

  @override
  String get noAttendance => 'यो महिना हाजिरी राखिएको छैन।';

  @override
  String get filterChecked => 'जाँचिएको';

  @override
  String get filterAll => 'सबै';

  @override
  String get loadHomeworkFailed => 'गृहकार्य खोल्न सकिएन।';

  @override
  String dueOn(String date) {
    return '$date सम्म';
  }

  @override
  String get teacherFeedback => 'शिक्षकको प्रतिक्रिया';

  @override
  String grade(String grade) {
    return 'ग्रेड: $grade';
  }

  @override
  String get noteToTeacher => 'शिक्षकलाई टिप्पणी';

  @override
  String get loadResultsFailed => 'नतिजा खोल्न सकिएन।';

  @override
  String get noResults => 'अझै कुनै नतिजा प्रकाशित भएको छैन।';

  @override
  String gpa(String gpa) {
    return 'जीपीए $gpa';
  }

  @override
  String get rank => 'स्थान';

  @override
  String get percent => 'प्रतिशत';

  @override
  String get loadTimetableFailed => 'समय तालिका खोल्न सकिएन।';

  @override
  String get noTimetable => 'समय तालिका अझै राखिएको छैन।';

  @override
  String noClassesOn(String day) {
    return '$day कक्षा छैन।';
  }

  @override
  String get breakLabel => 'विश्राम';

  @override
  String breakTime(String start, String end) {
    return 'विश्राम · $start – $end';
  }

  @override
  String substitute(String name) {
    return '$name (सट्टा शिक्षक)';
  }

  @override
  String get sunday => 'आइतबार';

  @override
  String get monday => 'सोमबार';

  @override
  String get tuesday => 'मङ्गलबार';

  @override
  String get wednesday => 'बुधबार';

  @override
  String get thursday => 'बिहीबार';

  @override
  String get friday => 'शुक्रबार';

  @override
  String get saturday => 'शनिबार';

  @override
  String get requestLeave => 'बिदा माग्नुहोस्';

  @override
  String get forWhichChild => 'कुन बच्चाका लागि?';

  @override
  String get chooseChildForLeave => 'यो बिदा कुन बच्चाका लागि हो, छान्नुहोस्।';

  @override
  String get from => 'देखि';

  @override
  String get to => 'सम्म';

  @override
  String get reason => 'कारण';

  @override
  String get reasonSick => 'बिरामी';

  @override
  String get reasonFamily => 'पारिवारिक';

  @override
  String get reasonFestival => 'चाडपर्व';

  @override
  String get reasonOther => 'अन्य';

  @override
  String get note => 'टिप्पणी';

  @override
  String get leaveNoteHint => 'जस्तै: परिवारको बिहेका लागि पोखरा जाँदै।';

  @override
  String get sendRequest => 'अनुरोध पठाउनुहोस्';

  @override
  String get leaveSent => 'बिदाको अनुरोध पठाइयो।';

  @override
  String get leaveSendFailed => 'अनुरोध पठाउन सकिएन।';

  @override
  String get earlierRequests => 'अघिल्ला अनुरोध';

  @override
  String get noEarlierRequests => 'अघिल्ला अनुरोध छैनन्।';

  @override
  String get loadEarlierRequestsFailed => 'अघिल्ला अनुरोध खोल्न सकिएन।';

  @override
  String get statusApproved => 'स्वीकृत';

  @override
  String get statusRejected => 'अस्वीकृत';

  @override
  String get statusPending => 'विचाराधीन';

  @override
  String get upcomingEvents => 'आगामी कार्यक्रम';

  @override
  String get seeAll => 'सबै हेर्नुहोस्';

  @override
  String get today => 'आज';

  @override
  String get allDay => 'दिनभर';

  @override
  String get noEventsThisMonth => 'यो महिना कुनै कार्यक्रम छैन।';

  @override
  String get noEventsThisDay => 'यो दिन कुनै कार्यक्रम छैन।';

  @override
  String get loadEventsFailed => 'कार्यक्रम खोल्न सकिएन।';

  @override
  String get showWholeMonth => 'पूरै महिना हेर्नुहोस्';

  @override
  String get markAllRead => 'सबै पढिसकेको चिन्ह लगाउनुहोस्';

  @override
  String get noNotifications => 'अझै कुनै नोटिफिकेसन आएको छैन।';

  @override
  String get noNotices => 'अझै कुनै सूचना प्रकाशित भएको छैन।';

  @override
  String get loadNotificationsFailed => 'नोटिफिकेसन खोल्न सकिएन।';

  @override
  String get loadOlder => 'पुराना हेर्नुहोस्';

  @override
  String get couldNotMarkRead => 'पढिसकेको चिन्ह लगाउन सकिएन।';

  @override
  String get totalDue => 'कुल बाँकी';

  @override
  String get totalInvoiced => 'बिल गरिएको';

  @override
  String get totalPaid => 'तिरेको';

  @override
  String get advanceBalance => 'अग्रिम मौज्दात';

  @override
  String get nothingDue => 'कुनै रकम बाँकी छैन। धन्यवाद!';

  @override
  String get duesIncomplete =>
      'केही बाँकी रकम खोल्न सकिएन, त्यसैले यो जम्मा कम देखिएको हुन सक्छ। फेरि प्रयास गर्न तल तान्नुहोस्।';

  @override
  String get previousDue => 'अघिल्लो बाँकी';

  @override
  String get invoices => 'बिलहरू';

  @override
  String get invoice => 'बिल';

  @override
  String get noInvoices => 'अझै कुनै बिल छैन।';

  @override
  String get loadFeesFailed => 'शुल्क विवरण खोल्न सकिएन।';

  @override
  String issuedOn(String date) {
    return 'जारी मिति $date';
  }

  @override
  String payBy(String date) {
    return '$date भित्र तिर्नुहोस्';
  }

  @override
  String amountDue(String amount) {
    return 'बाँकी $amount';
  }

  @override
  String get invoiceTotal => 'जम्मा';

  @override
  String get discount => 'छुट';

  @override
  String get balanceDue => 'तिर्न बाँकी';

  @override
  String get payments => 'भुक्तानी';

  @override
  String get noPayments => 'यो बिलमा अझै कुनै भुक्तानी भएको छैन।';

  @override
  String get loadPaymentsFailed => 'भुक्तानी विवरण खोल्न सकिएन।';

  @override
  String receiptNumber(String number) {
    return 'रसिद $number';
  }

  @override
  String get openFromFees => 'यो शुल्क पृष्ठबाट खोल्नुहोस्।';

  @override
  String get statusUnpaid => 'नतिरेको';

  @override
  String get statusPartial => 'आंशिक तिरेको';

  @override
  String get statusPaid => 'तिरिसकेको';

  @override
  String get statusOverdue => 'म्याद नाघेको';

  @override
  String get statusCancelled => 'रद्द';

  @override
  String get exams => 'परीक्षा';

  @override
  String get noExams => 'अझै कुनै परीक्षा छैन।';

  @override
  String get loadExamsFailed => 'परीक्षा विवरण खोल्न सकिएन।';

  @override
  String get examUpcoming => 'आउँदै';

  @override
  String get examOngoing => 'भइरहेको';

  @override
  String get examFinished => 'सकियो';

  @override
  String get noExamSchedule => 'परीक्षा तालिका अझै तयार भएको छैन।';

  @override
  String get dateNotSet => 'मिति तय भएको छैन';

  @override
  String examRoom(String venue) {
    return 'कोठा: $venue';
  }

  @override
  String get reportCard => 'प्रगति विवरण';

  @override
  String get viewReportCard => 'प्रगति विवरण हेर्नुहोस्';

  @override
  String get loadReportCardFailed => 'प्रगति विवरण खोल्न सकिएन।';

  @override
  String get reportCardUnavailable =>
      'यो परीक्षाको पूरा प्रगति विवरण उपलब्ध छैन। हालको कक्षाको नतिजा प्रकाशित भएपछि मात्र देखिन्छ।';

  @override
  String get subjectMarks => 'विषयहरू';

  @override
  String theoryMarks(String marks) {
    return 'सैद्धान्तिक $marks';
  }

  @override
  String practicalMarks(String marks) {
    return 'प्रयोगात्मक $marks';
  }

  @override
  String passMarks(String marks) {
    return 'उत्तीर्णाङ्क $marks';
  }

  @override
  String get resultLabel => 'नतिजा';

  @override
  String get resultPass => 'उत्तीर्ण';

  @override
  String get resultFail => 'अनुत्तीर्ण';

  @override
  String get gradeLabel => 'ग्रेड';

  @override
  String get gpaLabel => 'जीपीए';

  @override
  String get divisionLabel => 'श्रेणी';

  @override
  String rankOf(String rank, String total) {
    return '$total मध्ये $rank';
  }

  @override
  String get howFinalIsMade => 'अन्तिम नतिजा कसरी बन्यो';

  @override
  String get thisExam => 'यो परीक्षा';

  @override
  String weight(String percent) {
    return 'भार $percent';
  }

  @override
  String get welcomeTitle => 'हरेक बच्चा, हरेक विद्यालय दिन, एकै ठाउँमा';

  @override
  String get welcomeBody =>
      'पूरै परिवारका लागि हाजिरी, गृहकार्य, नतिजा र शुल्क।';

  @override
  String get chooseLanguage => 'भाषा छान्नुहोस्';

  @override
  String get schoolPicture => 'बिहान विद्यालय जाँदै गरेका तीन बालबालिका';

  @override
  String stepOf(String step, String total) {
    return '$total मध्ये चरण $step';
  }

  @override
  String get roleTitle => 'यो फोन कसले चलाउनुहुन्छ?';

  @override
  String get roleParent => 'म अभिभावक हुँ';

  @override
  String get roleParentBody =>
      'आफ्ना सबै बालबालिकाको नतिजा, गृहकार्य र शुल्क एकै ठाउँमा हेर्नुहोस्।';

  @override
  String get roleStudent => 'म विद्यार्थी हुँ';

  @override
  String get roleStudentBody =>
      'आफ्नो गृहकार्य, समय तालिका र नतिजा हेर्नुहोस्।';

  @override
  String get signInAsParent => 'अभिभावकका रूपमा साइन इन';

  @override
  String get signInAsStudent => 'विद्यार्थीका रूपमा साइन इन';

  @override
  String get signInParentHint =>
      'विद्यालयमा दिएको आफ्नो इमेल प्रयोग गर्नुहोस्।';

  @override
  String get signInStudentHint =>
      'विद्यालयले दिएको इमेल वा युजरनेम प्रयोग गर्नुहोस्।';

  @override
  String get emailOrUsername => 'इमेल वा युजरनेम';

  @override
  String get enterLoginAndPassword => 'इमेल वा युजरनेम र पासवर्ड राख्नुहोस्।';

  @override
  String get showPassword => 'पासवर्ड देखाउनुहोस्';

  @override
  String get hidePassword => 'पासवर्ड लुकाउनुहोस्';

  @override
  String get codeTitle => '६ अङ्कको कोड राख्नुहोस्';

  @override
  String get codeLabel => 'कोड';

  @override
  String get yourChildren => 'तपाईंका बालबालिका';

  @override
  String get foundOneChild => 'तपाईंको बच्चा भेटियो';

  @override
  String foundChildren(String count) {
    return '$count जना बालबालिका भेटिए';
  }

  @override
  String get foundChildrenBody =>
      'विद्यालयले उहाँहरूलाई तपाईंको खातामा जोडेको छ।';

  @override
  String get yesMyChild => 'हो, मेरै बच्चा हो';

  @override
  String get yesMyChildren => 'हो, यी मेरै बालबालिका हुन्';

  @override
  String get somethingWrong => 'केही मिलेन';

  @override
  String get somethingWrongBody =>
      'कुनै बच्चा छुटेको छ वा यहाँ हुनुपर्ने होइन भने विद्यालयको कार्यालयलाई सच्याउन भन्नुहोस्। त्यतिन्जेल एप चलाइरहन सक्नुहुन्छ।';

  @override
  String get ok => 'ठीक छ';

  @override
  String get alerts => 'सूचना सङ्केत';

  @override
  String get alertsTitle => 'तपाईंलाई के-के जानकारी दिऔँ?';

  @override
  String get alertsBody => 'अहिले यी सबै खुला छन्।';

  @override
  String get alertHomeworkBody => 'नयाँ गृहकार्य र बुझाउने मिति';

  @override
  String get alertResultsBody => 'प्रगति विवरण प्रकाशित हुँदा';

  @override
  String get alertFeesBody => 'नयाँ बिल र भुक्तानीको रसिद';

  @override
  String get alertsComingSoon =>
      'छुट्टाछुट्टै बन्द गर्ने सुविधा चाँडै आउँदैछ। अहिलेलाई सबै खुला रहन्छन्।';

  @override
  String get openTheApp => 'एप खोल्नुहोस्';

  @override
  String welcomeName(String name) {
    return 'स्वागत छ, $name';
  }

  @override
  String get academics => 'पढाइ';

  @override
  String get academicsAttendance => 'उपस्थित, ढिलो र अनुपस्थित दिन';

  @override
  String get academicsHomework => 'गर्न बाँकी र बुझाएको काम';

  @override
  String get academicsResults => 'अङ्क, ग्रेड र प्रगति विवरण';

  @override
  String get academicsExams => 'परीक्षाको मिति र कोठा';

  @override
  String get academicsTimetable => 'हरेक दिनका कक्षा';

  @override
  String get academicsLeave => 'बिदा माग्नुहोस् र जवाफ हेर्नुहोस्';

  @override
  String get profile => 'प्रोफाइल';

  @override
  String get filterPersonal => 'व्यक्तिगत';

  @override
  String get noPersonal => 'अझै कुनै व्यक्तिगत नोटिफिकेसन आएको छैन।';

  @override
  String get previousMonth => 'अघिल्लो महिना';

  @override
  String get nextMonth => 'अर्को महिना';

  @override
  String absentCount(String count) {
    return '$count अनुपस्थित';
  }

  @override
  String get lateCounts => 'ढिलो आएका दिन पनि उपस्थितमा गनिन्छन्।';

  @override
  String get remarks => 'कैफियत';

  @override
  String get openOnWebsite => 'यो फाइल विद्यालयको वेबसाइटबाट खोल्नुहोस्।';

  @override
  String get loadFileFailed => 'यो फाइल खोल्न सकिएन।';

  @override
  String get appLock => 'फिङ्गरप्रिन्ट वा अनुहारले खोल्ने';

  @override
  String get appLockBody => 'एप खोल्दा सोधिन्छ। फोनको आफ्नै पिन पनि चल्छ।';

  @override
  String get appLockReason => 'एप खोल्न तपाईं नै हो भनी पुष्टि गर्नुहोस्';

  @override
  String get appLockFailed => 'पुष्टि भएन, त्यसैले केही बदलिएन।';

  @override
  String get appLocked => 'एप लक छ।';

  @override
  String get unlock => 'खोल्नुहोस्';

  @override
  String get dueToday => 'आज बुझाउने';

  @override
  String get dueTomorrow => 'भोलि बुझाउने';

  @override
  String wasDue(String date) {
    return 'ढिलो भयो, $date मा बुझाउनुपर्थ्यो';
  }

  @override
  String get toDo => 'गर्न बाँकी';

  @override
  String get handedIn => 'बुझाएको';

  @override
  String get noHomeworkToDo => 'गर्न बाँकी गृहकार्य छैन।';

  @override
  String get noHomeworkHandedIn => 'अझै केही बुझाएको छैन।';

  @override
  String get waitingToBeChecked => 'जाँच्न बाँकी';

  @override
  String goToPage(String page) {
    return '$page हेर्नुहोस्';
  }

  @override
  String get homeworkGone => 'यो गृहकार्य अब सूचीमा छैन।';

  @override
  String get fromTheTeacher => 'शिक्षकबाट';

  @override
  String handedInOn(String date) {
    return '$date मा बुझाएको';
  }

  @override
  String get handedInWork => 'बुझाएको काम';

  @override
  String get handIn => 'बुझाउनुहोस्';

  @override
  String get handInFromStudentAccount =>
      'काम विद्यार्थीको आफ्नै खाताबाट बुझाइन्छ।';

  @override
  String get photoTooBig =>
      'एउटा फोटो धेरै ठूलो भएकाले राखिएन। सीमा ५ एमबी हो।';

  @override
  String tooManyPhotos(String count) {
    return '$count वटा फोटो मात्र राख्न सकिन्छ।';
  }

  @override
  String get photosNotAllowed =>
      'क्यामेरा वा फोटो खोल्न सकिएन। फोनको सेटिङमा अनुमति दिनुहोस्।';

  @override
  String get handInEmpty =>
      'आफ्नो कामको फोटो राख्नुहोस् वा टिप्पणी लेख्नुहोस्।';

  @override
  String get handInQuestion => 'यो गृहकार्य बुझाउने?';

  @override
  String get handInOnce => 'एक पटक मात्र बुझाउन सकिन्छ। त्यसपछि बदल्न मिल्दैन।';

  @override
  String get cancel => 'रद्द गर्नुहोस्';

  @override
  String get handInSent => 'गृहकार्य बुझाइयो।';

  @override
  String get takePhoto => 'फोटो खिच्नुहोस्';

  @override
  String get choosePhotos => 'फोटो छान्नुहोस्';

  @override
  String get removePhoto => 'फोटो हटाउनुहोस्';

  @override
  String get earlierExams => 'अघिल्ला परीक्षा';

  @override
  String marksOf(String marks, String total) {
    return '$total मध्ये $marks';
  }

  @override
  String get perChild => 'हरेक बच्चाको';

  @override
  String get noFeesDue => 'बाँकी छैन';

  @override
  String get eventsThisMonth => 'यो महिनाका कार्यक्रम';

  @override
  String get compare => 'तुलना';

  @override
  String get compareChildren => 'बालबालिकाको तुलना';

  @override
  String get compareChildrenBody => 'हाजिरी, नतिजा र गृहकार्य सँगसँगै';

  @override
  String get compareResultsNote => 'हरेकको पछिल्लो परीक्षा';

  @override
  String get compareHomeworkNote => 'बुझाएको काम';

  @override
  String get noHomeworkGiven => 'अझै गृहकार्य दिइएको छैन।';

  @override
  String get needsAttention => 'ध्यान दिनुपर्ने';

  @override
  String get nothingNeedsAttention => 'अहिले ध्यान दिनुपर्ने केही छैन।';

  @override
  String get someNotLoaded =>
      'केही विवरण खोल्न सकिएन। फेरि प्रयास गर्न तल तान्नुहोस्।';

  @override
  String get absentToday => 'आज अनुपस्थित';

  @override
  String homeworkLate(String count) {
    return '$count गृहकार्य ढिलो';
  }

  @override
  String homeworkSoon(String count) {
    return 'भोलिसम्म बुझाउने $count गृहकार्य';
  }

  @override
  String feesDueAmount(String amount) {
    return 'तिर्न बाँकी शुल्क: $amount';
  }

  @override
  String get homeworkToDo => 'बाँकी गृहकार्य';

  @override
  String get feesDue => 'बाँकी शुल्क';

  @override
  String get quickAccess => 'छिटो पहुँच';

  @override
  String get todaysClasses => 'आजका कक्षा';

  @override
  String get classNow => 'अहिलेको कक्षा';

  @override
  String get nextClass => 'अर्को कक्षा';

  @override
  String get noMoreClasses => 'आज अब कक्षा छैन';

  @override
  String get allDone => 'सबै सकियो';

  @override
  String countToDo(String count) {
    return '$count बाँकी';
  }

  @override
  String get nextExam => 'अर्को परीक्षा';

  @override
  String get examsGoingOn => 'परीक्षा चलिरहेको';

  @override
  String get look => 'उज्यालो वा अँध्यारो';

  @override
  String get lookSameAsPhone => 'फोनजस्तै';

  @override
  String get lookLight => 'उज्यालो';

  @override
  String get lookDark => 'अँध्यारो';

  @override
  String pageOf(String page, String total) {
    return '$total मध्ये पृष्ठ $page';
  }

  @override
  String get pdfUnreadable =>
      'यो पीडीएफ यहाँ खोल्न सकिएन। फाइल बिग्रेको वा पासवर्ड चाहिने हुन सक्छ।';

  @override
  String get addChild => 'बच्चा थप्नुहोस्';

  @override
  String get addChildBody =>
      'बच्चाले साइन इन गर्ने युजरनेम लेख्नुहोस्। विद्यालयले जाँचेपछि बच्चा तपाईंको खातामा थपिन्छ।';

  @override
  String get childUsername => 'बच्चाको युजरनेम';

  @override
  String get enterChildUsername => 'बच्चाको युजरनेम लेख्नुहोस्।';

  @override
  String get yourRelation => 'बच्चासँगको नाता';

  @override
  String get relationFather => 'बुबा';

  @override
  String get relationMother => 'आमा';

  @override
  String get relationGuardian => 'अभिभावक';

  @override
  String get sendToSchool => 'विद्यालयलाई पठाउनुहोस्';

  @override
  String get childRequestSent =>
      'पठाइयो। विद्यालयले जवाफ दिएपछि नोटिफिकेसन आउँछ।';

  @override
  String get cancelRequest => 'अनुरोध रद्द गर्नुहोस्';

  @override
  String get schoolBus => 'विद्यालय बस';

  @override
  String get schoolBusBody => 'बस अहिले कहाँ छ';

  @override
  String get notOnBus => 'बस रुटमा छैन';

  @override
  String get notOnBusHelp =>
      'विद्यालयले यो विद्यार्थीलाई बस रुटमा राखेको छैन। यो मिलेन भने विद्यालयको कार्यालयमा सोध्नुहोस्।';

  @override
  String get loadBusFailed => 'बसको विवरण खोल्न सकिएन।';

  @override
  String get busRoute => 'रुट';

  @override
  String get busStop => 'बस स्टप';

  @override
  String get busDriver => 'चालक';

  @override
  String get noBusOnRoute => 'यो रुटमा अझै बस तोकिएको छैन।';

  @override
  String get busTrackingDown =>
      'अहिले बसको स्थान थाहा पाउन सकिएन। केही बेरमा आफैँ फेरि खोजिनेछ।';

  @override
  String get busNoTracker => 'यो बसको स्थान उपलब्ध छैन';

  @override
  String get busNoLocation => 'अझै स्थान आएको छैन';

  @override
  String busMoving(String speed) {
    return 'चलिरहेको, $speed किमि/घण्टा';
  }

  @override
  String get busStopped => 'रोकिएको';

  @override
  String metres(String count) {
    return '$count मिटर';
  }

  @override
  String kilometres(String count) {
    return '$count किमि';
  }

  @override
  String distanceFrom(String distance, String place) {
    return '$place बाट करिब $distance';
  }

  @override
  String get straightLine => 'सिधा दूरी। बाटो यसभन्दा लामो हुन्छ।';

  @override
  String get showBus => 'बस देखाउनुहोस्';

  @override
  String get showMe => 'म कहाँ छु देखाउनुहोस्';

  @override
  String get youAreHere => 'तपाईं यहाँ हुनुहुन्छ';

  @override
  String get locationOff => 'यो फोनको लोकेसन बन्द छ।';

  @override
  String get locationRefused =>
      'तपाईं कहाँ हुनुहुन्छ देखाउन एपलाई अनुमति चाहिन्छ।';

  @override
  String get locationBlocked =>
      'एपलाई तपाईंको लोकेसन हेर्ने अनुमति छैन। सेटिङबाट अनुमति दिन सकिन्छ।';

  @override
  String get locationNotFound =>
      'तपाईं कहाँ हुनुहुन्छ पत्ता लगाउन सकिएन। फेरि प्रयास गर्नुहोस्।';

  @override
  String get childrenHint =>
      'हरेक पेजमा एउटै बच्चाको विवरण हेर्न नाममा थिच्नुहोस्।';

  @override
  String get showingNow => 'अहिले देखाइँदै';

  @override
  String get nowShowingAll => 'अब सबै बालबालिका देखाइँदै छ';

  @override
  String nowShowing(String name) {
    return 'अब $name को विवरण देखाइँदै छ';
  }

  @override
  String appVersion(String number) {
    return 'संस्करण $number';
  }

  @override
  String get calendarBs => 'नेपाली (वि.सं.)';

  @override
  String get calendarAd => 'अंग्रेजी (ई.सं.)';

  @override
  String get signOutQuestion => 'साइन आउट गर्ने?';

  @override
  String get signOutBody => 'फेरि साइन इन गर्न पासवर्ड चाहिन्छ।';

  @override
  String get wasSignedOut =>
      'तपाईं साइन आउट हुनुभएको छ। पासवर्ड परिवर्तन भएपछि वा लामो समय एप नचलाउँदा यस्तो हुन सक्छ। कृपया फेरि साइन इन गर्नुहोस्।';

  @override
  String get staffAppNote => 'LamaERP प्रयोग गर्ने विद्यालयका लागि';

  @override
  String get staffWelcomeTitle => 'घण्टी बज्नुअघि नै कक्षा तयार';

  @override
  String get staffWelcomeBody =>
      'शिक्षक र कर्मचारीका लागि हाजिरी र गृहकार्य, इन्टरनेट नभए पनि।';

  @override
  String get classroomPicture =>
      'कक्षाकोठामा एक जना शिक्षक र तीन जना बालबालिका';

  @override
  String get staffOnly =>
      'यो एप शिक्षक र कर्मचारीका लागि हो। अभिभावक र विद्यार्थीले आफ्नै विद्यालयको एप प्रयोग गर्नुहोस्।';

  @override
  String get staffSignInHint =>
      'शिक्षक र कर्मचारीका लागि। विद्यालयले दिएको इमेल वा प्रयोगकर्ता नाम प्रयोग गर्नुहोस्।';

  @override
  String get changeSchool => 'बदल्नुहोस्';

  @override
  String get findYourSchool => 'आफ्नो विद्यालय खोज्नुहोस्';

  @override
  String get schoolCodeHelp =>
      'विद्यालयको कोड लेख्नुहोस्। यो कोड विद्यालयको कार्यालयबाट पाइन्छ।';

  @override
  String get schoolCodeOnce => 'यो फोनमा यो एक पटक मात्र गर्नुपर्छ।';

  @override
  String get findSchool => 'विद्यालय खोज्नुहोस्';

  @override
  String get isThisYourSchool => 'के यो तपाईंको विद्यालय हो?';

  @override
  String get yesContinue => 'हो, अगाडि बढ्नुहोस्';

  @override
  String get noChangeCode => 'होइन, कोड बदल्नुहोस्';

  @override
  String get classes => 'कक्षा';

  @override
  String get myClasses => 'मेरा कक्षा';

  @override
  String get myTimetable => 'मेरो समय तालिका';

  @override
  String get youAreClassTeacher => 'तपाईं यस कक्षाको कक्षा शिक्षक हुनुहुन्छ';

  @override
  String yourClass(String room) {
    return '$room, तपाईंको कक्षा';
  }

  @override
  String get noClassesGiven =>
      'विद्यालयले तपाईंलाई अझै कुनै कक्षा दिएको छैन। कृपया विद्यालयको कार्यालयमा सोध्नुहोस्।';

  @override
  String get loadClassesFailed => 'तपाईंका कक्षा खोल्न सकिएन।';

  @override
  String get loadStudentsFailed => 'विद्यार्थीको सूची खोल्न सकिएन।';

  @override
  String get noStudentsInClass => 'यस कक्षामा अझै विद्यार्थी छैनन्।';

  @override
  String studentCount(String count) {
    return '$count विद्यार्थी';
  }

  @override
  String rollNumber(String number) {
    return 'रोल $number';
  }

  @override
  String get leaveToday => 'आज बिदा';

  @override
  String get onLeave => 'बिदामा';

  @override
  String get takeAttendance => 'हाजिरी लिनुहोस्';

  @override
  String get seeAttendance => 'हाजिरी हेर्नुहोस्';

  @override
  String get attendanceTaken => 'लिइयो';

  @override
  String get takenToday => 'आज लिइयो';

  @override
  String get notTakenToday => 'आज लिइएको छैन';

  @override
  String get onThisPhone => 'यही फोनमा';

  @override
  String get everyoneStartsPresent =>
      'सुरुमा सबै उपस्थित हुन्छन्। ढिलो वा अनुपस्थितलाई मात्र थिच्नुहोस्।';

  @override
  String get alreadyTaken => 'यो हाजिरी सुरक्षित छ। अझै सच्याउन सकिन्छ।';

  @override
  String get savedNotSent => 'यो फोनमा सुरक्षित, पठाइएको छैन';

  @override
  String get savedNotSentLong =>
      'यो फोनमा सुरक्षित छ, अझै पठाइएको छैन। अझै सच्याउन सकिन्छ।';

  @override
  String get listFromAnotherDay =>
      'यो सूची अर्को दिन सुरक्षित गरिएको हो। त्यसैले यस दिनको बिदा र हाजिरी देखाउन सकिँदैन।';

  @override
  String get markP => 'उ';

  @override
  String get markL => 'ढि';

  @override
  String get markA => 'अ';

  @override
  String markCounts(String present, String lateCount, String absent) {
    return '$present उपस्थित, $lateCount ढिलो, $absent अनुपस्थित';
  }

  @override
  String get chooseDay => 'अर्को दिन छान्नुहोस्';

  @override
  String get saveAttendance => 'हाजिरी सुरक्षित गर्नुहोस्';

  @override
  String get saveChanges => 'परिवर्तन सुरक्षित गर्नुहोस्';

  @override
  String saveAttendanceFor(String room) {
    return '$room को हाजिरी सुरक्षित गर्ने?';
  }

  @override
  String get familiesAreTold => 'परिवारले आफ्नो एपमा सन्देश पाउँछन्।';

  @override
  String get save => 'सुरक्षित गर्नुहोस्';

  @override
  String get attendanceSaved => 'हाजिरी सुरक्षित भयो।';

  @override
  String get savedOnPhoneMessage =>
      'यो फोनमा सुरक्षित भयो। इन्टरनेट आएपछि आफैँ पठाइन्छ।';

  @override
  String get leaveUnsavedTitle => 'सुरक्षित नगरी जाने?';

  @override
  String get leaveUnsavedBody => 'यस पृष्ठमा लगाएका चिन्ह हराउनेछन्।';

  @override
  String get stay => 'यहीँ बस्नुहोस्';

  @override
  String get leaveWithoutSaving => 'जानुहोस्';

  @override
  String nextClassIn(String minutes) {
    return 'अर्को कक्षा, $minutes मिनेटमा';
  }

  @override
  String timeRange(String start, String end) {
    return '$start देखि $end';
  }

  @override
  String get allDoneForNow => 'अहिलेलाई सबै सकियो';

  @override
  String get fullTimetable => 'पूरा समय तालिका';

  @override
  String get noTeacherTimetable =>
      'विद्यालयको समय तालिकामा तपाईंको कक्षा अझै छैन।';

  @override
  String get noClassesToday => 'आज तपाईंको कक्षा छैन।';

  @override
  String takenBy(String name) {
    return 'यो $name ले लिनुहुन्छ';
  }

  @override
  String get extraClass => 'अर्को शिक्षकको सट्टा तपाईंले लिने';

  @override
  String get latestNotice => 'पछिल्लो सूचना';

  @override
  String get noInternet => 'इन्टरनेट छैन';

  @override
  String get noInternetBody =>
      'काम गर्दै गर्नुहोस्। काम यो फोनमा सुरक्षित हुन्छ र पछि पठाइन्छ।';

  @override
  String get offlineShort =>
      'इन्टरनेट छैन। हाजिरी लिन र गृहकार्य दिन अझै मिल्छ।';

  @override
  String get internetIsOn => 'इन्टरनेट चलिरहेको छ';

  @override
  String get waitingToSend => 'पठाउन बाँकी';

  @override
  String waitingCount(String count) {
    return 'पठाउन बाँकी: $count';
  }

  @override
  String get waitingByItself => 'इन्टरनेट आएपछि आफैँ पठाइन्छ';

  @override
  String get waitingNeedsYou => 'तपाईंको निर्णय चाहिन्छ';

  @override
  String get nothingWaiting => 'पठाउन केही बाँकी छैन';

  @override
  String get statusWaiting => 'पर्खिँदै';

  @override
  String get statusSending => 'पठाउँदै';

  @override
  String get statusChoose => 'छान्नुहोस्';

  @override
  String get statusNotSent => 'पठाइएन';

  @override
  String savedAt(String time) {
    return '$time मा सुरक्षित';
  }

  @override
  String get sendNow => 'अहिले पठाउनुहोस्';

  @override
  String get stillNoInternet => 'सबै पठाउन सकिएन। फेरि आफैँ प्रयास हुन्छ।';

  @override
  String get everythingSent => 'सबै पठाइयो।';

  @override
  String get keepAppInstalled => 'केही पठाउन बाँकी हुँदा एप नहटाउनुहोस्।';

  @override
  String get correct => 'सच्याउनुहोस्';

  @override
  String get delete => 'मेटाउनुहोस्';

  @override
  String get deleteUnsentTitle => 'यो मेटाउने?';

  @override
  String get deleteUnsentBody =>
      'यो विद्यालयमा पठाइएकै छैन, त्यसैले फिर्ता ल्याउन सकिँदैन।';

  @override
  String get anotherTeacher => 'अर्को शिक्षक';

  @override
  String changedByOther(String name) {
    return '$name ले पनि यस कक्षाको हाजिरी सुरक्षित गर्नुभएको छ। कृपया फरक हेर्नुहोस्।';
  }

  @override
  String get compareAndChoose => 'तुलना गरेर छान्नुहोस्';

  @override
  String get whichIsRight => 'कुन सही हो?';

  @override
  String bothTook(String name, String count) {
    return 'तपाईं र $name दुवैले हाजिरी लिनुभयो। $count विद्यार्थीको एउटै छ।';
  }

  @override
  String bothTookSame(String name) {
    return 'तपाईं र $name दुवैले हाजिरी लिनुभयो, र सबैको एउटै छ।';
  }

  @override
  String get you => 'तपाईं';

  @override
  String get useAllMine => 'सबै मेरो राख्नुहोस्';

  @override
  String get useAllTheirs => 'सबै उहाँको राख्नुहोस्';

  @override
  String chooseMore(String count) {
    return 'अझै $count छान्नुहोस्';
  }

  @override
  String get saveAndSend => 'सुरक्षित गरी पठाउनुहोस्';

  @override
  String get giveHomework => 'गृहकार्य दिनुहोस्';

  @override
  String get classLabel => 'कक्षा';

  @override
  String get subject => 'विषय';

  @override
  String get homeworkTitle => 'शीर्षक';

  @override
  String get homeworkTitleHint => 'जस्तै: पृष्ठ ४१, प्रश्न १ देखि ५';

  @override
  String get whatToDo => 'के गर्ने (ऐच्छिक)';

  @override
  String get handInBy => 'बुझाउने मिति';

  @override
  String get chooseClass => 'कक्षा छान्नुहोस्।';

  @override
  String get chooseSubject => 'विषय छान्नुहोस्।';

  @override
  String get enterHomeworkTitle => 'शीर्षक लेख्नुहोस्।';

  @override
  String get homeworkGiven => 'गृहकार्य दिइयो।';

  @override
  String get dueDatePassed =>
      'बुझाउने मिति बितिसकेको छ। कृपया नयाँ मिति छान्नुहोस्।';

  @override
  String get newDate => 'नयाँ मिति';

  @override
  String handedInCount(String count) {
    return '$count ले बुझाए';
  }

  @override
  String get checkOnWebsite =>
      'बुझाएको काम अहिले विद्यालयको वेबसाइटमा जाँच्न सकिन्छ। यो एपमा पनि आउँदैछ।';

  @override
  String get offlineUse => 'इन्टरनेट नहुँदा';

  @override
  String get offlineUseBody => 'यो फोनमा के सुरक्षित छ';

  @override
  String get offlineUseHelp =>
      'इन्टरनेट हुँदा एप खोलेको हरेक दिन कक्षाका सूची यो फोनमा सुरक्षित हुन्छन्।';

  @override
  String get savedOnPhoneTitle => 'यो फोनमा सुरक्षित';

  @override
  String get notOnPhone => 'यो फोनमा छैन';

  @override
  String get updateNow => 'अहिले अद्यावधिक गर्नुहोस्';

  @override
  String get updateNeedsInternet => 'अद्यावधिक गर्न इन्टरनेट चाहिन्छ';

  @override
  String get upToDate => 'सबै अद्यावधिक छ।';

  @override
  String get updateFailed => 'सबै अद्यावधिक गर्न सकिएन। फेरि प्रयास गर्नुहोस्।';

  @override
  String get keepDetailsSafe => 'विद्यार्थीको विवरण सुरक्षित राख्नुहोस्';

  @override
  String get keepDetailsSafeBody =>
      'साइन आउट गर्दा वा ७ दिन इन्टरनेट नचल्दा यी सूची हट्छन्। पठाउन बाँकी काम भने रहन्छ। प्रोफाइलमा गएर एप लक चालु गर्न सकिन्छ।';

  @override
  String signOutWaiting(String count) {
    return 'पठाउन बाँकी: $count। यो यही फोनमा रहन्छ र फेरि यहाँ साइन इन गर्दा पठाइन्छ।';
  }

  @override
  String get fullScreenMap => 'पूरा स्क्रिनमा नक्सा';

  @override
  String get sendLeaveQuestion => 'यो बिदाको अनुरोध पठाउने?';

  @override
  String get sendIt => 'पठाउनुहोस्';

  @override
  String get leaveNoteRequired =>
      'कृपया टिप्पणी लेख्नुहोस्, ताकि शिक्षकले कारण बुझून्।';

  @override
  String lastSeenAt(String when) {
    return 'अन्तिम पटक देखिएको: $when';
  }

  @override
  String get schoolOnMap => 'विद्यालय';

  @override
  String vehiclesHere(String count) {
    return 'यहाँ $count सवारी';
  }

  @override
  String get fleet => 'विद्यालयका सवारी साधन';

  @override
  String get fleetBody => 'हरेक सवारी अहिले कहाँ छ';

  @override
  String get vehicleMoving => 'चल्दै';

  @override
  String get vehicleIdle => 'रोकिएको';

  @override
  String get vehicleOffline => 'सम्पर्कमा छैन';

  @override
  String get noVehicles => 'विद्यालयले अझै कुनै सक्रिय सवारी थपेको छैन।';

  @override
  String get loadFleetFailed => 'सवारी साधन खोल्न सकिएन।';

  @override
  String get fleetNotAllowed =>
      'सवारी हेर्ने अनुमति भएका कर्मचारीले मात्र यो पृष्ठ खोल्न सक्छन्।';

  @override
  String get fleetNoTracking =>
      'यस विद्यालयमा लाइभ ट्र्याकिङ अझै मिलाइएको छैन।';

  @override
  String get vehicleSpeed => 'गति';

  @override
  String get vehiclePlate => 'नम्बर प्लेट';

  @override
  String kmPerHour(String speed) {
    return '$speed कि.मी./घण्टा';
  }

  @override
  String get lastSeen => 'अन्तिम पटक देखिएको';

  @override
  String get closeDetails => 'बन्द गर्नुहोस्';

  @override
  String get followVehicle => 'नक्सामा देखाउनुहोस्';

  @override
  String get hideList => 'ठूलो नक्सा';

  @override
  String get showList => 'सूची देखाउनुहोस्';
}
