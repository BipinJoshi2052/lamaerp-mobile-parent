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
  String get splashTagline => 'For students, parents and teachers';

  @override
  String get splashCredit => 'Software Shark Tech · Made in Nepal';

  @override
  String get onboardingTitle1 => 'Know what happened\nat school today';

  @override
  String get onboardingBody1 =>
      'Attendance, homework and results in one place.';

  @override
  String get onboardingTitle2 =>
      'Homework and results,\nas soon as they\'re ready';

  @override
  String get onboardingBody2 =>
      'Get notified the moment a teacher posts homework, marks a result, or sends a notice.';

  @override
  String get onboardingTitle3 => 'One app for every child';

  @override
  String get onboardingBody3 =>
      'Switch between your children in a tap — attendance, fees and homework, all kept separate.';

  @override
  String get skip => 'Skip';

  @override
  String get next => 'Next';

  @override
  String get getStarted => 'Get started';

  @override
  String get signIn => 'Sign in';

  @override
  String get signInIntro =>
      'Students, parents and teachers use the same app. We show the right screens for you.';

  @override
  String get schoolCode => 'School code';

  @override
  String get enterSchoolCode => 'Enter your school code.';

  @override
  String get change => 'Change';

  @override
  String get continueButton => 'Continue';

  @override
  String get email => 'Email';

  @override
  String get password => 'Password';

  @override
  String get enterEmailAndPassword => 'Enter your email and password.';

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
  String get messages => 'Messages';

  @override
  String get menu => 'Menu';

  @override
  String get account => 'Account';

  @override
  String get messagesSoon => 'Teacher-parent messaging isn\'t wired up yet.';

  @override
  String comingSoon(String feature) {
    return '$feature is coming soon';
  }

  @override
  String get comingSoonBody => 'We\'re still building this. Check back soon.';

  @override
  String namaste(String name) {
    return 'Namaste, $name';
  }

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
  String get pullToRetry => 'Pull down to try again.';

  @override
  String get attendance => 'Attendance';

  @override
  String get homework => 'Homework';

  @override
  String get results => 'Results';

  @override
  String get bus => 'Bus';

  @override
  String get schoolBus => 'School bus';

  @override
  String get timetable => 'Timetable';

  @override
  String get notices => 'Notices';

  @override
  String get leave => 'Leave';

  @override
  String get more => 'More';

  @override
  String get libraryLabel => 'Library';

  @override
  String get documents => 'Documents';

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
  String get filterDue => 'Due';

  @override
  String get filterSubmitted => 'Submitted';

  @override
  String get filterChecked => 'Checked';

  @override
  String get filterAll => 'All';

  @override
  String get nothingHere => 'Nothing here.';

  @override
  String get loadHomeworkFailed => 'Could not load homework.';

  @override
  String dueOn(String date) {
    return 'Due $date';
  }

  @override
  String get openFromHomeworkList => 'Open this from the homework list.';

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
  String get marks => 'Marks';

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
  String get loadStudentFailed =>
      'Could not load the student. Go back and try again.';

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
}
