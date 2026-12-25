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

  /// No description provided for @splashTagline.
  ///
  /// In en, this message translates to:
  /// **'For students, parents and teachers'**
  String get splashTagline;

  /// No description provided for @splashCredit.
  ///
  /// In en, this message translates to:
  /// **'Software Shark Tech · Made in Nepal'**
  String get splashCredit;

  /// No description provided for @onboardingTitle1.
  ///
  /// In en, this message translates to:
  /// **'Know what happened\nat school today'**
  String get onboardingTitle1;

  /// No description provided for @onboardingBody1.
  ///
  /// In en, this message translates to:
  /// **'Attendance, homework and results in one place.'**
  String get onboardingBody1;

  /// No description provided for @onboardingTitle2.
  ///
  /// In en, this message translates to:
  /// **'Homework and results,\nas soon as they\'re ready'**
  String get onboardingTitle2;

  /// No description provided for @onboardingBody2.
  ///
  /// In en, this message translates to:
  /// **'Get notified the moment a teacher posts homework, marks a result, or sends a notice.'**
  String get onboardingBody2;

  /// No description provided for @onboardingTitle3.
  ///
  /// In en, this message translates to:
  /// **'One app for every child'**
  String get onboardingTitle3;

  /// No description provided for @onboardingBody3.
  ///
  /// In en, this message translates to:
  /// **'Switch between your children in a tap — attendance, fees and homework, all kept separate.'**
  String get onboardingBody3;

  /// No description provided for @skip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get skip;

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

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

  /// No description provided for @signInIntro.
  ///
  /// In en, this message translates to:
  /// **'Students, parents and teachers use the same app. We show the right screens for you.'**
  String get signInIntro;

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

  /// No description provided for @change.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get change;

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

  /// No description provided for @enterEmailAndPassword.
  ///
  /// In en, this message translates to:
  /// **'Enter your email and password.'**
  String get enterEmailAndPassword;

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

  /// No description provided for @messages.
  ///
  /// In en, this message translates to:
  /// **'Messages'**
  String get messages;

  /// No description provided for @menu.
  ///
  /// In en, this message translates to:
  /// **'Menu'**
  String get menu;

  /// No description provided for @account.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get account;

  /// No description provided for @messagesSoon.
  ///
  /// In en, this message translates to:
  /// **'Teacher-parent messaging isn\'t wired up yet.'**
  String get messagesSoon;

  /// No description provided for @comingSoon.
  ///
  /// In en, this message translates to:
  /// **'{feature} is coming soon'**
  String comingSoon(String feature);

  /// No description provided for @comingSoonBody.
  ///
  /// In en, this message translates to:
  /// **'We\'re still building this. Check back soon.'**
  String get comingSoonBody;

  /// No description provided for @namaste.
  ///
  /// In en, this message translates to:
  /// **'Namaste, {name}'**
  String namaste(String name);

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

  /// No description provided for @pullToRetry.
  ///
  /// In en, this message translates to:
  /// **'Pull down to try again.'**
  String get pullToRetry;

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

  /// No description provided for @bus.
  ///
  /// In en, this message translates to:
  /// **'Bus'**
  String get bus;

  /// No description provided for @schoolBus.
  ///
  /// In en, this message translates to:
  /// **'School bus'**
  String get schoolBus;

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

  /// No description provided for @more.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get more;

  /// No description provided for @libraryLabel.
  ///
  /// In en, this message translates to:
  /// **'Library'**
  String get libraryLabel;

  /// No description provided for @documents.
  ///
  /// In en, this message translates to:
  /// **'Documents'**
  String get documents;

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

  /// No description provided for @filterDue.
  ///
  /// In en, this message translates to:
  /// **'Due'**
  String get filterDue;

  /// No description provided for @filterSubmitted.
  ///
  /// In en, this message translates to:
  /// **'Submitted'**
  String get filterSubmitted;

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

  /// No description provided for @nothingHere.
  ///
  /// In en, this message translates to:
  /// **'Nothing here.'**
  String get nothingHere;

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

  /// No description provided for @openFromHomeworkList.
  ///
  /// In en, this message translates to:
  /// **'Open this from the homework list.'**
  String get openFromHomeworkList;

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

  /// No description provided for @marks.
  ///
  /// In en, this message translates to:
  /// **'Marks'**
  String get marks;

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

  /// No description provided for @loadStudentFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load the student. Go back and try again.'**
  String get loadStudentFailed;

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
