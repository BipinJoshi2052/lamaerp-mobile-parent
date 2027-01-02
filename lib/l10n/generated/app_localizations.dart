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

  /// No description provided for @goToPage.
  ///
  /// In en, this message translates to:
  /// **'Go to {page}'**
  String goToPage(String page);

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

  /// No description provided for @staffAppNote.
  ///
  /// In en, this message translates to:
  /// **'For schools using LamaERP'**
  String get staffAppNote;

  /// No description provided for @staffWelcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Your classes, ready before the bell'**
  String get staffWelcomeTitle;

  /// No description provided for @staffWelcomeBody.
  ///
  /// In en, this message translates to:
  /// **'Attendance and homework for teachers and staff, even without internet.'**
  String get staffWelcomeBody;

  /// No description provided for @classroomPicture.
  ///
  /// In en, this message translates to:
  /// **'A teacher and three children in a classroom'**
  String get classroomPicture;

  /// No description provided for @staffOnly.
  ///
  /// In en, this message translates to:
  /// **'This app is for teachers and staff. Parents and students, please use your school\'s own app.'**
  String get staffOnly;

  /// No description provided for @staffSignInHint.
  ///
  /// In en, this message translates to:
  /// **'For teachers and staff. Use the email or username the school gave you.'**
  String get staffSignInHint;

  /// No description provided for @changeSchool.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get changeSchool;

  /// No description provided for @findYourSchool.
  ///
  /// In en, this message translates to:
  /// **'Find your school'**
  String get findYourSchool;

  /// No description provided for @schoolCodeHelp.
  ///
  /// In en, this message translates to:
  /// **'Type the school code. Your school office can give it to you.'**
  String get schoolCodeHelp;

  /// No description provided for @schoolCodeOnce.
  ///
  /// In en, this message translates to:
  /// **'You only do this once on this phone.'**
  String get schoolCodeOnce;

  /// No description provided for @findSchool.
  ///
  /// In en, this message translates to:
  /// **'Find school'**
  String get findSchool;

  /// No description provided for @isThisYourSchool.
  ///
  /// In en, this message translates to:
  /// **'Is this your school?'**
  String get isThisYourSchool;

  /// No description provided for @yesContinue.
  ///
  /// In en, this message translates to:
  /// **'Yes, continue'**
  String get yesContinue;

  /// No description provided for @noChangeCode.
  ///
  /// In en, this message translates to:
  /// **'No, change the code'**
  String get noChangeCode;

  /// No description provided for @classes.
  ///
  /// In en, this message translates to:
  /// **'Classes'**
  String get classes;

  /// No description provided for @myClasses.
  ///
  /// In en, this message translates to:
  /// **'My classes'**
  String get myClasses;

  /// No description provided for @myTimetable.
  ///
  /// In en, this message translates to:
  /// **'My timetable'**
  String get myTimetable;

  /// No description provided for @youAreClassTeacher.
  ///
  /// In en, this message translates to:
  /// **'You are the class teacher'**
  String get youAreClassTeacher;

  /// No description provided for @yourClass.
  ///
  /// In en, this message translates to:
  /// **'{room}, your class'**
  String yourClass(String room);

  /// No description provided for @noClassesGiven.
  ///
  /// In en, this message translates to:
  /// **'The school hasn\'t given you any classes yet. Please ask the school office.'**
  String get noClassesGiven;

  /// No description provided for @loadClassesFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load your classes.'**
  String get loadClassesFailed;

  /// No description provided for @loadStudentsFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load the students.'**
  String get loadStudentsFailed;

  /// No description provided for @noStudentsInClass.
  ///
  /// In en, this message translates to:
  /// **'There are no students in this class yet.'**
  String get noStudentsInClass;

  /// No description provided for @studentCount.
  ///
  /// In en, this message translates to:
  /// **'{count} students'**
  String studentCount(String count);

  /// No description provided for @rollNumber.
  ///
  /// In en, this message translates to:
  /// **'Roll {number}'**
  String rollNumber(String number);

  /// No description provided for @leaveToday.
  ///
  /// In en, this message translates to:
  /// **'Leave today'**
  String get leaveToday;

  /// No description provided for @onLeave.
  ///
  /// In en, this message translates to:
  /// **'on leave'**
  String get onLeave;

  /// No description provided for @takeAttendance.
  ///
  /// In en, this message translates to:
  /// **'Take attendance'**
  String get takeAttendance;

  /// No description provided for @seeAttendance.
  ///
  /// In en, this message translates to:
  /// **'See attendance'**
  String get seeAttendance;

  /// No description provided for @attendanceTaken.
  ///
  /// In en, this message translates to:
  /// **'Taken'**
  String get attendanceTaken;

  /// No description provided for @takenToday.
  ///
  /// In en, this message translates to:
  /// **'Taken today'**
  String get takenToday;

  /// No description provided for @notTakenToday.
  ///
  /// In en, this message translates to:
  /// **'Not taken today'**
  String get notTakenToday;

  /// No description provided for @onThisPhone.
  ///
  /// In en, this message translates to:
  /// **'On this phone'**
  String get onThisPhone;

  /// No description provided for @everyoneStartsPresent.
  ///
  /// In en, this message translates to:
  /// **'Everyone starts as present. Tap only those who are late or absent.'**
  String get everyoneStartsPresent;

  /// No description provided for @alreadyTaken.
  ///
  /// In en, this message translates to:
  /// **'This attendance is saved. You can still correct it.'**
  String get alreadyTaken;

  /// No description provided for @savedNotSent.
  ///
  /// In en, this message translates to:
  /// **'Saved on this phone, not sent yet'**
  String get savedNotSent;

  /// No description provided for @savedNotSentLong.
  ///
  /// In en, this message translates to:
  /// **'Saved on this phone, not sent yet. You can still correct it.'**
  String get savedNotSentLong;

  /// No description provided for @listFromAnotherDay.
  ///
  /// In en, this message translates to:
  /// **'This list was saved on another day, so leave and attendance for this day can\'t be shown.'**
  String get listFromAnotherDay;

  /// No description provided for @markP.
  ///
  /// In en, this message translates to:
  /// **'P'**
  String get markP;

  /// No description provided for @markL.
  ///
  /// In en, this message translates to:
  /// **'L'**
  String get markL;

  /// No description provided for @markA.
  ///
  /// In en, this message translates to:
  /// **'A'**
  String get markA;

  /// No description provided for @markCounts.
  ///
  /// In en, this message translates to:
  /// **'{present} present, {lateCount} late, {absent} absent'**
  String markCounts(String present, String lateCount, String absent);

  /// No description provided for @chooseDay.
  ///
  /// In en, this message translates to:
  /// **'Choose another day'**
  String get chooseDay;

  /// No description provided for @saveAttendance.
  ///
  /// In en, this message translates to:
  /// **'Save attendance'**
  String get saveAttendance;

  /// No description provided for @saveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save changes'**
  String get saveChanges;

  /// No description provided for @saveAttendanceFor.
  ///
  /// In en, this message translates to:
  /// **'Save attendance for {room}?'**
  String saveAttendanceFor(String room);

  /// No description provided for @familiesAreTold.
  ///
  /// In en, this message translates to:
  /// **'Families get a message in their app.'**
  String get familiesAreTold;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @attendanceSaved.
  ///
  /// In en, this message translates to:
  /// **'Attendance saved.'**
  String get attendanceSaved;

  /// No description provided for @savedOnPhoneMessage.
  ///
  /// In en, this message translates to:
  /// **'Saved on this phone. It is sent by itself when internet is back.'**
  String get savedOnPhoneMessage;

  /// No description provided for @leaveUnsavedTitle.
  ///
  /// In en, this message translates to:
  /// **'Leave without saving?'**
  String get leaveUnsavedTitle;

  /// No description provided for @leaveUnsavedBody.
  ///
  /// In en, this message translates to:
  /// **'What you marked on this page will be lost.'**
  String get leaveUnsavedBody;

  /// No description provided for @stay.
  ///
  /// In en, this message translates to:
  /// **'Stay'**
  String get stay;

  /// No description provided for @leaveWithoutSaving.
  ///
  /// In en, this message translates to:
  /// **'Leave'**
  String get leaveWithoutSaving;

  /// No description provided for @nextClassIn.
  ///
  /// In en, this message translates to:
  /// **'Next class, in {minutes} minutes'**
  String nextClassIn(String minutes);

  /// No description provided for @timeRange.
  ///
  /// In en, this message translates to:
  /// **'{start} to {end}'**
  String timeRange(String start, String end);

  /// No description provided for @allDoneForNow.
  ///
  /// In en, this message translates to:
  /// **'All done for now'**
  String get allDoneForNow;

  /// No description provided for @fullTimetable.
  ///
  /// In en, this message translates to:
  /// **'Full timetable'**
  String get fullTimetable;

  /// No description provided for @noTeacherTimetable.
  ///
  /// In en, this message translates to:
  /// **'There are no classes for you in the school\'s timetable yet.'**
  String get noTeacherTimetable;

  /// No description provided for @noClassesToday.
  ///
  /// In en, this message translates to:
  /// **'You have no classes today.'**
  String get noClassesToday;

  /// No description provided for @takenBy.
  ///
  /// In en, this message translates to:
  /// **'{name} takes this one'**
  String takenBy(String name);

  /// No description provided for @extraClass.
  ///
  /// In en, this message translates to:
  /// **'You take this one for another teacher'**
  String get extraClass;

  /// No description provided for @latestNotice.
  ///
  /// In en, this message translates to:
  /// **'Latest notice'**
  String get latestNotice;

  /// No description provided for @noInternet.
  ///
  /// In en, this message translates to:
  /// **'No internet'**
  String get noInternet;

  /// No description provided for @noInternetBody.
  ///
  /// In en, this message translates to:
  /// **'Keep working. Your work is saved on this phone and sent later.'**
  String get noInternetBody;

  /// No description provided for @offlineShort.
  ///
  /// In en, this message translates to:
  /// **'No internet. Attendance and giving homework still work.'**
  String get offlineShort;

  /// No description provided for @internetIsOn.
  ///
  /// In en, this message translates to:
  /// **'Internet is on'**
  String get internetIsOn;

  /// No description provided for @waitingToSend.
  ///
  /// In en, this message translates to:
  /// **'Waiting to send'**
  String get waitingToSend;

  /// No description provided for @waitingCount.
  ///
  /// In en, this message translates to:
  /// **'Waiting to send: {count}'**
  String waitingCount(String count);

  /// No description provided for @waitingByItself.
  ///
  /// In en, this message translates to:
  /// **'Sent by itself when internet is back'**
  String get waitingByItself;

  /// No description provided for @waitingNeedsYou.
  ///
  /// In en, this message translates to:
  /// **'Your decision is needed'**
  String get waitingNeedsYou;

  /// No description provided for @nothingWaiting.
  ///
  /// In en, this message translates to:
  /// **'Nothing is waiting'**
  String get nothingWaiting;

  /// No description provided for @statusWaiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting'**
  String get statusWaiting;

  /// No description provided for @statusSending.
  ///
  /// In en, this message translates to:
  /// **'Sending'**
  String get statusSending;

  /// No description provided for @statusChoose.
  ///
  /// In en, this message translates to:
  /// **'Please choose'**
  String get statusChoose;

  /// No description provided for @statusNotSent.
  ///
  /// In en, this message translates to:
  /// **'Not sent'**
  String get statusNotSent;

  /// No description provided for @savedAt.
  ///
  /// In en, this message translates to:
  /// **'Saved {time}'**
  String savedAt(String time);

  /// No description provided for @sendNow.
  ///
  /// In en, this message translates to:
  /// **'Send now'**
  String get sendNow;

  /// No description provided for @stillNoInternet.
  ///
  /// In en, this message translates to:
  /// **'Not everything could be sent. It is tried again by itself.'**
  String get stillNoInternet;

  /// No description provided for @everythingSent.
  ///
  /// In en, this message translates to:
  /// **'Everything is sent.'**
  String get everythingSent;

  /// No description provided for @keepAppInstalled.
  ///
  /// In en, this message translates to:
  /// **'Please don\'t remove the app while something is waiting.'**
  String get keepAppInstalled;

  /// No description provided for @correct.
  ///
  /// In en, this message translates to:
  /// **'Correct'**
  String get correct;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @deleteUnsentTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this?'**
  String get deleteUnsentTitle;

  /// No description provided for @deleteUnsentBody.
  ///
  /// In en, this message translates to:
  /// **'It was never sent to the school, so it can\'t be brought back.'**
  String get deleteUnsentBody;

  /// No description provided for @anotherTeacher.
  ///
  /// In en, this message translates to:
  /// **'Another teacher'**
  String get anotherTeacher;

  /// No description provided for @changedByOther.
  ///
  /// In en, this message translates to:
  /// **'{name} also saved attendance for this class. Please check the differences.'**
  String changedByOther(String name);

  /// No description provided for @compareAndChoose.
  ///
  /// In en, this message translates to:
  /// **'Compare and choose'**
  String get compareAndChoose;

  /// No description provided for @whichIsRight.
  ///
  /// In en, this message translates to:
  /// **'Which is right?'**
  String get whichIsRight;

  /// No description provided for @bothTook.
  ///
  /// In en, this message translates to:
  /// **'You and {name} both took attendance. For {count} students it is the same.'**
  String bothTook(String name, String count);

  /// No description provided for @bothTookSame.
  ///
  /// In en, this message translates to:
  /// **'You and {name} both took attendance, and it is the same for everyone.'**
  String bothTookSame(String name);

  /// No description provided for @you.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get you;

  /// No description provided for @useAllMine.
  ///
  /// In en, this message translates to:
  /// **'Use all mine'**
  String get useAllMine;

  /// No description provided for @useAllTheirs.
  ///
  /// In en, this message translates to:
  /// **'Use all theirs'**
  String get useAllTheirs;

  /// No description provided for @chooseMore.
  ///
  /// In en, this message translates to:
  /// **'Choose {count} more'**
  String chooseMore(String count);

  /// No description provided for @saveAndSend.
  ///
  /// In en, this message translates to:
  /// **'Save and send'**
  String get saveAndSend;

  /// No description provided for @giveHomework.
  ///
  /// In en, this message translates to:
  /// **'Give homework'**
  String get giveHomework;

  /// No description provided for @classLabel.
  ///
  /// In en, this message translates to:
  /// **'Class'**
  String get classLabel;

  /// No description provided for @subject.
  ///
  /// In en, this message translates to:
  /// **'Subject'**
  String get subject;

  /// No description provided for @homeworkTitle.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get homeworkTitle;

  /// No description provided for @homeworkTitleHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Questions 1 to 5, page 41'**
  String get homeworkTitleHint;

  /// No description provided for @whatToDo.
  ///
  /// In en, this message translates to:
  /// **'What to do (optional)'**
  String get whatToDo;

  /// No description provided for @handInBy.
  ///
  /// In en, this message translates to:
  /// **'Hand in by'**
  String get handInBy;

  /// No description provided for @chooseClass.
  ///
  /// In en, this message translates to:
  /// **'Choose a class.'**
  String get chooseClass;

  /// No description provided for @chooseSubject.
  ///
  /// In en, this message translates to:
  /// **'Choose a subject.'**
  String get chooseSubject;

  /// No description provided for @enterHomeworkTitle.
  ///
  /// In en, this message translates to:
  /// **'Write a title.'**
  String get enterHomeworkTitle;

  /// No description provided for @homeworkGiven.
  ///
  /// In en, this message translates to:
  /// **'Homework given.'**
  String get homeworkGiven;

  /// No description provided for @dueDatePassed.
  ///
  /// In en, this message translates to:
  /// **'The hand-in date has already passed. Please choose a new one.'**
  String get dueDatePassed;

  /// No description provided for @newDate.
  ///
  /// In en, this message translates to:
  /// **'New date'**
  String get newDate;

  /// No description provided for @handedInCount.
  ///
  /// In en, this message translates to:
  /// **'{count} handed in'**
  String handedInCount(String count);

  /// No description provided for @checkOnWebsite.
  ///
  /// In en, this message translates to:
  /// **'Handed-in work can be checked on the school\'s website for now. It is coming to this app.'**
  String get checkOnWebsite;

  /// No description provided for @offlineUse.
  ///
  /// In en, this message translates to:
  /// **'Offline use'**
  String get offlineUse;

  /// No description provided for @offlineUseBody.
  ///
  /// In en, this message translates to:
  /// **'What is saved on this phone'**
  String get offlineUseBody;

  /// No description provided for @offlineUseHelp.
  ///
  /// In en, this message translates to:
  /// **'The app saves your class lists on this phone each day you open it with internet.'**
  String get offlineUseHelp;

  /// No description provided for @savedOnPhoneTitle.
  ///
  /// In en, this message translates to:
  /// **'Saved on this phone'**
  String get savedOnPhoneTitle;

  /// No description provided for @notOnPhone.
  ///
  /// In en, this message translates to:
  /// **'Not on this phone'**
  String get notOnPhone;

  /// No description provided for @updateNow.
  ///
  /// In en, this message translates to:
  /// **'Update now'**
  String get updateNow;

  /// No description provided for @updateNeedsInternet.
  ///
  /// In en, this message translates to:
  /// **'Needs internet to update'**
  String get updateNeedsInternet;

  /// No description provided for @upToDate.
  ///
  /// In en, this message translates to:
  /// **'Everything is up to date.'**
  String get upToDate;

  /// No description provided for @updateFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not update everything. Please try again.'**
  String get updateFailed;

  /// No description provided for @keepDetailsSafe.
  ///
  /// In en, this message translates to:
  /// **'Keep student details safe'**
  String get keepDetailsSafe;

  /// No description provided for @keepDetailsSafeBody.
  ///
  /// In en, this message translates to:
  /// **'These lists are removed when you sign out, or after 7 days without internet. Work waiting to be sent stays. You can turn on the app lock in Profile.'**
  String get keepDetailsSafeBody;

  /// No description provided for @signOutWaiting.
  ///
  /// In en, this message translates to:
  /// **'Not sent yet: {count}. It stays on this phone and is sent when you sign in here again.'**
  String signOutWaiting(String count);

  /// No description provided for @fullScreenMap.
  ///
  /// In en, this message translates to:
  /// **'Full screen map'**
  String get fullScreenMap;

  /// No description provided for @sendLeaveQuestion.
  ///
  /// In en, this message translates to:
  /// **'Send this leave request?'**
  String get sendLeaveQuestion;

  /// No description provided for @sendIt.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get sendIt;

  /// No description provided for @leaveNoteRequired.
  ///
  /// In en, this message translates to:
  /// **'Please write a note, so the teacher knows why.'**
  String get leaveNoteRequired;

  /// No description provided for @lastSeenAt.
  ///
  /// In en, this message translates to:
  /// **'Last seen {when}'**
  String lastSeenAt(String when);

  /// No description provided for @schoolOnMap.
  ///
  /// In en, this message translates to:
  /// **'The school'**
  String get schoolOnMap;

  /// No description provided for @vehiclesHere.
  ///
  /// In en, this message translates to:
  /// **'{count} vehicles here'**
  String vehiclesHere(String count);

  /// No description provided for @fleet.
  ///
  /// In en, this message translates to:
  /// **'School vehicles'**
  String get fleet;

  /// No description provided for @fleetBody.
  ///
  /// In en, this message translates to:
  /// **'Where each vehicle is now'**
  String get fleetBody;

  /// No description provided for @vehicleMoving.
  ///
  /// In en, this message translates to:
  /// **'Moving'**
  String get vehicleMoving;

  /// No description provided for @vehicleIdle.
  ///
  /// In en, this message translates to:
  /// **'Idle'**
  String get vehicleIdle;

  /// No description provided for @vehicleOffline.
  ///
  /// In en, this message translates to:
  /// **'Offline'**
  String get vehicleOffline;

  /// No description provided for @noVehicles.
  ///
  /// In en, this message translates to:
  /// **'The school hasn\'t added any active vehicles yet.'**
  String get noVehicles;

  /// No description provided for @loadFleetFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load the vehicles.'**
  String get loadFleetFailed;

  /// No description provided for @fleetNotAllowed.
  ///
  /// In en, this message translates to:
  /// **'Only staff who may view vehicles can open this page.'**
  String get fleetNotAllowed;

  /// No description provided for @fleetNoTracking.
  ///
  /// In en, this message translates to:
  /// **'Live tracking isn\'t set up for this school yet.'**
  String get fleetNoTracking;

  /// No description provided for @vehicleSpeed.
  ///
  /// In en, this message translates to:
  /// **'Speed'**
  String get vehicleSpeed;

  /// No description provided for @vehiclePlate.
  ///
  /// In en, this message translates to:
  /// **'Number plate'**
  String get vehiclePlate;

  /// No description provided for @kmPerHour.
  ///
  /// In en, this message translates to:
  /// **'{speed} km/h'**
  String kmPerHour(String speed);

  /// No description provided for @lastSeen.
  ///
  /// In en, this message translates to:
  /// **'Last seen'**
  String get lastSeen;

  /// No description provided for @closeDetails.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get closeDetails;

  /// No description provided for @followVehicle.
  ///
  /// In en, this message translates to:
  /// **'Show on the map'**
  String get followVehicle;

  /// No description provided for @hideList.
  ///
  /// In en, this message translates to:
  /// **'Bigger map'**
  String get hideList;

  /// No description provided for @showList.
  ///
  /// In en, this message translates to:
  /// **'Show the list'**
  String get showList;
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
