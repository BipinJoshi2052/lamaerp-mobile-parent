import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_ne.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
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
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('ne'),
  ];

  /// No description provided for @tryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get tryAgain;

  /// No description provided for @errorCantReachServer.
  ///
  /// In en, this message translates to:
  /// **'Can\'t reach the server.'**
  String get errorCantReachServer;

  /// No description provided for @errorTimedOut.
  ///
  /// In en, this message translates to:
  /// **'The request timed out.'**
  String get errorTimedOut;

  /// No description provided for @errorCheckInternet.
  ///
  /// In en, this message translates to:
  /// **'Check your internet connection.'**
  String get errorCheckInternet;

  /// No description provided for @errorPleaseTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Please try again.'**
  String get errorPleaseTryAgain;

  /// No description provided for @errorSessionEnded.
  ///
  /// In en, this message translates to:
  /// **'Your session has ended. Please sign in again.'**
  String get errorSessionEnded;

  /// No description provided for @errorUnexpectedResponse.
  ///
  /// In en, this message translates to:
  /// **'Unexpected response from server.'**
  String get errorUnexpectedResponse;

  /// No description provided for @errorGeneric.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get errorGeneric;

  /// No description provided for @errorUnreadableResponse.
  ///
  /// In en, this message translates to:
  /// **'Could not read the server response.'**
  String get errorUnreadableResponse;

  /// No description provided for @errorVerifySchool.
  ///
  /// In en, this message translates to:
  /// **'Could not verify that organization.'**
  String get errorVerifySchool;

  /// No description provided for @errorEnterSchoolCodeFirst.
  ///
  /// In en, this message translates to:
  /// **'Please enter your school code first.'**
  String get errorEnterSchoolCodeFirst;

  /// No description provided for @errorSignInFailed.
  ///
  /// In en, this message translates to:
  /// **'Sign in failed. Please try again.'**
  String get errorSignInFailed;

  /// No description provided for @splashCredit.
  ///
  /// In en, this message translates to:
  /// **'Software Shark Tech · Made in Nepal'**
  String get splashCredit;

  /// No description provided for @getStarted.
  ///
  /// In en, this message translates to:
  /// **'Get started'**
  String get getStarted;

  /// No description provided for @signIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signIn;

  /// No description provided for @schoolCode.
  ///
  /// In en, this message translates to:
  /// **'School code'**
  String get schoolCode;

  /// No description provided for @enterSchoolCode.
  ///
  /// In en, this message translates to:
  /// **'Enter your school code.'**
  String get enterSchoolCode;

  /// No description provided for @continueButton.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueButton;

  /// No description provided for @email.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @verificationCode.
  ///
  /// In en, this message translates to:
  /// **'Verification code'**
  String get verificationCode;

  /// No description provided for @enterVerificationCode.
  ///
  /// In en, this message translates to:
  /// **'Enter the verification code.'**
  String get enterVerificationCode;

  /// No description provided for @emailCodeHint.
  ///
  /// In en, this message translates to:
  /// **'We emailed you a 6-digit code. It works for 10 minutes.'**
  String get emailCodeHint;

  /// No description provided for @authenticatorCodeHint.
  ///
  /// In en, this message translates to:
  /// **'Enter the code from your authenticator app, or a recovery code.'**
  String get authenticatorCodeHint;

  /// No description provided for @verifyAndSignIn.
  ///
  /// In en, this message translates to:
  /// **'Verify and sign in'**
  String get verifyAndSignIn;

  /// No description provided for @useAnotherAccount.
  ///
  /// In en, this message translates to:
  /// **'Use another account'**
  String get useAnotherAccount;

  /// No description provided for @resendCode.
  ///
  /// In en, this message translates to:
  /// **'Resend code'**
  String get resendCode;

  /// No description provided for @forgotPasswordQuestion.
  ///
  /// In en, this message translates to:
  /// **'Forgot password?'**
  String get forgotPasswordQuestion;

  /// No description provided for @forgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot password'**
  String get forgotPassword;

  /// No description provided for @forgotPasswordIntro.
  ///
  /// In en, this message translates to:
  /// **'Enter your email and we\'ll send you a link to choose a new password.'**
  String get forgotPasswordIntro;

  /// No description provided for @enterEmail.
  ///
  /// In en, this message translates to:
  /// **'Enter your email.'**
  String get enterEmail;

  /// No description provided for @sendResetLink.
  ///
  /// In en, this message translates to:
  /// **'Send reset link'**
  String get sendResetLink;

  /// No description provided for @checkYourEmail.
  ///
  /// In en, this message translates to:
  /// **'Check your email'**
  String get checkYourEmail;

  /// No description provided for @resetLinkSent.
  ///
  /// In en, this message translates to:
  /// **'If {email} has an account at your school, a reset link is on its way. Open it to choose a new password, then come back and sign in.'**
  String resetLinkSent(String email);

  /// No description provided for @backToSignIn.
  ///
  /// In en, this message translates to:
  /// **'Back to sign in'**
  String get backToSignIn;

  /// No description provided for @home.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get home;

  /// No description provided for @fees.
  ///
  /// In en, this message translates to:
  /// **'Fees'**
  String get fees;

  /// No description provided for @notifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notifications;

  /// No description provided for @studentRecordMissing.
  ///
  /// In en, this message translates to:
  /// **'Your student record isn\'t set up yet. Ask your school\'s admin office.'**
  String get studentRecordMissing;

  /// No description provided for @noChildrenLinkedHelp.
  ///
  /// In en, this message translates to:
  /// **'No children linked to your account yet. Ask your school\'s admin office to link you as a guardian.'**
  String get noChildrenLinkedHelp;

  /// No description provided for @noChildrenLinked.
  ///
  /// In en, this message translates to:
  /// **'No children linked to your account yet.'**
  String get noChildrenLinked;

  /// No description provided for @allChildren.
  ///
  /// In en, this message translates to:
  /// **'All children'**
  String get allChildren;

  /// No description provided for @childrenCount.
  ///
  /// In en, this message translates to:
  /// **'{count} children'**
  String childrenCount(String count);

  /// No description provided for @loadDetailsFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load your details.'**
  String get loadDetailsFailed;

  /// No description provided for @loadChildrenFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load your children.'**
  String get loadChildrenFailed;

  /// No description provided for @loadClassFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load your class.'**
  String get loadClassFailed;

  /// No description provided for @attendance.
  ///
  /// In en, this message translates to:
  /// **'Attendance'**
  String get attendance;

  /// No description provided for @homework.
  ///
  /// In en, this message translates to:
  /// **'Homework'**
  String get homework;

  /// No description provided for @results.
  ///
  /// In en, this message translates to:
  /// **'Results'**
  String get results;

  /// No description provided for @timetable.
  ///
  /// In en, this message translates to:
  /// **'Timetable'**
  String get timetable;

  /// No description provided for @notices.
  ///
  /// In en, this message translates to:
  /// **'Notices'**
  String get notices;

  /// No description provided for @leave.
  ///
  /// In en, this message translates to:
  /// **'Leave'**
  String get leave;

  /// No description provided for @calendar.
  ///
  /// In en, this message translates to:
  /// **'Calendar'**
  String get calendar;

  /// No description provided for @switchChild.
  ///
  /// In en, this message translates to:
  /// **'Switch child'**
  String get switchChild;

  /// No description provided for @myClass.
  ///
  /// In en, this message translates to:
  /// **'My class'**
  String get myClass;

  /// No description provided for @children.
  ///
  /// In en, this message translates to:
  /// **'Children'**
  String get children;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @dateFormat.
  ///
  /// In en, this message translates to:
  /// **'Date format'**
  String get dateFormat;

  /// No description provided for @dateFormatBs.
  ///
  /// In en, this message translates to:
  /// **'Bikram Sambat with AD'**
  String get dateFormatBs;

  /// No description provided for @dateFormatAd.
  ///
  /// In en, this message translates to:
  /// **'AD only'**
  String get dateFormatAd;

  /// No description provided for @signOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get signOut;

  /// No description provided for @loadAttendanceFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load attendance.'**
  String get loadAttendanceFailed;

  /// No description provided for @present.
  ///
  /// In en, this message translates to:
  /// **'Present'**
  String get present;

  /// No description provided for @absent.
  ///
  /// In en, this message translates to:
  /// **'Absent'**
  String get absent;

  /// No description provided for @lateLabel.
  ///
  /// In en, this message translates to:
  /// **'Late'**
  String get lateLabel;

  /// No description provided for @presentOfDays.
  ///
  /// In en, this message translates to:
  /// **'{present} of {total} days'**
  String presentOfDays(String present, String total);

  /// No description provided for @lateCount.
  ///
  /// In en, this message translates to:
  /// **'{count} late'**
  String lateCount(String count);

  /// No description provided for @noAttendance.
  ///
  /// In en, this message translates to:
  /// **'No attendance recorded this month.'**
  String get noAttendance;

  /// No description provided for @filterChecked.
  ///
  /// In en, this message translates to:
  /// **'Checked'**
  String get filterChecked;

  /// No description provided for @filterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get filterAll;

  /// No description provided for @loadHomeworkFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load homework.'**
  String get loadHomeworkFailed;

  /// No description provided for @dueOn.
  ///
  /// In en, this message translates to:
  /// **'Due {date}'**
  String dueOn(String date);

  /// No description provided for @teacherFeedback.
  ///
  /// In en, this message translates to:
  /// **'Teacher feedback'**
  String get teacherFeedback;

  /// No description provided for @grade.
  ///
  /// In en, this message translates to:
  /// **'Grade: {grade}'**
  String grade(String grade);

  /// No description provided for @noteToTeacher.
  ///
  /// In en, this message translates to:
  /// **'Note to teacher'**
  String get noteToTeacher;

  /// No description provided for @loadResultsFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load results.'**
  String get loadResultsFailed;

  /// No description provided for @noResults.
  ///
  /// In en, this message translates to:
  /// **'No published results yet.'**
  String get noResults;

  /// No description provided for @gpa.
  ///
  /// In en, this message translates to:
  /// **'GPA {gpa}'**
  String gpa(String gpa);

  /// No description provided for @rank.
  ///
  /// In en, this message translates to:
  /// **'Rank'**
  String get rank;

  /// No description provided for @percent.
  ///
  /// In en, this message translates to:
  /// **'Percent'**
  String get percent;

  /// No description provided for @loadTimetableFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load the timetable.'**
  String get loadTimetableFailed;

  /// No description provided for @noTimetable.
  ///
  /// In en, this message translates to:
  /// **'No timetable set yet.'**
  String get noTimetable;

  /// No description provided for @noClassesOn.
  ///
  /// In en, this message translates to:
  /// **'No classes on {day}.'**
  String noClassesOn(String day);

  /// No description provided for @breakLabel.
  ///
  /// In en, this message translates to:
  /// **'Break'**
  String get breakLabel;

  /// No description provided for @breakTime.
  ///
  /// In en, this message translates to:
  /// **'Break · {start} to {end}'**
  String breakTime(String start, String end);

  /// No description provided for @substitute.
  ///
  /// In en, this message translates to:
  /// **'{name} (substitute)'**
  String substitute(String name);

  /// No description provided for @sunday.
  ///
  /// In en, this message translates to:
  /// **'Sunday'**
  String get sunday;

  /// No description provided for @monday.
  ///
  /// In en, this message translates to:
  /// **'Monday'**
  String get monday;

  /// No description provided for @tuesday.
  ///
  /// In en, this message translates to:
  /// **'Tuesday'**
  String get tuesday;

  /// No description provided for @wednesday.
  ///
  /// In en, this message translates to:
  /// **'Wednesday'**
  String get wednesday;

  /// No description provided for @thursday.
  ///
  /// In en, this message translates to:
  /// **'Thursday'**
  String get thursday;

  /// No description provided for @friday.
  ///
  /// In en, this message translates to:
  /// **'Friday'**
  String get friday;

  /// No description provided for @saturday.
  ///
  /// In en, this message translates to:
  /// **'Saturday'**
  String get saturday;

  /// No description provided for @requestLeave.
  ///
  /// In en, this message translates to:
  /// **'Request leave'**
  String get requestLeave;

  /// No description provided for @forWhichChild.
  ///
  /// In en, this message translates to:
  /// **'For which child?'**
  String get forWhichChild;

  /// No description provided for @chooseChildForLeave.
  ///
  /// In en, this message translates to:
  /// **'Choose which child this leave is for.'**
  String get chooseChildForLeave;

  /// No description provided for @from.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get from;

  /// No description provided for @to.
  ///
  /// In en, this message translates to:
  /// **'To'**
  String get to;

  /// No description provided for @reason.
  ///
  /// In en, this message translates to:
  /// **'Reason'**
  String get reason;

  /// No description provided for @reasonSick.
  ///
  /// In en, this message translates to:
  /// **'Sick'**
  String get reasonSick;

  /// No description provided for @reasonFamily.
  ///
  /// In en, this message translates to:
  /// **'Family'**
  String get reasonFamily;

  /// No description provided for @reasonFestival.
  ///
  /// In en, this message translates to:
  /// **'Festival'**
  String get reasonFestival;

  /// No description provided for @reasonOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get reasonOther;

  /// No description provided for @note.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get note;

  /// No description provided for @leaveNoteHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Going to Pokhara for a family wedding.'**
  String get leaveNoteHint;

  /// No description provided for @sendRequest.
  ///
  /// In en, this message translates to:
  /// **'Send request'**
  String get sendRequest;

  /// No description provided for @leaveSent.
  ///
  /// In en, this message translates to:
  /// **'Leave request sent.'**
  String get leaveSent;

  /// No description provided for @leaveSendFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not send the request.'**
  String get leaveSendFailed;

  /// No description provided for @earlierRequests.
  ///
  /// In en, this message translates to:
  /// **'Earlier requests'**
  String get earlierRequests;

  /// No description provided for @noEarlierRequests.
  ///
  /// In en, this message translates to:
  /// **'No earlier requests.'**
  String get noEarlierRequests;

  /// No description provided for @loadEarlierRequestsFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load earlier requests.'**
  String get loadEarlierRequestsFailed;

  /// No description provided for @statusApproved.
  ///
  /// In en, this message translates to:
  /// **'Approved'**
  String get statusApproved;

  /// No description provided for @statusRejected.
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get statusRejected;

  /// No description provided for @statusPending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get statusPending;

  /// No description provided for @upcomingEvents.
  ///
  /// In en, this message translates to:
  /// **'Upcoming events'**
  String get upcomingEvents;

  /// No description provided for @seeAll.
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get seeAll;

  /// No description provided for @today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get today;

  /// No description provided for @allDay.
  ///
  /// In en, this message translates to:
  /// **'All day'**
  String get allDay;

  /// No description provided for @noEventsThisMonth.
  ///
  /// In en, this message translates to:
  /// **'No events this month.'**
  String get noEventsThisMonth;

  /// No description provided for @noEventsThisDay.
  ///
  /// In en, this message translates to:
  /// **'No events on this day.'**
  String get noEventsThisDay;

  /// No description provided for @loadEventsFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load events.'**
  String get loadEventsFailed;

  /// No description provided for @showWholeMonth.
  ///
  /// In en, this message translates to:
  /// **'Show whole month'**
  String get showWholeMonth;

  /// No description provided for @markAllRead.
  ///
  /// In en, this message translates to:
  /// **'Mark all as read'**
  String get markAllRead;

  /// No description provided for @noNotifications.
  ///
  /// In en, this message translates to:
  /// **'No notifications yet.'**
  String get noNotifications;

  /// No description provided for @noNotices.
  ///
  /// In en, this message translates to:
  /// **'No notices yet.'**
  String get noNotices;

  /// No description provided for @loadNotificationsFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load notifications.'**
  String get loadNotificationsFailed;

  /// No description provided for @loadOlder.
  ///
  /// In en, this message translates to:
  /// **'Load older'**
  String get loadOlder;

  /// No description provided for @couldNotMarkRead.
  ///
  /// In en, this message translates to:
  /// **'Could not mark as read.'**
  String get couldNotMarkRead;

  /// No description provided for @totalDue.
  ///
  /// In en, this message translates to:
  /// **'Total due'**
  String get totalDue;

  /// No description provided for @totalInvoiced.
  ///
  /// In en, this message translates to:
  /// **'Invoiced'**
  String get totalInvoiced;

  /// No description provided for @totalPaid.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get totalPaid;

  /// No description provided for @advanceBalance.
  ///
  /// In en, this message translates to:
  /// **'Advance balance'**
  String get advanceBalance;

  /// No description provided for @nothingDue.
  ///
  /// In en, this message translates to:
  /// **'Nothing due. Thank you!'**
  String get nothingDue;

  /// No description provided for @duesIncomplete.
  ///
  /// In en, this message translates to:
  /// **'Some dues could not be loaded, so this total may be too low. Pull down to try again.'**
  String get duesIncomplete;

  /// No description provided for @previousDue.
  ///
  /// In en, this message translates to:
  /// **'Previous due'**
  String get previousDue;

  /// No description provided for @invoices.
  ///
  /// In en, this message translates to:
  /// **'Invoices'**
  String get invoices;

  /// No description provided for @invoice.
  ///
  /// In en, this message translates to:
  /// **'Invoice'**
  String get invoice;

  /// No description provided for @noInvoices.
  ///
  /// In en, this message translates to:
  /// **'No invoices yet.'**
  String get noInvoices;

  /// No description provided for @loadFeesFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load fees.'**
  String get loadFeesFailed;

  /// No description provided for @issuedOn.
  ///
  /// In en, this message translates to:
  /// **'Issued {date}'**
  String issuedOn(String date);

  /// No description provided for @payBy.
  ///
  /// In en, this message translates to:
  /// **'Pay by {date}'**
  String payBy(String date);

  /// No description provided for @amountDue.
  ///
  /// In en, this message translates to:
  /// **'Due {amount}'**
  String amountDue(String amount);

  /// No description provided for @invoiceTotal.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get invoiceTotal;

  /// No description provided for @discount.
  ///
  /// In en, this message translates to:
  /// **'Discount'**
  String get discount;

  /// No description provided for @balanceDue.
  ///
  /// In en, this message translates to:
  /// **'Balance due'**
  String get balanceDue;

  /// No description provided for @payments.
  ///
  /// In en, this message translates to:
  /// **'Payments'**
  String get payments;

  /// No description provided for @noPayments.
  ///
  /// In en, this message translates to:
  /// **'No payments on this invoice yet.'**
  String get noPayments;

  /// No description provided for @loadPaymentsFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load payments.'**
  String get loadPaymentsFailed;

  /// No description provided for @receiptNumber.
  ///
  /// In en, this message translates to:
  /// **'Receipt {number}'**
  String receiptNumber(String number);

  /// No description provided for @openFromFees.
  ///
  /// In en, this message translates to:
  /// **'Open this from the Fees page.'**
  String get openFromFees;

  /// No description provided for @statusUnpaid.
  ///
  /// In en, this message translates to:
  /// **'Unpaid'**
  String get statusUnpaid;

  /// No description provided for @statusPartial.
  ///
  /// In en, this message translates to:
  /// **'Partly paid'**
  String get statusPartial;

  /// No description provided for @statusPaid.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get statusPaid;

  /// No description provided for @statusOverdue.
  ///
  /// In en, this message translates to:
  /// **'Overdue'**
  String get statusOverdue;

  /// No description provided for @statusCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get statusCancelled;

  /// No description provided for @exams.
  ///
  /// In en, this message translates to:
  /// **'Exams'**
  String get exams;

  /// No description provided for @noExams.
  ///
  /// In en, this message translates to:
  /// **'No exams yet.'**
  String get noExams;

  /// No description provided for @loadExamsFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load exams.'**
  String get loadExamsFailed;

  /// No description provided for @examUpcoming.
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get examUpcoming;

  /// No description provided for @examOngoing.
  ///
  /// In en, this message translates to:
  /// **'Ongoing'**
  String get examOngoing;

  /// No description provided for @examFinished.
  ///
  /// In en, this message translates to:
  /// **'Finished'**
  String get examFinished;

  /// No description provided for @noExamSchedule.
  ///
  /// In en, this message translates to:
  /// **'The timetable isn\'t ready yet.'**
  String get noExamSchedule;

  /// No description provided for @dateNotSet.
  ///
  /// In en, this message translates to:
  /// **'Date not set'**
  String get dateNotSet;

  /// No description provided for @examRoom.
  ///
  /// In en, this message translates to:
  /// **'Room: {venue}'**
  String examRoom(String venue);

  /// No description provided for @reportCard.
  ///
  /// In en, this message translates to:
  /// **'Report card'**
  String get reportCard;

  /// No description provided for @viewReportCard.
  ///
  /// In en, this message translates to:
  /// **'View report card'**
  String get viewReportCard;

  /// No description provided for @loadReportCardFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load the report card.'**
  String get loadReportCardFailed;

  /// No description provided for @reportCardUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The full report card isn\'t available for this exam. It is only shown for the current class, once results are published.'**
  String get reportCardUnavailable;

  /// No description provided for @subjectMarks.
  ///
  /// In en, this message translates to:
  /// **'Subjects'**
  String get subjectMarks;

  /// No description provided for @theoryMarks.
  ///
  /// In en, this message translates to:
  /// **'Theory {marks}'**
  String theoryMarks(String marks);

  /// No description provided for @practicalMarks.
  ///
  /// In en, this message translates to:
  /// **'Practical {marks}'**
  String practicalMarks(String marks);

  /// No description provided for @passMarks.
  ///
  /// In en, this message translates to:
  /// **'Pass {marks}'**
  String passMarks(String marks);

  /// No description provided for @resultLabel.
  ///
  /// In en, this message translates to:
  /// **'Result'**
  String get resultLabel;

  /// No description provided for @resultPass.
  ///
  /// In en, this message translates to:
  /// **'Pass'**
  String get resultPass;

  /// No description provided for @resultFail.
  ///
  /// In en, this message translates to:
  /// **'Fail'**
  String get resultFail;

  /// No description provided for @gradeLabel.
  ///
  /// In en, this message translates to:
  /// **'Grade'**
  String get gradeLabel;

  /// No description provided for @gpaLabel.
  ///
  /// In en, this message translates to:
  /// **'GPA'**
  String get gpaLabel;

  /// No description provided for @divisionLabel.
  ///
  /// In en, this message translates to:
  /// **'Division'**
  String get divisionLabel;

  /// No description provided for @rankOf.
  ///
  /// In en, this message translates to:
  /// **'{rank} of {total}'**
  String rankOf(String rank, String total);

  /// No description provided for @howFinalIsMade.
  ///
  /// In en, this message translates to:
  /// **'How the final result is made up'**
  String get howFinalIsMade;

  /// No description provided for @thisExam.
  ///
  /// In en, this message translates to:
  /// **'This exam'**
  String get thisExam;

  /// No description provided for @weight.
  ///
  /// In en, this message translates to:
  /// **'Weight {percent}'**
  String weight(String percent);

  /// No description provided for @welcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Every child, every school day, in one place'**
  String get welcomeTitle;

  /// No description provided for @welcomeBody.
  ///
  /// In en, this message translates to:
  /// **'Attendance, homework, results and fees for the whole family.'**
  String get welcomeBody;

  /// No description provided for @chooseLanguage.
  ///
  /// In en, this message translates to:
  /// **'Choose your language'**
  String get chooseLanguage;

  /// No description provided for @schoolPicture.
  ///
  /// In en, this message translates to:
  /// **'Three children walking to school in the morning'**
  String get schoolPicture;

  /// No description provided for @stepOf.
  ///
  /// In en, this message translates to:
  /// **'Step {step} of {total}'**
  String stepOf(String step, String total);

  /// No description provided for @roleTitle.
  ///
  /// In en, this message translates to:
  /// **'Who will use this phone?'**
  String get roleTitle;

  /// No description provided for @roleParent.
  ///
  /// In en, this message translates to:
  /// **'I\'m a parent'**
  String get roleParent;

  /// No description provided for @roleParentBody.
  ///
  /// In en, this message translates to:
  /// **'See all your children together, with their results, homework and fees.'**
  String get roleParentBody;

  /// No description provided for @roleStudent.
  ///
  /// In en, this message translates to:
  /// **'I\'m a student'**
  String get roleStudent;

  /// No description provided for @roleStudentBody.
  ///
  /// In en, this message translates to:
  /// **'See your own homework, timetable and results.'**
  String get roleStudentBody;

  /// No description provided for @signInAsParent.
  ///
  /// In en, this message translates to:
  /// **'Sign in as a parent'**
  String get signInAsParent;

  /// No description provided for @signInAsStudent.
  ///
  /// In en, this message translates to:
  /// **'Sign in as a student'**
  String get signInAsStudent;

  /// No description provided for @signInParentHint.
  ///
  /// In en, this message translates to:
  /// **'Use the email the school has on file for you.'**
  String get signInParentHint;

  /// No description provided for @signInStudentHint.
  ///
  /// In en, this message translates to:
  /// **'Use the email or username the school gave you.'**
  String get signInStudentHint;

  /// No description provided for @emailOrUsername.
  ///
  /// In en, this message translates to:
  /// **'Email or username'**
  String get emailOrUsername;

  /// No description provided for @enterLoginAndPassword.
  ///
  /// In en, this message translates to:
  /// **'Enter your email or username, and your password.'**
  String get enterLoginAndPassword;

  /// No description provided for @showPassword.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get showPassword;

  /// No description provided for @hidePassword.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get hidePassword;

  /// No description provided for @codeTitle.
  ///
  /// In en, this message translates to:
  /// **'Enter the 6-digit code'**
  String get codeTitle;

  /// No description provided for @codeLabel.
  ///
  /// In en, this message translates to:
  /// **'Code'**
  String get codeLabel;

  /// No description provided for @yourChildren.
  ///
  /// In en, this message translates to:
  /// **'Your children'**
  String get yourChildren;

  /// No description provided for @foundOneChild.
  ///
  /// In en, this message translates to:
  /// **'We found your child'**
  String get foundOneChild;

  /// No description provided for @foundChildren.
  ///
  /// In en, this message translates to:
  /// **'We found {count} children'**
  String foundChildren(String count);

  /// No description provided for @foundChildrenBody.
  ///
  /// In en, this message translates to:
  /// **'The school has linked them to your account.'**
  String get foundChildrenBody;

  /// No description provided for @yesMyChild.
  ///
  /// In en, this message translates to:
  /// **'Yes, this is my child'**
  String get yesMyChild;

  /// No description provided for @yesMyChildren.
  ///
  /// In en, this message translates to:
  /// **'Yes, these are my children'**
  String get yesMyChildren;

  /// No description provided for @somethingWrong.
  ///
  /// In en, this message translates to:
  /// **'Something is wrong'**
  String get somethingWrong;

  /// No description provided for @somethingWrongBody.
  ///
  /// In en, this message translates to:
  /// **'If a child is missing or shouldn\'t be here, ask the school office to correct it. You can keep using the app in the meantime.'**
  String get somethingWrongBody;

  /// No description provided for @ok.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get ok;

  /// No description provided for @alerts.
  ///
  /// In en, this message translates to:
  /// **'Alerts'**
  String get alerts;

  /// No description provided for @alertsTitle.
  ///
  /// In en, this message translates to:
  /// **'What should we tell you about?'**
  String get alertsTitle;

  /// No description provided for @alertsBody.
  ///
  /// In en, this message translates to:
  /// **'All of these are on for now.'**
  String get alertsBody;

  /// No description provided for @alertHomeworkBody.
  ///
  /// In en, this message translates to:
  /// **'New work and due dates'**
  String get alertHomeworkBody;

  /// No description provided for @alertResultsBody.
  ///
  /// In en, this message translates to:
  /// **'When a report card is published'**
  String get alertResultsBody;

  /// No description provided for @alertFeesBody.
  ///
  /// In en, this message translates to:
  /// **'New bills and payment receipts'**
  String get alertFeesBody;

  /// No description provided for @alertsComingSoon.
  ///
  /// In en, this message translates to:
  /// **'Turning single alerts off is coming soon. For now they all stay on.'**
  String get alertsComingSoon;

  /// No description provided for @openTheApp.
  ///
  /// In en, this message translates to:
  /// **'Open the app'**
  String get openTheApp;

  /// No description provided for @welcomeName.
  ///
  /// In en, this message translates to:
  /// **'Welcome, {name}'**
  String welcomeName(String name);

  /// No description provided for @academics.
  ///
  /// In en, this message translates to:
  /// **'Academics'**
  String get academics;

  /// No description provided for @academicsAttendance.
  ///
  /// In en, this message translates to:
  /// **'Days present, late and absent'**
  String get academicsAttendance;

  /// No description provided for @academicsHomework.
  ///
  /// In en, this message translates to:
  /// **'Work to do and work handed in'**
  String get academicsHomework;

  /// No description provided for @academicsResults.
  ///
  /// In en, this message translates to:
  /// **'Marks, grades and report cards'**
  String get academicsResults;

  /// No description provided for @academicsExams.
  ///
  /// In en, this message translates to:
  /// **'Exam dates and rooms'**
  String get academicsExams;

  /// No description provided for @academicsTimetable.
  ///
  /// In en, this message translates to:
  /// **'Classes for each day'**
  String get academicsTimetable;

  /// No description provided for @academicsLeave.
  ///
  /// In en, this message translates to:
  /// **'Ask for leave and see replies'**
  String get academicsLeave;

  /// No description provided for @profile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profile;

  /// No description provided for @filterPersonal.
  ///
  /// In en, this message translates to:
  /// **'Personal'**
  String get filterPersonal;

  /// No description provided for @noPersonal.
  ///
  /// In en, this message translates to:
  /// **'No personal notifications yet.'**
  String get noPersonal;

  /// No description provided for @previousMonth.
  ///
  /// In en, this message translates to:
  /// **'Previous month'**
  String get previousMonth;

  /// No description provided for @nextMonth.
  ///
  /// In en, this message translates to:
  /// **'Next month'**
  String get nextMonth;

  /// No description provided for @absentCount.
  ///
  /// In en, this message translates to:
  /// **'{count} absent'**
  String absentCount(String count);

  /// No description provided for @lateCounts.
  ///
  /// In en, this message translates to:
  /// **'Late days count as present.'**
  String get lateCounts;

  /// No description provided for @remarks.
  ///
  /// In en, this message translates to:
  /// **'Remarks'**
  String get remarks;

  /// No description provided for @openOnWebsite.
  ///
  /// In en, this message translates to:
  /// **'Open this one on the school\'s website.'**
  String get openOnWebsite;

  /// No description provided for @loadFileFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load this file.'**
  String get loadFileFailed;

  /// No description provided for @appLock.
  ///
  /// In en, this message translates to:
  /// **'Fingerprint or face unlock'**
  String get appLock;

  /// No description provided for @appLockBody.
  ///
  /// In en, this message translates to:
  /// **'Asked when the app is opened. The phone\'s own PIN also works.'**
  String get appLockBody;

  /// No description provided for @appLockReason.
  ///
  /// In en, this message translates to:
  /// **'Confirm it\'s you to open the app'**
  String get appLockReason;

  /// No description provided for @appLockFailed.
  ///
  /// In en, this message translates to:
  /// **'That didn\'t work, so nothing was changed.'**
  String get appLockFailed;

  /// No description provided for @appLocked.
  ///
  /// In en, this message translates to:
  /// **'The app is locked.'**
  String get appLocked;

  /// No description provided for @unlock.
  ///
  /// In en, this message translates to:
  /// **'Unlock'**
  String get unlock;

  /// No description provided for @dueToday.
  ///
  /// In en, this message translates to:
  /// **'Due today'**
  String get dueToday;

  /// No description provided for @dueTomorrow.
  ///
  /// In en, this message translates to:
  /// **'Due tomorrow'**
  String get dueTomorrow;

  /// No description provided for @wasDue.
  ///
  /// In en, this message translates to:
  /// **'Late, was due {date}'**
  String wasDue(String date);

  /// No description provided for @toDo.
  ///
  /// In en, this message translates to:
  /// **'To do'**
  String get toDo;

  /// No description provided for @handedIn.
  ///
  /// In en, this message translates to:
  /// **'Handed in'**
  String get handedIn;

  /// No description provided for @noHomeworkToDo.
  ///
  /// In en, this message translates to:
  /// **'No homework to do.'**
  String get noHomeworkToDo;

  /// No description provided for @noHomeworkHandedIn.
  ///
  /// In en, this message translates to:
  /// **'Nothing handed in yet.'**
  String get noHomeworkHandedIn;

  /// No description provided for @waitingToBeChecked.
  ///
  /// In en, this message translates to:
  /// **'Waiting to be checked'**
  String get waitingToBeChecked;

  /// No description provided for @homeworkGone.
  ///
  /// In en, this message translates to:
  /// **'This homework is no longer in the list.'**
  String get homeworkGone;

  /// No description provided for @fromTheTeacher.
  ///
  /// In en, this message translates to:
  /// **'From the teacher'**
  String get fromTheTeacher;

  /// No description provided for @handedInOn.
  ///
  /// In en, this message translates to:
  /// **'Handed in {date}'**
  String handedInOn(String date);

  /// No description provided for @handedInWork.
  ///
  /// In en, this message translates to:
  /// **'Work handed in'**
  String get handedInWork;

  /// No description provided for @handIn.
  ///
  /// In en, this message translates to:
  /// **'Hand in'**
  String get handIn;

  /// No description provided for @handInFromStudentAccount.
  ///
  /// In en, this message translates to:
  /// **'Work is handed in from the student\'s own account.'**
  String get handInFromStudentAccount;

  /// No description provided for @photoTooBig.
  ///
  /// In en, this message translates to:
  /// **'A photo was too big and was left out. The limit is 5 MB.'**
  String get photoTooBig;

  /// No description provided for @tooManyPhotos.
  ///
  /// In en, this message translates to:
  /// **'Only {count} photos can be added.'**
  String tooManyPhotos(String count);

  /// No description provided for @photosNotAllowed.
  ///
  /// In en, this message translates to:
  /// **'The app couldn\'t open your camera or photos. Allow it in the phone\'s settings.'**
  String get photosNotAllowed;

  /// No description provided for @handInEmpty.
  ///
  /// In en, this message translates to:
  /// **'Add a photo of your work, or write a note.'**
  String get handInEmpty;

  /// No description provided for @handInQuestion.
  ///
  /// In en, this message translates to:
  /// **'Hand in this homework?'**
  String get handInQuestion;

  /// No description provided for @handInOnce.
  ///
  /// In en, this message translates to:
  /// **'You can only hand it in once. You can\'t change it afterwards.'**
  String get handInOnce;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @handInSent.
  ///
  /// In en, this message translates to:
  /// **'Homework handed in.'**
  String get handInSent;

  /// No description provided for @takePhoto.
  ///
  /// In en, this message translates to:
  /// **'Take photo'**
  String get takePhoto;

  /// No description provided for @choosePhotos.
  ///
  /// In en, this message translates to:
  /// **'Choose photos'**
  String get choosePhotos;

  /// No description provided for @removePhoto.
  ///
  /// In en, this message translates to:
  /// **'Remove photo'**
  String get removePhoto;

  /// No description provided for @earlierExams.
  ///
  /// In en, this message translates to:
  /// **'Earlier exams'**
  String get earlierExams;

  /// No description provided for @marksOf.
  ///
  /// In en, this message translates to:
  /// **'{marks} of {total}'**
  String marksOf(String marks, String total);

  /// No description provided for @perChild.
  ///
  /// In en, this message translates to:
  /// **'For each child'**
  String get perChild;

  /// No description provided for @noFeesDue.
  ///
  /// In en, this message translates to:
  /// **'Nothing due'**
  String get noFeesDue;

  /// No description provided for @eventsThisMonth.
  ///
  /// In en, this message translates to:
  /// **'Events this month'**
  String get eventsThisMonth;

  /// No description provided for @compare.
  ///
  /// In en, this message translates to:
  /// **'Compare'**
  String get compare;

  /// No description provided for @compareChildren.
  ///
  /// In en, this message translates to:
  /// **'Compare children'**
  String get compareChildren;

  /// No description provided for @compareChildrenBody.
  ///
  /// In en, this message translates to:
  /// **'Attendance, results and homework side by side'**
  String get compareChildrenBody;

  /// No description provided for @compareResultsNote.
  ///
  /// In en, this message translates to:
  /// **'Each child\'s newest exam'**
  String get compareResultsNote;

  /// No description provided for @compareHomeworkNote.
  ///
  /// In en, this message translates to:
  /// **'Work handed in'**
  String get compareHomeworkNote;

  /// No description provided for @noHomeworkGiven.
  ///
  /// In en, this message translates to:
  /// **'No homework given yet.'**
  String get noHomeworkGiven;

  /// No description provided for @needsAttention.
  ///
  /// In en, this message translates to:
  /// **'Needs your attention'**
  String get needsAttention;

  /// No description provided for @nothingNeedsAttention.
  ///
  /// In en, this message translates to:
  /// **'Nothing needs you right now.'**
  String get nothingNeedsAttention;

  /// No description provided for @someNotLoaded.
  ///
  /// In en, this message translates to:
  /// **'Some details could not be loaded. Pull down to try again.'**
  String get someNotLoaded;

  /// No description provided for @absentToday.
  ///
  /// In en, this message translates to:
  /// **'Absent today'**
  String get absentToday;

  /// No description provided for @homeworkLate.
  ///
  /// In en, this message translates to:
  /// **'{count} homework late'**
  String homeworkLate(String count);

  /// No description provided for @homeworkSoon.
  ///
  /// In en, this message translates to:
  /// **'{count} homework due by tomorrow'**
  String homeworkSoon(String count);

  /// No description provided for @feesDueAmount.
  ///
  /// In en, this message translates to:
  /// **'Fees due: {amount}'**
  String feesDueAmount(String amount);

  /// No description provided for @homeworkToDo.
  ///
  /// In en, this message translates to:
  /// **'Homework to do'**
  String get homeworkToDo;

  /// No description provided for @feesDue.
  ///
  /// In en, this message translates to:
  /// **'Fees due'**
  String get feesDue;

  /// No description provided for @quickAccess.
  ///
  /// In en, this message translates to:
  /// **'Quick access'**
  String get quickAccess;

  /// No description provided for @todaysClasses.
  ///
  /// In en, this message translates to:
  /// **'Today\'s classes'**
  String get todaysClasses;

  /// No description provided for @classNow.
  ///
  /// In en, this message translates to:
  /// **'Class now'**
  String get classNow;

  /// No description provided for @nextClass.
  ///
  /// In en, this message translates to:
  /// **'Next class'**
  String get nextClass;

  /// No description provided for @noMoreClasses.
  ///
  /// In en, this message translates to:
  /// **'No more classes today'**
  String get noMoreClasses;

  /// No description provided for @allDone.
  ///
  /// In en, this message translates to:
  /// **'All done'**
  String get allDone;

  /// No description provided for @countToDo.
  ///
  /// In en, this message translates to:
  /// **'{count} to do'**
  String countToDo(String count);

  /// No description provided for @nextExam.
  ///
  /// In en, this message translates to:
  /// **'Next exam'**
  String get nextExam;

  /// No description provided for @examsGoingOn.
  ///
  /// In en, this message translates to:
  /// **'Exams now'**
  String get examsGoingOn;

  /// No description provided for @look.
  ///
  /// In en, this message translates to:
  /// **'Light or dark'**
  String get look;

  /// No description provided for @lookSameAsPhone.
  ///
  /// In en, this message translates to:
  /// **'Like phone'**
  String get lookSameAsPhone;

  /// No description provided for @lookLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get lookLight;

  /// No description provided for @lookDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get lookDark;

  /// No description provided for @pageOf.
  ///
  /// In en, this message translates to:
  /// **'Page {page} of {total}'**
  String pageOf(String page, String total);

  /// No description provided for @pdfUnreadable.
  ///
  /// In en, this message translates to:
  /// **'This PDF can\'t be opened here. It may be damaged or need a password.'**
  String get pdfUnreadable;

  /// No description provided for @addChild.
  ///
  /// In en, this message translates to:
  /// **'Add a child'**
  String get addChild;

  /// No description provided for @addChildBody.
  ///
  /// In en, this message translates to:
  /// **'Type the username your child signs in with. The school checks it, then adds your child to your account.'**
  String get addChildBody;

  /// No description provided for @childUsername.
  ///
  /// In en, this message translates to:
  /// **'Child\'s username'**
  String get childUsername;

  /// No description provided for @enterChildUsername.
  ///
  /// In en, this message translates to:
  /// **'Enter your child\'s username.'**
  String get enterChildUsername;

  /// No description provided for @yourRelation.
  ///
  /// In en, this message translates to:
  /// **'You are the child\'s'**
  String get yourRelation;

  /// No description provided for @relationFather.
  ///
  /// In en, this message translates to:
  /// **'Father'**
  String get relationFather;

  /// No description provided for @relationMother.
  ///
  /// In en, this message translates to:
  /// **'Mother'**
  String get relationMother;

  /// No description provided for @relationGuardian.
  ///
  /// In en, this message translates to:
  /// **'Guardian'**
  String get relationGuardian;

  /// No description provided for @sendToSchool.
  ///
  /// In en, this message translates to:
  /// **'Send to the school'**
  String get sendToSchool;

  /// No description provided for @childRequestSent.
  ///
  /// In en, this message translates to:
  /// **'Sent. You\'ll get a notification when the school answers.'**
  String get childRequestSent;

  /// No description provided for @cancelRequest.
  ///
  /// In en, this message translates to:
  /// **'Cancel request'**
  String get cancelRequest;

  /// No description provided for @schoolBus.
  ///
  /// In en, this message translates to:
  /// **'School bus'**
  String get schoolBus;

  /// No description provided for @schoolBusBody.
  ///
  /// In en, this message translates to:
  /// **'Where the bus is now'**
  String get schoolBusBody;

  /// No description provided for @notOnBus.
  ///
  /// In en, this message translates to:
  /// **'Not on a bus route'**
  String get notOnBus;

  /// No description provided for @notOnBusHelp.
  ///
  /// In en, this message translates to:
  /// **'The school hasn\'t put this student on a bus route. If that\'s wrong, ask the school office.'**
  String get notOnBusHelp;

  /// No description provided for @loadBusFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load the bus.'**
  String get loadBusFailed;

  /// No description provided for @busRoute.
  ///
  /// In en, this message translates to:
  /// **'Route'**
  String get busRoute;

  /// No description provided for @busStop.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get busStop;

  /// No description provided for @busDriver.
  ///
  /// In en, this message translates to:
  /// **'Driver'**
  String get busDriver;

  /// No description provided for @noBusOnRoute.
  ///
  /// In en, this message translates to:
  /// **'No bus has been set for this route yet.'**
  String get noBusOnRoute;

  /// No description provided for @busTrackingDown.
  ///
  /// In en, this message translates to:
  /// **'The bus location can\'t be reached right now. It will be tried again by itself.'**
  String get busTrackingDown;

  /// No description provided for @busNoTracker.
  ///
  /// In en, this message translates to:
  /// **'Location isn\'t available for this bus'**
  String get busNoTracker;

  /// No description provided for @busNoLocation.
  ///
  /// In en, this message translates to:
  /// **'No location yet'**
  String get busNoLocation;

  /// No description provided for @busMoving.
  ///
  /// In en, this message translates to:
  /// **'Moving, {speed} km/h'**
  String busMoving(String speed);

  /// No description provided for @busStopped.
  ///
  /// In en, this message translates to:
  /// **'Stopped'**
  String get busStopped;

  /// No description provided for @busSeenMinutes.
  ///
  /// In en, this message translates to:
  /// **'Last seen {count} min ago'**
  String busSeenMinutes(String count);

  /// No description provided for @busSeenHours.
  ///
  /// In en, this message translates to:
  /// **'Last seen {count} h ago'**
  String busSeenHours(String count);

  /// No description provided for @busSeenOn.
  ///
  /// In en, this message translates to:
  /// **'Last seen {date}'**
  String busSeenOn(String date);

  /// No description provided for @metres.
  ///
  /// In en, this message translates to:
  /// **'{count} m'**
  String metres(String count);

  /// No description provided for @kilometres.
  ///
  /// In en, this message translates to:
  /// **'{count} km'**
  String kilometres(String count);

  /// No description provided for @distanceFrom.
  ///
  /// In en, this message translates to:
  /// **'About {distance} from {place}'**
  String distanceFrom(String distance, String place);

  /// No description provided for @straightLine.
  ///
  /// In en, this message translates to:
  /// **'In a straight line. The road is longer.'**
  String get straightLine;

  /// No description provided for @showBus.
  ///
  /// In en, this message translates to:
  /// **'Show the bus'**
  String get showBus;

  /// No description provided for @showMe.
  ///
  /// In en, this message translates to:
  /// **'Show where I am'**
  String get showMe;

  /// No description provided for @youAreHere.
  ///
  /// In en, this message translates to:
  /// **'You are here'**
  String get youAreHere;

  /// No description provided for @locationOff.
  ///
  /// In en, this message translates to:
  /// **'Location is switched off on this phone.'**
  String get locationOff;

  /// No description provided for @locationRefused.
  ///
  /// In en, this message translates to:
  /// **'The app needs your permission to show where you are.'**
  String get locationRefused;

  /// No description provided for @locationBlocked.
  ///
  /// In en, this message translates to:
  /// **'The app is not allowed to use your location. You can allow it in Settings.'**
  String get locationBlocked;

  /// No description provided for @locationNotFound.
  ///
  /// In en, this message translates to:
  /// **'Could not find where you are. Please try again.'**
  String get locationNotFound;

  /// No description provided for @childrenHint.
  ///
  /// In en, this message translates to:
  /// **'Tap a name to show only that child on every page.'**
  String get childrenHint;

  /// No description provided for @showingNow.
  ///
  /// In en, this message translates to:
  /// **'Showing now'**
  String get showingNow;

  /// No description provided for @nowShowingAll.
  ///
  /// In en, this message translates to:
  /// **'Now showing all children'**
  String get nowShowingAll;

  /// No description provided for @nowShowing.
  ///
  /// In en, this message translates to:
  /// **'Now showing {name}'**
  String nowShowing(String name);

  /// No description provided for @appVersion.
  ///
  /// In en, this message translates to:
  /// **'Version {number}'**
  String appVersion(String number);

  /// No description provided for @calendarBs.
  ///
  /// In en, this message translates to:
  /// **'Nepali (BS)'**
  String get calendarBs;

  /// No description provided for @calendarAd.
  ///
  /// In en, this message translates to:
  /// **'English (AD)'**
  String get calendarAd;

  /// No description provided for @signOutQuestion.
  ///
  /// In en, this message translates to:
  /// **'Sign out?'**
  String get signOutQuestion;

  /// No description provided for @signOutBody.
  ///
  /// In en, this message translates to:
  /// **'You will need your password to sign in again.'**
  String get signOutBody;

  /// No description provided for @wasSignedOut.
  ///
  /// In en, this message translates to:
  /// **'You have been signed out. This can happen after your password is changed, or if you haven\'t used the app for a long time. Please sign in again.'**
  String get wasSignedOut;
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
      <String>['en', 'ne'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'ne':
      return AppLocalizationsNe();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
