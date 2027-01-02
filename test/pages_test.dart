import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lamaerp_mobile_parent/core/files/attachments.dart';
import 'package:lamaerp_mobile_parent/core/files/pdf_screen.dart';
import 'package:lamaerp_mobile_parent/core/location/my_location.dart';
import 'package:lamaerp_mobile_parent/core/network/api_client.dart';
import 'package:lamaerp_mobile_parent/core/network/api_result.dart';
import 'package:lamaerp_mobile_parent/core/network/providers.dart';
import 'package:lamaerp_mobile_parent/core/theme/app_theme.dart';
import 'package:lamaerp_mobile_parent/features/academics/academics_tab.dart';
import 'package:lamaerp_mobile_parent/features/account/account_tab.dart';
import 'package:lamaerp_mobile_parent/features/add_child/add_child_screen.dart';
import 'package:lamaerp_mobile_parent/features/attendance/attendance_screen.dart';
import 'package:lamaerp_mobile_parent/features/bus/bus_data.dart';
import 'package:lamaerp_mobile_parent/features/bus/bus_screen.dart';
import 'package:lamaerp_mobile_parent/features/calendar/calendar_screen.dart';
import 'package:lamaerp_mobile_parent/features/compare/compare_screen.dart';
import 'package:lamaerp_mobile_parent/features/exams/exams_screen.dart';
import 'package:lamaerp_mobile_parent/features/exams/report_card_screen.dart';
import 'package:lamaerp_mobile_parent/features/fees/fees_tab.dart';
import 'package:lamaerp_mobile_parent/features/home/application/home_providers.dart';
import 'package:lamaerp_mobile_parent/features/home/presentation/home_tab.dart';
import 'package:lamaerp_mobile_parent/features/homework/homework_detail_screen.dart';
import 'package:lamaerp_mobile_parent/features/homework/homework_list_screen.dart';
import 'package:lamaerp_mobile_parent/features/leave/leave_screen.dart';
import 'package:lamaerp_mobile_parent/features/notifications/notifications_screen.dart';
import 'package:lamaerp_mobile_parent/features/results/results_screen.dart';
import 'package:lamaerp_mobile_parent/features/timetable/timetable_screen.dart';
import 'package:lamaerp_mobile_parent/l10n/l10n.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Every page, on a small phone, in both languages, with one child and with several. Text that
/// doesn't fit fails these tests by itself: Flutter reports an overflow as an error.
void main() {
  setUpAll(() async {
    for (final (family, file) in [('Urbanist', 'Urbanist-SemiBold'), ('Mukta', 'Mukta-SemiBold')]) {
      await (FontLoader(family)..addFont(rootBundle.load('assets/fonts/$file.ttf'))).load();
    }
  });

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({});
  });

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 12; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<_FakeApi> open(
    WidgetTester tester,
    Widget page, {
    String language = 'en',
    int children = 2,
    bool student = false,
    Set<String> failing = const {},
    MyLocation me = const MyLocation.at(27.72, 85.34),
  }) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 640);
    addTearDown(tester.view.reset);
    final api = _FakeApi(children: children, failing: failing);
    await tester.pumpWidget(ProviderScope(
      overrides: [
        apiClientProvider.overrideWithValue(api),
        sessionUserIdProvider.overrideWithValue('me'),
        isStudentProvider.overrideWithValue(student),
        mapPicturesProvider.overrideWithValue(false),
        findMeProvider.overrideWithValue(() async => me),
      ],
      child: MaterialApp(
        theme: AppTheme.current(),
        locale: Locale(language),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(body: page),
      ),
    ));
    await settle(tester);
    return api;
  }

  /// The lower part of a page is only built, and so only checked, once it is scrolled to.
  Future<void> scrollThrough(WidgetTester tester) async {
    for (var i = 0; i < 8; i++) {
      await tester.drag(find.byType(ListView).first, const Offset(0, -450));
      await settle(tester);
    }
  }

  final pages = <String, Widget>{
    'home': const HomeTab(),
    'academics': const AcademicsTab(),
    'attendance': const AttendanceScreen(),
    'homework': const HomeworkListScreen(),
    'homework detail': const HomeworkDetailScreen(studentUserId: 'u1', homeworkId: 'h3'),
    'results': const ResultsScreen(),
    'exams': const ExamsScreen(),
    'report card': const ReportCardScreen(studentUserId: 'u1', examId: 'e1'),
    'timetable': const TimetableScreen(),
    'fees': const FeesTab(),
    'leave': const LeaveScreen(),
    'calendar': const CalendarScreen(),
    'notifications': const NotificationsScreen(),
    'compare': const CompareScreen(),
    'bus': const BusScreen(),
    'add child': const AddChildScreen(),
    'profile': const AccountTab(),
  };
  for (final MapEntry(key: name, value: page) in pages.entries) {
    testWidgets('$name fits a small phone', (tester) async {
      for (final language in ['en', 'ne']) {
        for (final children in [1, 3]) {
          await open(tester, page, language: language, children: children);
          await scrollThrough(tester);
          await tester.pumpWidget(const SizedBox());
        }
      }
    });
  }

  final l10n = lookupAppLocalizations(const Locale('en'));

  testWidgets('home: what needs attention, then one child after a tap', (tester) async {
    await open(tester, const HomeTab());
    expect(find.text(l10n.needsAttention), findsOneWidget);
    expect(find.text(l10n.homeworkLate('1')), findsNWidgets(2));
    expect(find.text(l10n.feesDueAmount('Rs. 1,500')), findsWidgets);

    final card = find.text('Aarav Shrestha');
    await tester.scrollUntilVisible(card, 200, scrollable: find.byType(Scrollable).first);
    await settle(tester);
    await tester.tap(card);
    await settle(tester);
    await tester.scrollUntilVisible(find.text(l10n.quickAccess), 200, scrollable: find.byType(Scrollable).first);
    expect(find.text('Sara Shrestha'), findsNothing);
  });

  testWidgets('home never says all is well when fees could not be loaded', (tester) async {
    await open(tester, const HomeTab(), children: 1, failing: {'/api/fees/fee-invoices', '/api/homework/student/u1'});
    expect(find.text(l10n.someNotLoaded), findsOneWidget);
    expect(find.text(l10n.nothingNeedsAttention), findsNothing);
  });

  testWidgets('the family total is hidden when one child\'s fees are missing', (tester) async {
    await open(tester, const FeesTab(), failing: {'/api/fees/fee-invoices'});
    expect(find.text(l10n.totalDue), findsNothing);
    expect(find.text(l10n.loadFeesFailed), findsWidgets);
  });

  testWidgets('bus: live position and distance, and a child without a bus', (tester) async {
    await open(tester, const BusScreen(), children: 1);
    await tester.scrollUntilVisible(find.text(l10n.busMoving('32')), 200, scrollable: find.byType(Scrollable).first);
    expect(find.text(l10n.distanceFrom(l10n.kilometres('2.1'), 'Chabahil Chowk')), findsOneWidget);
    await tester.pumpWidget(const SizedBox());

    await open(tester, const BusScreen(), children: 2);
    expect(find.text(l10n.notOnBus), findsOneWidget);
  });

  testWidgets('bus map: one button for the bus, one for the parent', (tester) async {
    Future<void> tapMe() async {
      final button = find.byTooltip(l10n.showMe);
      await tester.scrollUntilVisible(button, 200, scrollable: find.byType(Scrollable).first);
      await tester.ensureVisible(button);
      await settle(tester);
      await tester.tap(button);
      await settle(tester);
    }

    await open(tester, const BusScreen(), children: 1);
    await tapMe();
    final me = find.byWidgetPredicate((w) => w is Semantics && w.properties.label == l10n.youAreHere);
    expect(me, findsOneWidget);
    // Markers outside the picture aren't drawn, so finding both means both are in view.
    final bus = find.byWidgetPredicate((w) => w is Semantics && w.properties.label == 'Bus 2');
    expect(bus, findsOneWidget);
    await tester.tap(find.byTooltip(l10n.showBus));
    await settle(tester);
    expect(bus, findsOneWidget);
    expect(me, findsOneWidget);
    // Again: close to the bus alone.
    await tester.tap(find.byTooltip(l10n.showBus));
    await settle(tester);
    expect(bus, findsOneWidget);
    expect(me, findsNothing);
    await tester.pumpWidget(const SizedBox());

    await open(tester, const BusScreen(), children: 1, me: const MyLocation.unknown(LocationProblem.blocked));
    await tapMe();
    expect(find.text(l10n.locationBlocked), findsOneWidget);
  });

  testWidgets('bus map: opens on the whole screen and comes back', (tester) async {
    await open(tester, const BusScreen(), children: 1);
    final button = find.byTooltip(l10n.fullScreenMap);
    await tester.scrollUntilVisible(button, 200, scrollable: find.byType(Scrollable).first);
    await tester.ensureVisible(button);
    await settle(tester);
    await tester.tap(button);
    await settle(tester);
    expect(button, findsNothing);
    expect(find.byWidgetPredicate((w) => w is Semantics && w.properties.label == 'Bus 2'), findsOneWidget);
    expect(find.textContaining(l10n.busMoving('32')), findsOneWidget);
    await tester.tap(find.byTooltip('Back'));
    await settle(tester);
    expect(button, findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('leave: a note is needed, and it is only sent after a yes', (tester) async {
    final api = await open(tester, const LeaveScreen(), children: 1);
    Iterable<(String, Object?)> sent() => api.posted.where((p) => p.$1 == '/api/leave-notes');
    Future<void> send() async {
      final button = find.text(l10n.sendRequest);
      await tester.scrollUntilVisible(button, 200, scrollable: find.byType(Scrollable).first);
      await tester.ensureVisible(button);
      await settle(tester);
      await tester.tap(button);
      await settle(tester);
    }

    await send();
    expect(find.text(l10n.leaveNoteRequired), findsOneWidget);
    expect(find.text(l10n.sendLeaveQuestion), findsNothing);

    await tester.enterText(find.byType(TextField), 'Has a fever');
    await send();
    expect(find.text(l10n.sendLeaveQuestion), findsOneWidget);
    await tester.tap(find.text(l10n.cancel));
    await settle(tester);
    expect(sent(), isEmpty);

    await send();
    await tester.tap(find.text(l10n.sendIt));
    await settle(tester);
    expect((sent().single.$2 as Map)['Message'], 'Has a fever');
  });

  testWidgets('profile: choosing a child says so and marks it', (tester) async {
    await open(tester, const AccountTab());
    final row = find.text('Sara Shrestha');
    await tester.ensureVisible(row);
    await settle(tester);
    await tester.tap(row);
    await settle(tester);
    expect(find.text(l10n.nowShowing('Sara Shrestha')), findsOneWidget);
    final tile = find.ancestor(of: row, matching: find.byType(ListTile));
    expect(find.descendant(of: tile, matching: find.byIcon(Icons.check_circle_rounded)), findsOneWidget);
    expect(find.byIcon(Icons.check_circle_rounded), findsOneWidget);
  });

  testWidgets('signing out asks first', (tester) async {
    await open(tester, const AccountTab());
    final button = find.text(l10n.signOut);
    await tester.scrollUntilVisible(button, 200, scrollable: find.byType(Scrollable).first);
    await tester.tap(button);
    await settle(tester);
    expect(find.text(l10n.signOutQuestion), findsOneWidget);
    await tester.tap(find.text(l10n.cancel));
    await settle(tester);
    expect(find.text(l10n.signOutQuestion), findsNothing);
  });

  testWidgets('a notice shows its picture, which opens full screen', (tester) async {
    await open(tester, const NotificationsScreen());
    await tester.tap(find.text('School closed on Sunday'));
    await settle(tester);
    expect(find.text('Rules.pdf'), findsOneWidget);
    await tester.tap(find.byType(BigPicture));
    await settle(tester);
    expect(find.byType(InteractiveViewer), findsOneWidget);
  });

  testWidgets('add a child: asks for a username before sending anything', (tester) async {
    final api = await open(tester, const AddChildScreen());
    Future<void> send() async {
      await tester.ensureVisible(find.text(l10n.sendToSchool));
      await settle(tester);
      await tester.tap(find.text(l10n.sendToSchool));
      await settle(tester);
    }

    await send();
    expect(find.text(l10n.enterChildUsername), findsOneWidget);
    expect(api.posted, isEmpty);

    await tester.enterText(find.byType(TextField), ' sita-2083-0142 ');
    await send();
    final (path, body) = api.posted.single;
    expect(path, '/api/sis/guardians/me/child-requests');
    expect((body as Map)['Username'], 'sita-2083-0142');
  });

  testWidgets('pdf: shows its pages, and says so when it cannot be read', (tester) async {
    const channel = MethodChannel('lamaerp/pdf');
    final messenger = tester.binding.defaultBinaryMessenger;
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
    messenger.setMockMethodCallHandler(channel, (call) async {
      if (call.method == 'open') return {'id': 1, 'shapes': <double>[1.414, 0.7]};
      return call.method == 'draw' ? throw PlatformException(code: 'pdf') : null;
    });
    await open(tester, const PdfScreen(name: 'Worksheet.pdf', url: '/api/files/1/original'));
    expect(find.text(l10n.pageOf('1', '2')), findsOneWidget);
    await tester.pumpWidget(const SizedBox());

    messenger.setMockMethodCallHandler(channel, (call) async => throw PlatformException(code: 'pdf'));
    await open(tester, const PdfScreen(name: 'Locked.pdf', url: '/api/files/2/original'));
    expect(find.text(l10n.pdfUnreadable), findsOneWidget);
  });

  testWidgets('homework is handed in only after the student confirms', (tester) async {
    final api = await open(
      tester,
      const HomeworkDetailScreen(studentUserId: 'u1', homeworkId: 'h1'),
      children: 1,
      student: true,
    );
    Future<void> tapHandIn() async {
      final button = find.widgetWithText(ElevatedButton, l10n.handIn);
      await tester.ensureVisible(button);
      await settle(tester);
      await tester.tap(button);
      await settle(tester);
    }

    await tester.scrollUntilVisible(find.byType(TextField), 200, scrollable: find.byType(Scrollable).first);
    await tapHandIn();
    expect(find.text(l10n.handInEmpty), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'Page 12 is done');
    await tapHandIn();
    expect(find.text(l10n.handInOnce), findsOneWidget);
    expect(api.posted, isEmpty);

    await tester.tap(find.widgetWithText(TextButton, l10n.handIn));
    await settle(tester);
    final (path, body) = api.posted.single;
    expect(path, '/api/homework/submit');
    expect((body as Map)['StudentComments'], 'Page 12 is done');
    expect(body['AttachmentIds'], isEmpty);
  });
}

/// Answers with made-up data in the server's own shapes.
class _FakeApi extends ApiClient {
  final int children;
  final Set<String> failing;
  final posted = <(String, Object?)>[];
  _FakeApi({required this.children, required this.failing}) : super(l10n: () => lookupAppLocalizations(const Locale('en')));

  @override
  Future<ApiResult<T>> get<T>(
    String path, {
    Map<String, dynamic>? query,
    bool requireAuth = true,
    String? tenantIdOverride,
    T Function(dynamic json)? fromData,
  }) async {
    if (failing.contains(path)) return ApiResult.failure('No connection.');
    if (path == '/api/transportation/bus/u2') return ApiResult.failure('Not on a route.', statusCode: 404);
    final data = _answer(path, query ?? const {});
    return ApiResult.success(fromData != null ? fromData(data) : data as T, statusCode: 200);
  }

  @override
  Future<ApiResult<T>> post<T>(
    String path, {
    Object? body,
    bool requireAuth = true,
    String? tenantIdOverride,
    T Function(dynamic json)? fromData,
  }) async {
    posted.add((path, body));
    return ApiResult.success(null as T, statusCode: 200);
  }

  @override
  Future<Uint8List?> getBytes(String path) async => Uint8List.fromList([1]);

  static String _day(int fromToday) {
    final now = DateTime.now();
    return DateTime.utc(now.year, now.month, now.day + fromToday).toIso8601String();
  }

  Object? _answer(String path, Map<String, dynamic> query) {
    const names = ['Aarav Shrestha', 'Sara Shrestha', 'Prabhatkumar Bahadur Shrestha'];
    if (path == '/api/sis/guardians/me/students') {
      return [
        for (var i = 1; i <= children; i++)
          {
            'studentId': 's$i', 'studentUserId': 'u$i', 'studentName': names[i - 1], 'classId': 'c$i',
            'className': 'Grade ${i + 3}', 'sectionName': 'A', 'gender': i.isOdd ? 'Male' : 'Female',
          },
      ];
    }
    if (path.startsWith('/api/attendance/')) {
      final days = DateTime.utc(query['year'] as int, (query['month'] as int) + 1, 0).day;
      return {
        'records': [
          for (var d = 1; d <= days; d++)
            {
              'date': DateTime.utc(query['year'] as int, query['month'] as int, d).toIso8601String(),
              'status': d % 9 == 0 ? 0 : (d % 7 == 0 ? 2 : 1),
              'remarks': d == 9 ? 'Went home early with a fever' : null,
            },
        ],
      };
    }
    if (path.startsWith('/api/homework/')) {
      Map<String, Object?> item(String id, String title, int due, {bool done = false, String? grade}) => {
            'homeworkId': id, 'homeworkTitle': title, 'subjectName': 'Social Studies', 'dueDate': _day(due),
            'submittedAt': done ? _day(due) : null, 'grade': grade, 'description': 'Read chapter four, then answer every question.',
            'remarks': grade == null ? null : '{"comments": [{"date": "2026-12-20", "text": "Neat work", "teacherName": "Sita Rai"}]}', 'studentComments': done ? 'Finished' : null,
          };
      return [
        item('h1', 'Draw the map of Nepal and mark all seven provinces', 1),
        item('h2', 'Exercise 5.2', -3),
        item('h3', 'Essay on my village', -5, done: true, grade: 'A'),
        item('h4', 'Reading', -6, done: true),
      ];
    }
    if (path.endsWith('/results')) {
      return [
        for (final (id, name, start) in [('e1', 'Second Terminal Examination', -40), ('e0', 'First Terminal', -150)])
          {
            'examId': id, 'examName': name, 'startDate': _day(start), 'obtained': 410, 'fullMarks': 500,
            'percent': 82.0, 'gpa': 3.45, 'rank': 4, 'isFail': false,
          },
      ];
    }
    if (path.endsWith('/report-card')) {
      return {
        'exam': {'name': 'Second Terminal Examination', 'type': 'terminal'},
        'studentName': 'Aarav Shrestha', 'className': 'Grade 4', 'sectionName': 'A', 'totalStudents': 38,
        'workingDays': 60, 'presentDays': 57,
        'scale': {
          'entries': [
            {'grade': 'A', 'minPercent': 80, 'maxPercent': 100},
            {'grade': 'B', 'minPercent': 0, 'maxPercent': 80},
          ],
        },
        'summary': {'obtained': 410, 'fullMarks': 500, 'percent': 82.0, 'gpa': 3.45, 'rank': 4, 'division': 'Distinction'},
        'subjects': [
          for (final (i, s) in ['Mathematics', 'Science and Technology', 'Health, Physical and Creative Arts'].indexed)
            {'id': '$i', 'subjectName': s, 'fullMarks': 100, 'passMarks': 40, 'hasPractical': i == 1},
        ],
        'marks': [
          for (var i = 0; i < 3; i++)
            {'examSubjectId': '$i', 'theoryMarks': 30.5 + i * 20, 'practicalMarks': 5, 'totalMarks': 35.5 + i * 20, 'isAbsent': false},
        ],
      };
    }
    if (path.endsWith('/exams')) {
      return [
        {
          'examId': 'e2', 'name': 'Third Terminal Examination', 'startDate': _day(9), 'endDate': _day(15),
          'schedule': [
            {'subjectName': 'Mathematics', 'examDate': _day(9), 'examTime': '10:15', 'venue': 'Hall B'},
            {'subjectName': 'Science and Technology', 'examDate': null, 'examTime': 'Morning shift', 'venue': ''},
          ],
        },
        {'examId': 'e1', 'name': 'Second Terminal Examination', 'startDate': _day(-40), 'endDate': _day(-34), 'resultPublished': true},
      ];
    }
    if (path.startsWith('/api/timetable/')) {
      return {
        'entries': [
          for (final day in ['Sunday', 'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday']) ...[
            {'day': day, 'startTime': '10:15', 'endTime': '11:00', 'subjectName': 'Mathematics', 'teacherName': 'Hari Prasad Adhikari', 'order': 1},
            {'day': day, 'startTime': '11:00', 'endTime': '11:15', 'isBreak': true, 'order': 2},
            {
              'day': day, 'startTime': '23:00', 'endTime': '23:59', 'subjectName': 'Health, Physical and Creative Arts',
              'teacherName': 'Gita', 'substituteTeacherName': 'Laxmi Maharjan', 'order': 3,
            },
          ],
        ],
      };
    }
    if (path == '/api/fees/fee-invoices') {
      return {
        'totalPages': 1,
        'items': [
          {
            'invoiceId': 'i1', 'id': 'INV-2083-00012', 'status': 'Partial', 'installment': 'Poush 2083', 'amount': 4500, 'paid': 3000,
            'due': 1500, 'dueDate': _day(5), 'issuedDate': _day(-10),
          },
          {'invoiceId': 'i2', 'id': 'INV-2083-00007', 'status': 'Paid', 'amount': 4500, 'paid': 4500, 'due': 0, 'issuedDate': _day(-40)},
        ],
      };
    }
    if (path.endsWith('/advance')) return {'availableAdvance': 250};
    if (path == '/api/billing/fiscal-years') return const <Object>[];
    if (path == '/api/calendar/events') {
      return [
        {'id': 'c1', 'title': 'Annual sports day and prize giving', 'startAtUtc': _day(2), 'endAtUtc': _day(4), 'location': 'School ground'},
        {'id': 'c2', 'title': 'Parents meeting', 'startAtUtc': _day(1), 'allDay': true},
      ];
    }
    if (path == '/api/notifications/unread-count') return {'unreadCount': 2};
    if (path == '/api/notifications') {
      return {
        'page': 1, 'pageSize': 50, 'totalCount': 2,
        'items': [
          {
            'notificationId': 'n1', 'title': 'School closed on Sunday', 'body': 'The school stays closed for the local festival.',
            'isNotice': true, 'createdAtUtc': _day(-1),
            'metadata': '{"attachments":[{"id":"f1","name":"Notice.webp","url":"/api/files/blob/f1","mimeType":"image/webp"},'
                '{"id":"f2","name":"Rules.pdf","url":"/api/files/blob/f2","mimeType":"application/pdf"}]}',
          },
          {'notificationId': 'n2', 'title': 'Fee reminder', 'category': 'FeeReminder', 'dispatchType': 'Personal', 'isRead': true, 'createdAtUtc': _day(-2)},
        ],
      };
    }
    if (path.startsWith('/api/leave-notes/')) {
      return [
        {'id': 'l1', 'leaveType': 'Festival', 'message': 'Going to Pokhara', 'status': 1, 'leaveFrom': _day(-20), 'leaveTo': _day(-18)},
      ];
    }
    if (path.startsWith('/api/transportation/bus/')) {
      return {
        'routeName': 'Suntakhan to Chabahil', 'trackingConfigured': true, 'trackingAvailable': true,
        'stop': {'name': 'Chabahil Chowk', 'latitude': 27.7172, 'longitude': 85.3466},
        'buses': [
          {
            'id': 'b1', 'name': 'Bus 2', 'numberPlate': 'Ba 2 Kha 4512', 'driverName': 'Ram Bahadur', 'driverPhone': '9800000000',
            'hasTracker': true, 'vehicleType': 'Micro-Bus', 'color': '#2563eb',
            'position': {
              'course': 45,
              'latitude': 27.7362, 'longitude': 85.3466, 'speedKmh': 31.6,
              'fixTimeUtc': DateTime.now().toUtc().subtract(const Duration(minutes: 1)).toIso8601String(),
            },
          },
        ],
      };
    }
    if (path == '/api/sis/guardians/me/child-requests') {
      return [
        {'id': 'r1', 'username': 'sita-2083-0142', 'status': 'Pending', 'createdAtUtc': _day(-1)},
        {'id': 'r2', 'username': 'gita', 'status': 'Rejected', 'reason': 'This username is not correct', 'createdAtUtc': _day(-9)},
      ];
    }
    if (path == '/api/configuration/organization') return const {'latitude': 27.7362, 'longitude': 85.3466};
    if (path == '/api/users/me') return const <String, Object?>{};
    if (path == '/api/sis/students/me') {
      return {'id': 's1', 'userId': 'u1', 'name': names[0], 'classId': 'c1', 'className': 'Grade 4', 'sectionName': 'A', 'gender': 'Male'};
    }
    throw StateError('No answer for $path');
  }
}
