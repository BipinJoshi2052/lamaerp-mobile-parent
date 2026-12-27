// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get tryAgain => 'Try again';

  @override
  String get errorCantReachServer => 'Can\'t reach the server.';

  @override
  String get errorTimedOut => 'The request timed out.';

  @override
  String get errorCheckInternet => 'Check your internet connection.';

  @override
  String get errorPleaseTryAgain => 'Please try again.';

  @override
  String get errorSessionEnded =>
      'Your session has ended. Please sign in again.';

  @override
  String get errorUnexpectedResponse => 'Unexpected response from server.';

  @override
  String get errorGeneric => 'Something went wrong. Please try again.';

  @override
  String get errorUnreadableResponse => 'Could not read the server response.';

  @override
  String get errorVerifySchool => 'Could not verify that organization.';

  @override
  String get errorEnterSchoolCodeFirst =>
      'Please enter your school code first.';

  @override
  String get errorSignInFailed => 'Sign in failed. Please try again.';

  @override
  String get splashCredit => 'Software Shark Tech · Made in Nepal';

  @override
  String get getStarted => 'Get started';

  @override
  String get signIn => 'Sign in';

  @override
  String get schoolCode => 'School code';

  @override
  String get enterSchoolCode => 'Enter your school code.';

  @override
  String get continueButton => 'Continue';

  @override
  String get email => 'Email';

  @override
  String get password => 'Password';

  @override
  String get verificationCode => 'Verification code';

  @override
  String get enterVerificationCode => 'Enter the verification code.';

  @override
  String get emailCodeHint =>
      'We emailed you a 6-digit code. It works for 10 minutes.';

  @override
  String get authenticatorCodeHint =>
      'Enter the code from your authenticator app, or a recovery code.';

  @override
  String get verifyAndSignIn => 'Verify and sign in';

  @override
  String get useAnotherAccount => 'Use another account';

  @override
  String get resendCode => 'Resend code';

  @override
  String get forgotPasswordQuestion => 'Forgot password?';

  @override
  String get forgotPassword => 'Forgot password';

  @override
  String get forgotPasswordIntro =>
      'Enter your email and we\'ll send you a link to choose a new password.';

  @override
  String get enterEmail => 'Enter your email.';

  @override
  String get sendResetLink => 'Send reset link';

  @override
  String get checkYourEmail => 'Check your email';

  @override
  String resetLinkSent(String email) {
    return 'If $email has an account at your school, a reset link is on its way. Open it to choose a new password, then come back and sign in.';
  }

  @override
  String get backToSignIn => 'Back to sign in';

  @override
  String get home => 'Home';

  @override
  String get fees => 'Fees';

  @override
  String get notifications => 'Notifications';

  @override
  String get studentRecordMissing =>
      'Your student record isn\'t set up yet. Ask your school\'s admin office.';

  @override
  String get noChildrenLinkedHelp =>
      'No children linked to your account yet. Ask your school\'s admin office to link you as a guardian.';

  @override
  String get noChildrenLinked => 'No children linked to your account yet.';

  @override
  String get allChildren => 'All children';

  @override
  String childrenCount(String count) {
    return '$count children';
  }

  @override
  String get loadDetailsFailed => 'Couldn\'t load your details.';

  @override
  String get loadChildrenFailed => 'Couldn\'t load your children.';

  @override
  String get loadClassFailed => 'Couldn\'t load your class.';

  @override
  String get attendance => 'Attendance';

  @override
  String get homework => 'Homework';

  @override
  String get results => 'Results';

  @override
  String get timetable => 'Timetable';

  @override
  String get notices => 'Notices';

  @override
  String get leave => 'Leave';

  @override
  String get calendar => 'Calendar';

  @override
  String get switchChild => 'Switch child';

  @override
  String get myClass => 'My class';

  @override
  String get children => 'Children';

  @override
  String get settings => 'Settings';

  @override
  String get language => 'Language';

  @override
  String get dateFormat => 'Date format';

  @override
  String get dateFormatBs => 'Bikram Sambat with AD';

  @override
  String get dateFormatAd => 'AD only';

  @override
  String get signOut => 'Sign out';

  @override
  String get loadAttendanceFailed => 'Could not load attendance.';

  @override
  String get present => 'Present';

  @override
  String get absent => 'Absent';

  @override
  String get lateLabel => 'Late';

  @override
  String presentOfDays(String present, String total) {
    return '$present of $total days';
  }

  @override
  String lateCount(String count) {
    return '$count late';
  }

  @override
  String get noAttendance => 'No attendance recorded this month.';

  @override
  String get filterChecked => 'Checked';

  @override
  String get filterAll => 'All';

  @override
  String get loadHomeworkFailed => 'Could not load homework.';

  @override
  String dueOn(String date) {
    return 'Due $date';
  }

  @override
  String get teacherFeedback => 'Teacher feedback';

  @override
  String grade(String grade) {
    return 'Grade: $grade';
  }

  @override
  String get noteToTeacher => 'Note to teacher';

  @override
  String get loadResultsFailed => 'Could not load results.';

  @override
  String get noResults => 'No published results yet.';

  @override
  String gpa(String gpa) {
    return 'GPA $gpa';
  }

  @override
  String get rank => 'Rank';

  @override
  String get percent => 'Percent';

  @override
  String get loadTimetableFailed => 'Could not load the timetable.';

  @override
  String get noTimetable => 'No timetable set yet.';

  @override
  String noClassesOn(String day) {
    return 'No classes on $day.';
  }

  @override
  String get breakLabel => 'Break';

  @override
  String breakTime(String start, String end) {
    return 'Break · $start to $end';
  }

  @override
  String substitute(String name) {
    return '$name (substitute)';
  }

  @override
  String get sunday => 'Sunday';

  @override
  String get monday => 'Monday';

  @override
  String get tuesday => 'Tuesday';

  @override
  String get wednesday => 'Wednesday';

  @override
  String get thursday => 'Thursday';

  @override
  String get friday => 'Friday';

  @override
  String get saturday => 'Saturday';

  @override
  String get requestLeave => 'Request leave';

  @override
  String get forWhichChild => 'For which child?';

  @override
  String get chooseChildForLeave => 'Choose which child this leave is for.';

  @override
  String get from => 'From';

  @override
  String get to => 'To';

  @override
  String get reason => 'Reason';

  @override
  String get reasonSick => 'Sick';

  @override
  String get reasonFamily => 'Family';

  @override
  String get reasonFestival => 'Festival';

  @override
  String get reasonOther => 'Other';

  @override
  String get note => 'Note';

  @override
  String get leaveNoteHint => 'e.g. Going to Pokhara for a family wedding.';

  @override
  String get sendRequest => 'Send request';

  @override
  String get leaveSent => 'Leave request sent.';

  @override
  String get leaveSendFailed => 'Could not send the request.';

  @override
  String get earlierRequests => 'Earlier requests';

  @override
  String get noEarlierRequests => 'No earlier requests.';

  @override
  String get loadEarlierRequestsFailed => 'Could not load earlier requests.';

  @override
  String get statusApproved => 'Approved';

  @override
  String get statusRejected => 'Rejected';

  @override
  String get statusPending => 'Pending';

  @override
  String get upcomingEvents => 'Upcoming events';

  @override
  String get seeAll => 'See all';

  @override
  String get today => 'Today';

  @override
  String get allDay => 'All day';

  @override
  String get noEventsThisMonth => 'No events this month.';

  @override
  String get noEventsThisDay => 'No events on this day.';

  @override
  String get loadEventsFailed => 'Could not load events.';

  @override
  String get showWholeMonth => 'Show whole month';

  @override
  String get markAllRead => 'Mark all as read';

  @override
  String get noNotifications => 'No notifications yet.';

  @override
  String get noNotices => 'No notices yet.';

  @override
  String get loadNotificationsFailed => 'Could not load notifications.';

  @override
  String get loadOlder => 'Load older';

  @override
  String get couldNotMarkRead => 'Could not mark as read.';

  @override
  String get totalDue => 'Total due';

  @override
  String get totalInvoiced => 'Invoiced';

  @override
  String get totalPaid => 'Paid';

  @override
  String get advanceBalance => 'Advance balance';

  @override
  String get nothingDue => 'Nothing due. Thank you!';

  @override
  String get duesIncomplete =>
      'Some dues could not be loaded, so this total may be too low. Pull down to try again.';

  @override
  String get previousDue => 'Previous due';

  @override
  String get invoices => 'Invoices';

  @override
  String get invoice => 'Invoice';

  @override
  String get noInvoices => 'No invoices yet.';

  @override
  String get loadFeesFailed => 'Could not load fees.';

  @override
  String issuedOn(String date) {
    return 'Issued $date';
  }

  @override
  String payBy(String date) {
    return 'Pay by $date';
  }

  @override
  String amountDue(String amount) {
    return 'Due $amount';
  }

  @override
  String get invoiceTotal => 'Total';

  @override
  String get discount => 'Discount';

  @override
  String get balanceDue => 'Balance due';

  @override
  String get payments => 'Payments';

  @override
  String get noPayments => 'No payments on this invoice yet.';

  @override
  String get loadPaymentsFailed => 'Could not load payments.';

  @override
  String receiptNumber(String number) {
    return 'Receipt $number';
  }

  @override
  String get openFromFees => 'Open this from the Fees page.';

  @override
  String get statusUnpaid => 'Unpaid';

  @override
  String get statusPartial => 'Partly paid';

  @override
  String get statusPaid => 'Paid';

  @override
  String get statusOverdue => 'Overdue';

  @override
  String get statusCancelled => 'Cancelled';

  @override
  String get exams => 'Exams';

  @override
  String get noExams => 'No exams yet.';

  @override
  String get loadExamsFailed => 'Could not load exams.';

  @override
  String get examUpcoming => 'Upcoming';

  @override
  String get examOngoing => 'Ongoing';

  @override
  String get examFinished => 'Finished';

  @override
  String get noExamSchedule => 'The timetable isn\'t ready yet.';

  @override
  String get dateNotSet => 'Date not set';

  @override
  String examRoom(String venue) {
    return 'Room: $venue';
  }

  @override
  String get reportCard => 'Report card';

  @override
  String get viewReportCard => 'View report card';

  @override
  String get loadReportCardFailed => 'Could not load the report card.';

  @override
  String get reportCardUnavailable =>
      'The full report card isn\'t available for this exam. It is only shown for the current class, once results are published.';

  @override
  String get subjectMarks => 'Subjects';

  @override
  String theoryMarks(String marks) {
    return 'Theory $marks';
  }

  @override
  String practicalMarks(String marks) {
    return 'Practical $marks';
  }

  @override
  String passMarks(String marks) {
    return 'Pass $marks';
  }

  @override
  String get resultLabel => 'Result';

  @override
  String get resultPass => 'Pass';

  @override
  String get resultFail => 'Fail';

  @override
  String get gradeLabel => 'Grade';

  @override
  String get gpaLabel => 'GPA';

  @override
  String get divisionLabel => 'Division';

  @override
  String rankOf(String rank, String total) {
    return '$rank of $total';
  }

  @override
  String get howFinalIsMade => 'How the final result is made up';

  @override
  String get thisExam => 'This exam';

  @override
  String weight(String percent) {
    return 'Weight $percent';
  }

  @override
  String get welcomeTitle => 'Every child, every school day, in one place';

  @override
  String get welcomeBody =>
      'Attendance, homework, results and fees for the whole family.';

  @override
  String get chooseLanguage => 'Choose your language';

  @override
  String get schoolPicture => 'Three children walking to school in the morning';

  @override
  String stepOf(String step, String total) {
    return 'Step $step of $total';
  }

  @override
  String get roleTitle => 'Who will use this phone?';

  @override
  String get roleParent => 'I\'m a parent';

  @override
  String get roleParentBody =>
      'See all your children together, with their results, homework and fees.';

  @override
  String get roleStudent => 'I\'m a student';

  @override
  String get roleStudentBody => 'See your own homework, timetable and results.';

  @override
  String get signInAsParent => 'Sign in as a parent';

  @override
  String get signInAsStudent => 'Sign in as a student';

  @override
  String get signInParentHint =>
      'Use the email the school has on file for you.';

  @override
  String get signInStudentHint =>
      'Use the email or username the school gave you.';

  @override
  String get emailOrUsername => 'Email or username';

  @override
  String get enterLoginAndPassword =>
      'Enter your email or username, and your password.';

  @override
  String get showPassword => 'Show password';

  @override
  String get hidePassword => 'Hide password';

  @override
  String get codeTitle => 'Enter the 6-digit code';

  @override
  String get codeLabel => 'Code';

  @override
  String get yourChildren => 'Your children';

  @override
  String get foundOneChild => 'We found your child';

  @override
  String foundChildren(String count) {
    return 'We found $count children';
  }

  @override
  String get foundChildrenBody => 'The school has linked them to your account.';

  @override
  String get yesMyChild => 'Yes, this is my child';

  @override
  String get yesMyChildren => 'Yes, these are my children';

  @override
  String get somethingWrong => 'Something is wrong';

  @override
  String get somethingWrongBody =>
      'If a child is missing or shouldn\'t be here, ask the school office to correct it. You can keep using the app in the meantime.';

  @override
  String get ok => 'OK';

  @override
  String get alerts => 'Alerts';

  @override
  String get alertsTitle => 'What should we tell you about?';

  @override
  String get alertsBody => 'All of these are on for now.';

  @override
  String get alertHomeworkBody => 'New work and due dates';

  @override
  String get alertResultsBody => 'When a report card is published';

  @override
  String get alertFeesBody => 'New bills and payment receipts';

  @override
  String get alertsComingSoon =>
      'Turning single alerts off is coming soon. For now they all stay on.';

  @override
  String get openTheApp => 'Open the app';

  @override
  String welcomeName(String name) {
    return 'Welcome, $name';
  }

  @override
  String get academics => 'Academics';

  @override
  String get academicsAttendance => 'Days present, late and absent';

  @override
  String get academicsHomework => 'Work to do and work handed in';

  @override
  String get academicsResults => 'Marks, grades and report cards';

  @override
  String get academicsExams => 'Exam dates and rooms';

  @override
  String get academicsTimetable => 'Classes for each day';

  @override
  String get academicsLeave => 'Ask for leave and see replies';

  @override
  String get profile => 'Profile';

  @override
  String get filterPersonal => 'Personal';

  @override
  String get noPersonal => 'No personal notifications yet.';

  @override
  String get previousMonth => 'Previous month';

  @override
  String get nextMonth => 'Next month';

  @override
  String absentCount(String count) {
    return '$count absent';
  }

  @override
  String get lateCounts => 'Late days count as present.';

  @override
  String get remarks => 'Remarks';

  @override
  String get openOnWebsite => 'Open this one on the school\'s website.';

  @override
  String get loadFileFailed => 'Could not load this file.';

  @override
  String get appLock => 'Fingerprint or face unlock';

  @override
  String get appLockBody =>
      'Asked when the app is opened. The phone\'s own PIN also works.';

  @override
  String get appLockReason => 'Confirm it\'s you to open the app';

  @override
  String get appLockFailed => 'That didn\'t work, so nothing was changed.';

  @override
  String get appLocked => 'The app is locked.';

  @override
  String get unlock => 'Unlock';

  @override
  String get dueToday => 'Due today';

  @override
  String get dueTomorrow => 'Due tomorrow';

  @override
  String wasDue(String date) {
    return 'Late, was due $date';
  }

  @override
  String get toDo => 'To do';

  @override
  String get handedIn => 'Handed in';

  @override
  String get noHomeworkToDo => 'No homework to do.';

  @override
  String get noHomeworkHandedIn => 'Nothing handed in yet.';

  @override
  String get waitingToBeChecked => 'Waiting to be checked';

  @override
  String get homeworkGone => 'This homework is no longer in the list.';

  @override
  String get fromTheTeacher => 'From the teacher';

  @override
  String handedInOn(String date) {
    return 'Handed in $date';
  }

  @override
  String get handedInWork => 'Work handed in';

  @override
  String get handIn => 'Hand in';

  @override
  String get handInFromStudentAccount =>
      'Work is handed in from the student\'s own account.';

  @override
  String get photoTooBig =>
      'A photo was too big and was left out. The limit is 5 MB.';

  @override
  String tooManyPhotos(String count) {
    return 'Only $count photos can be added.';
  }

  @override
  String get photosNotAllowed =>
      'The app couldn\'t open your camera or photos. Allow it in the phone\'s settings.';

  @override
  String get handInEmpty => 'Add a photo of your work, or write a note.';

  @override
  String get handInQuestion => 'Hand in this homework?';

  @override
  String get handInOnce =>
      'You can only hand it in once. You can\'t change it afterwards.';

  @override
  String get cancel => 'Cancel';

  @override
  String get handInSent => 'Homework handed in.';

  @override
  String get takePhoto => 'Take photo';

  @override
  String get choosePhotos => 'Choose photos';

  @override
  String get removePhoto => 'Remove photo';

  @override
  String get earlierExams => 'Earlier exams';

  @override
  String marksOf(String marks, String total) {
    return '$marks of $total';
  }

  @override
  String get perChild => 'For each child';

  @override
  String get noFeesDue => 'Nothing due';

  @override
  String get eventsThisMonth => 'Events this month';

  @override
  String get compare => 'Compare';

  @override
  String get compareChildren => 'Compare children';

  @override
  String get compareChildrenBody =>
      'Attendance, results and homework side by side';

  @override
  String get compareResultsNote => 'Each child\'s newest exam';

  @override
  String get compareHomeworkNote => 'Work handed in';

  @override
  String get noHomeworkGiven => 'No homework given yet.';

  @override
  String get needsAttention => 'Needs your attention';

  @override
  String get nothingNeedsAttention => 'Nothing needs you right now.';

  @override
  String get someNotLoaded =>
      'Some details could not be loaded. Pull down to try again.';

  @override
  String get absentToday => 'Absent today';

  @override
  String homeworkLate(String count) {
    return '$count homework late';
  }

  @override
  String homeworkSoon(String count) {
    return '$count homework due by tomorrow';
  }

  @override
  String feesDueAmount(String amount) {
    return 'Fees due: $amount';
  }

  @override
  String get homeworkToDo => 'Homework to do';

  @override
  String get feesDue => 'Fees due';

  @override
  String get quickAccess => 'Quick access';

  @override
  String get todaysClasses => 'Today\'s classes';

  @override
  String get classNow => 'Class now';

  @override
  String get nextClass => 'Next class';

  @override
  String get noMoreClasses => 'No more classes today';

  @override
  String get allDone => 'All done';

  @override
  String countToDo(String count) {
    return '$count to do';
  }

  @override
  String get nextExam => 'Next exam';

  @override
  String get examsGoingOn => 'Exams now';

  @override
  String get look => 'Light or dark';

  @override
  String get lookSameAsPhone => 'Like phone';

  @override
  String get lookLight => 'Light';

  @override
  String get lookDark => 'Dark';

  @override
  String pageOf(String page, String total) {
    return 'Page $page of $total';
  }

  @override
  String get pdfUnreadable =>
      'This PDF can\'t be opened here. It may be damaged or need a password.';

  @override
  String get addChild => 'Add a child';

  @override
  String get addChildBody =>
      'Type the username your child signs in with. The school checks it, then adds your child to your account.';

  @override
  String get childUsername => 'Child\'s username';

  @override
  String get enterChildUsername => 'Enter your child\'s username.';

  @override
  String get yourRelation => 'You are the child\'s';

  @override
  String get relationFather => 'Father';

  @override
  String get relationMother => 'Mother';

  @override
  String get relationGuardian => 'Guardian';

  @override
  String get sendToSchool => 'Send to the school';

  @override
  String get childRequestSent =>
      'Sent. You\'ll get a notification when the school answers.';

  @override
  String get cancelRequest => 'Cancel request';

  @override
  String get schoolBus => 'School bus';

  @override
  String get schoolBusBody => 'Where the bus is now';

  @override
  String get notOnBus => 'Not on a bus route';

  @override
  String get notOnBusHelp =>
      'The school hasn\'t put this student on a bus route. If that\'s wrong, ask the school office.';

  @override
  String get loadBusFailed => 'Could not load the bus.';

  @override
  String get busRoute => 'Route';

  @override
  String get busStop => 'Stop';

  @override
  String get busDriver => 'Driver';

  @override
  String get noBusOnRoute => 'No bus has been set for this route yet.';

  @override
  String get busTrackingDown =>
      'The bus location can\'t be reached right now. It will be tried again by itself.';

  @override
  String get busNoTracker => 'Location isn\'t available for this bus';

  @override
  String get busNoLocation => 'No location yet';

  @override
  String busMoving(String speed) {
    return 'Moving, $speed km/h';
  }

  @override
  String get busStopped => 'Stopped';

  @override
  String busSeenMinutes(String count) {
    return 'Last seen $count min ago';
  }

  @override
  String busSeenHours(String count) {
    return 'Last seen $count h ago';
  }

  @override
  String busSeenOn(String date) {
    return 'Last seen $date';
  }

  @override
  String metres(String count) {
    return '$count m';
  }

  @override
  String kilometres(String count) {
    return '$count km';
  }

  @override
  String distanceFrom(String distance, String place) {
    return 'About $distance from $place';
  }

  @override
  String get straightLine => 'In a straight line. The road is longer.';

  @override
  String get showBus => 'Show the bus';

  @override
  String get showMe => 'Show where I am';

  @override
  String get youAreHere => 'You are here';

  @override
  String get locationOff => 'Location is switched off on this phone.';

  @override
  String get locationRefused =>
      'The app needs your permission to show where you are.';

  @override
  String get locationBlocked =>
      'The app is not allowed to use your location. You can allow it in Settings.';

  @override
  String get locationNotFound =>
      'Could not find where you are. Please try again.';

  @override
  String get childrenHint =>
      'Tap a name to show only that child on every page.';

  @override
  String get showingNow => 'Showing now';

  @override
  String get nowShowingAll => 'Now showing all children';

  @override
  String nowShowing(String name) {
    return 'Now showing $name';
  }

  @override
  String appVersion(String number) {
    return 'Version $number';
  }

  @override
  String get calendarBs => 'Nepali (BS)';

  @override
  String get calendarAd => 'English (AD)';

  @override
  String get signOutQuestion => 'Sign out?';

  @override
  String get signOutBody => 'You will need your password to sign in again.';

  @override
  String get wasSignedOut =>
      'You have been signed out. This can happen after your password is changed, or if you haven\'t used the app for a long time. Please sign in again.';
}
