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
  String get splashTagline => 'विद्यार्थी, अभिभावक र शिक्षकका लागि';

  @override
  String get splashCredit => 'Software Shark Tech · नेपालमा निर्मित';

  @override
  String get onboardingTitle1 => 'आज विद्यालयमा के भयो,\nथाहा पाउनुहोस्';

  @override
  String get onboardingBody1 => 'हाजिरी, गृहकार्य र नतिजा एकै ठाउँमा।';

  @override
  String get onboardingTitle2 => 'गृहकार्य र नतिजा,\nतयार हुनेबित्तिकै';

  @override
  String get onboardingBody2 =>
      'शिक्षकले गृहकार्य दिँदा, नतिजा राख्दा वा सूचना पठाउँदा तुरुन्तै जानकारी पाउनुहोस्।';

  @override
  String get onboardingTitle3 => 'सबै बालबालिकाका लागि एउटै एप';

  @override
  String get onboardingBody3 =>
      'एक ट्यापमै एक बच्चाबाट अर्कोमा जानुहोस् — हाजिरी, शुल्क र गृहकार्य सबै छुट्टाछुट्टै।';

  @override
  String get skip => 'छोड्नुहोस्';

  @override
  String get next => 'अर्को';

  @override
  String get getStarted => 'सुरु गर्नुहोस्';

  @override
  String get signIn => 'साइन इन';

  @override
  String get signInIntro =>
      'विद्यार्थी, अभिभावक र शिक्षक सबैले यही एप प्रयोग गर्छन्। तपाईंलाई चाहिने स्क्रिन हामी देखाउँछौँ।';

  @override
  String get schoolCode => 'विद्यालयको कोड';

  @override
  String get enterSchoolCode => 'विद्यालयको कोड राख्नुहोस्।';

  @override
  String get change => 'बदल्नुहोस्';

  @override
  String get continueButton => 'अगाडि बढ्नुहोस्';

  @override
  String get email => 'इमेल';

  @override
  String get password => 'पासवर्ड';

  @override
  String get enterEmailAndPassword => 'इमेल र पासवर्ड राख्नुहोस्।';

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
  String get messages => 'सन्देश';

  @override
  String get menu => 'मेनु';

  @override
  String get account => 'खाता';

  @override
  String get messagesSoon => 'शिक्षक–अभिभावक सन्देश सुविधा अझै तयार भएको छैन।';

  @override
  String comingSoon(String feature) {
    return '$feature चाँडै आउँदैछ';
  }

  @override
  String get comingSoonBody =>
      'हामी यो बनाउँदै छौँ। केही समयपछि फेरि हेर्नुहोस्।';

  @override
  String namaste(String name) {
    return 'नमस्ते, $name';
  }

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
  String get pullToRetry => 'फेरि प्रयास गर्न तल तान्नुहोस्।';

  @override
  String get attendance => 'हाजिरी';

  @override
  String get homework => 'गृहकार्य';

  @override
  String get results => 'नतिजा';

  @override
  String get bus => 'बस';

  @override
  String get schoolBus => 'विद्यालय बस';

  @override
  String get timetable => 'समय तालिका';

  @override
  String get notices => 'सूचना';

  @override
  String get leave => 'बिदा';

  @override
  String get more => 'थप';

  @override
  String get libraryLabel => 'पुस्तकालय';

  @override
  String get documents => 'कागजात';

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
  String get filterDue => 'बाँकी';

  @override
  String get filterSubmitted => 'बुझाएको';

  @override
  String get filterChecked => 'जाँचिएको';

  @override
  String get filterAll => 'सबै';

  @override
  String get nothingHere => 'यहाँ केही छैन।';

  @override
  String get loadHomeworkFailed => 'गृहकार्य खोल्न सकिएन।';

  @override
  String dueOn(String date) {
    return '$date सम्म';
  }

  @override
  String get openFromHomeworkList => 'यो गृहकार्य सूचीबाट खोल्नुहोस्।';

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
  String get marks => 'प्राप्ताङ्क';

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
  String get loadStudentFailed =>
      'विद्यार्थीको विवरण खोल्न सकिएन। पछाडि गएर फेरि प्रयास गर्नुहोस्।';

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
}
