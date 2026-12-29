import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lamaerp_mobile_parent/core/config/app_kind.dart';
import 'package:lamaerp_mobile_parent/core/network/api_client.dart';
import 'package:lamaerp_mobile_parent/core/network/api_result.dart';
import 'package:lamaerp_mobile_parent/core/network/providers.dart';
import 'package:lamaerp_mobile_parent/core/router/app_router.dart';
import 'package:lamaerp_mobile_parent/core/storage/app_prefs.dart';
import 'package:lamaerp_mobile_parent/core/storage/phone_cache.dart';
import 'package:lamaerp_mobile_parent/core/storage/startup_prefs.dart';
import 'package:lamaerp_mobile_parent/core/theme/app_theme.dart';
import 'package:lamaerp_mobile_parent/features/home/application/home_providers.dart';
import 'package:lamaerp_mobile_parent/l10n/l10n.dart';
import 'package:lamaerp_mobile_parent/core/vehicles/vehicle_map.dart';
import 'package:lamaerp_mobile_parent/main.dart';
import 'package:lamaerp_mobile_parent/staff/attendance/take_attendance_screen.dart';
import 'package:lamaerp_mobile_parent/staff/auth/school_screen.dart';
import 'package:lamaerp_mobile_parent/staff/auth/staff_welcome_screen.dart';
import 'package:lamaerp_mobile_parent/staff/classes/class_screen.dart';
import 'package:lamaerp_mobile_parent/staff/classes/my_classes_tab.dart';
import 'package:lamaerp_mobile_parent/staff/classes/my_timetable_screen.dart';
import 'package:lamaerp_mobile_parent/staff/data/class_list.dart';
import 'package:lamaerp_mobile_parent/staff/data/class_room.dart';
import 'package:lamaerp_mobile_parent/staff/data/online.dart';
import 'package:lamaerp_mobile_parent/staff/data/teacher_timetable.dart';
import 'package:lamaerp_mobile_parent/staff/fleet/fleet_screen.dart';
import 'package:lamaerp_mobile_parent/staff/home/offline_use_screen.dart';
import 'package:lamaerp_mobile_parent/staff/home/staff_home_tab.dart';
import 'package:lamaerp_mobile_parent/staff/home/staff_profile_tab.dart';
import 'package:lamaerp_mobile_parent/staff/homework/give_homework_screen.dart';
import 'package:lamaerp_mobile_parent/staff/homework/given_homework_tab.dart';
import 'package:lamaerp_mobile_parent/staff/outbox/compare_attendance_screen.dart';
import 'package:lamaerp_mobile_parent/staff/outbox/out_item.dart';
import 'package:lamaerp_mobile_parent/staff/outbox/outbox.dart';
import 'package:lamaerp_mobile_parent/staff/outbox/outbox_screen.dart';
import 'package:lamaerp_mobile_parent/staff/staff_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _room = 'c8_a';

/// LamaERP Staff: the queue for work done without internet, every page on a small phone in both
/// languages, and the way in.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    for (final (family, file) in [('Urbanist', 'Urbanist-SemiBold'), ('Mukta', 'Mukta-SemiBold')]) {
      await (FontLoader(family)..addFont(rootBundle.load('assets/fonts/$file.ttf'))).load();
    }
  });

  setUp(() {
    AppInfo.kind = AppKind.staff;
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({});
    StartupPrefs.welcomeSeen = false;
  });
  tearDown(() => AppInfo.kind = AppKind.family);

  group('waiting to send', () {
    ProviderContainer start(_Server server, {String user = 'me'}) {
      final container = ProviderContainer(overrides: [
        apiClientProvider.overrideWithValue(server),
        sessionUserIdProvider.overrideWithValue(user),
      ]);
      addTearDown(container.dispose);
      container.listen(outboxProvider, (_, _) {});
      return container;
    }

    ClassStudent student(String id) => ClassStudent.fromJson({'studentId': 's$id', 'userId': id, 'name': 'Student $id'});

    OutItem attendance({Map<String, Mark> marks = const {'1': Mark.present, '2': Mark.absent}, DateTime? day}) =>
        OutItem.attendance(
          id: newId(),
          room: _room,
          roomName: 'Grade 8 A',
          day: day ?? today(),
          marks: [for (final MapEntry(:key, :value) in marks.entries) (student: student(key), mark: value)],
          lastSeenAtUtc: null,
        );

    final yesterday = today().subtract(const Duration(days: 1));

    test('with internet it is sent straight away and nothing is left', () async {
      final server = _Server();
      final c = start(server);
      expect(await c.read(outboxProvider.notifier).save(attendance()), isNull);
      expect(c.read(outboxProvider), isEmpty);
      final (path, body) = server.posted.single;
      expect(path, '/api/attendance');
      expect(body['checkForChanges'], true);
      expect(body['attendanceDate'], '${dayKey(today())}T00:00:00Z');
      // Not late: the rules for attendance saved on the phone don't apply.
      expect(body['savedOnPhoneAtUtc'], isNull);
      expect([for (final r in body['records'] as List) (r as Map)['status']], [1, 0]);
    });

    test('without internet it waits, survives a restart, and is sent later as saved on the phone', () async {
      final server = _Server()..offline = true;
      final c = start(server);
      final left = await c.read(outboxProvider.notifier).save(attendance());
      expect(left!.state, OutState.waiting);
      expect(c.read(onlineProvider), false);
      c.dispose();

      final again = start(server);
      await again.read(outboxProvider.notifier).sendAll();
      expect(again.read(outboxProvider).single.names, {'1': 'Student 1', '2': 'Student 2'});

      server.offline = false;
      await again.read(outboxProvider.notifier).sendAll();
      expect(again.read(outboxProvider), isEmpty);
      expect(server.posted.last.$2['savedOnPhoneAtUtc'], isNotNull);
      expect(again.read(onlineProvider), true);
    });

    test('someone else who signs in on this phone does not see or send it', () async {
      final server = _Server()..offline = true;
      final c = start(server);
      await c.read(outboxProvider.notifier).save(attendance());
      await pumpEventQueue();
      server.offline = false;
      final other = start(server, user: 'other');
      await other.read(outboxProvider.notifier).sendAll();
      expect(other.read(outboxProvider), isEmpty);
      expect(server.posted, isEmpty);
    });

    test('a correction replaces what was not sent yet; another day does not', () async {
      final c = start(_Server()..offline = true);
      final outbox = c.read(outboxProvider.notifier);
      await outbox.save(attendance());
      await pumpEventQueue();
      await outbox.save(attendance(marks: {'1': Mark.cameLate, '2': Mark.absent}));
      await pumpEventQueue();
      expect(c.read(outboxProvider).single.marks['1'], Mark.cameLate);
      await outbox.save(attendance(day: yesterday));
      expect(c.read(outboxProvider), hasLength(2));
      await pumpEventQueue();
    });

    test('items are sent oldest first, and it stops when internet goes away', () async {
      final server = _Server()..offline = true;
      final c = start(server);
      final outbox = c.read(outboxProvider.notifier);
      await outbox.save(attendance());
      await outbox.save(attendance(day: yesterday));
      await pumpEventQueue();
      server
        ..offline = false
        ..offlineAfter = 1;
      await outbox.sendAll();
      expect(server.posted.single.$2['attendanceDate'], startsWith(dayKey(today())));
      expect(c.read(outboxProvider).single.day, dayKey(yesterday));
    });

    test('another teacher took it too: the choice is sent with their time', () async {
      final server = _Server()
        ..answers.add(ApiResult.failure('Changed', statusCode: 409, details: {
          'code': 'changed',
          'savedAtUtc': '2026-12-27T05:00:00.123456Z',
          'takenBy': 'Ram Rai',
          'records': [
            {'userId': '1', 'status': 1},
            {'userId': '2', 'status': 2},
          ],
        }));
      final c = start(server);
      final outbox = c.read(outboxProvider.notifier);
      final item = (await outbox.save(attendance()))!;
      expect(item.state, OutState.changed);
      expect(item.theirMarks['2'], Mark.cameLate);
      // It isn't sent again by itself.
      await outbox.sendAll();
      expect(server.posted, hasLength(1));

      expect(await outbox.resolve(item, item.theirMarks), isNull);
      expect(server.posted.last.$2['lastSeenAtUtc'], '2026-12-27T05:00:00.123456Z');
      expect(((server.posted.last.$2['records'] as List)[1] as Map)['status'], 2);
    });

    test('a refusal stays with its reason, and does not hold up the rest', () async {
      final server = _Server()..offline = true;
      final c = start(server);
      final outbox = c.read(outboxProvider.notifier);
      OutItem homework() => OutItem.homework(
            id: newId(),
            room: _room,
            roomName: 'Grade 8 A',
            subjectId: 'sci',
            title: 'Read',
            description: '',
            dueDate: today(),
          );
      await outbox.save(homework());
      await outbox.save(homework());
      await pumpEventQueue();
      server
        ..offline = false
        ..answers.add(ApiResult.failure('Too late', statusCode: 400, details: {'code': 'due_date_passed'}));
      await outbox.sendAll();
      final left = c.read(outboxProvider).single;
      expect(left.state, OutState.refused);
      expect(left.problemCode, 'due_date_passed');
      expect(await outbox.setDueDate(left, '2027-01-05T00:00:00Z'), isNull);
      expect(server.posted.last.$2['id'], left.id);
      expect(c.read(outboxProvider), isEmpty);
    });

    test('ids look like the ones the server uses', () {
      expect(newId(), matches(RegExp(r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$')));
      expect(newId(), isNot(newId()));
    });
  });

  group('copies on the phone', () {
    test('a list from another day gives the names but not the marks or leave', () {
      final rows = [
        {
          'studentId': 's', 'userId': 'u', 'name': 'Aarav', 'status': 0, 'savedAtUtc': 'x',
          'leaveNotes': [{'status': 1}],
        },
      ];
      final sameDay = ClassList.fromJson(rows);
      expect(sameDay.isTaken, true);
      expect(sameDay.students.single.mark, Mark.absent);
      expect(sameDay.students.single.onLeave, true);
      final other = ClassList.fromJson(rows, sameDay: false);
      expect(other.isTaken, false);
      expect(other.students.single.name, 'Aarav');
      expect(other.students.single.mark, isNull);
      expect(other.students.single.onLeave, false);
    });

    test('they are per user, and gone after signing out or a week; unsent work stays', () async {
      await PhoneCache.write('me', 'classes', [1]);
      expect((await PhoneCache.read('me', 'classes'))!.data, [1]);
      expect(await PhoneCache.read('other', 'classes'), isNull);
      const storage = FlutterSecureStorage();
      final old = DateTime.now().subtract(const Duration(days: 8)).millisecondsSinceEpoch;
      await storage.write(key: 'phone_copy_me/old', value: jsonEncode({'at': old, 'data': 1}));
      await storage.write(key: 'staff_outbox_me', value: '[]');
      expect(await PhoneCache.read('me', 'old'), isNull);
      await PhoneCache.clearOld();
      expect((await storage.readAll()).keys.toSet(), {'phone_copy_me/classes', 'staff_outbox_me'});
      await PhoneCache.clear();
      expect((await storage.readAll()).keys.toSet(), {'staff_outbox_me'});
    });
  });

  test('timetable: classes another teacher takes, extra classes, and what comes next', () {
    final sunday = DateTime(2026, 12, 27, 10, 15);
    Map period(String day, int order, String start, String end) => {
          'day': day, 'order': order, 'startTime': start, 'endTime': end,
          'classId': 'c$order', 'className': 'Grade $order', 'sectionId': 'a', 'sectionName': 'A',
        };
    final timetable = TeacherTimetable.fromJson({
      'periods': [
        period('Sunday', 2, '11:00', '11:45'),
        period('Sunday', 1, '10:00', '10:45'),
        period('Monday', 3, '10:00', '10:45'),
      ],
      'changes': [
        {
          'date': '2026-12-27T00:00:00Z', 'takenByMe': false, 'substituteTeacherName': 'Ram Rai',
          'period': period('Sunday', 1, '10:00', '10:45'),
        },
        {'date': '2026-12-27T00:00:00Z', 'takenByMe': true, 'period': period('Sunday', 5, '01:00 PM', '01:45 PM')},
      ],
    });
    final day = timetable.on(sunday);
    expect([for (final p in day) p.period.order], [1, 2, 5]);
    expect([for (final p in day) p.takenBy], ['Ram Rai', null, null]);
    expect([for (final p in day) p.isExtra], [false, false, true]);
    expect(timetable.nextClass(sunday)!.period.order, 2);
    expect(timetable.nextClass(sunday)!.minutes, 45);
    expect(timetable.nextClass(DateTime(2026, 12, 27, 11, 5))!.minutes, 0);
    expect(timetable.nextClass(DateTime(2026, 12, 27, 14)), isNull);
    // The change is for that Sunday only.
    expect([for (final p in timetable.on(DateTime(2027, 1, 3))) p.takenBy], [null, null]);
  });

  test('short class names', () {
    String short(String name, String section) =>
        ClassRoom.fromJson({'classId': 'c', 'className': name, 'sectionId': 's', 'sectionName': section}).shortName;
    expect(short('Grade 8', 'A'), '8A');
    expect(short('10', 'B'), '10B');
    expect(short('Nursery', 'A'), 'NA');
    expect(short('Class 5', 'Everest'), '5E');
  });

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 12; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<ProviderContainer> open(WidgetTester tester, Widget page, _Server server, {String language = 'en'}) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 640);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(ProviderScope(
      overrides: [
        apiClientProvider.overrideWithValue(server),
        sessionUserIdProvider.overrideWithValue('me'),
        isStudentProvider.overrideWithValue(false),
        mapPicturesProvider.overrideWithValue(false),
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
    return ProviderScope.containerOf(tester.element(find.byWidget(page)));
  }

  /// One of each kind of item that can be on the outbox page.
  String everyKindOfItem() {
    OutItem attendance(String id, OutState state, {Map? theirs}) => OutItem(
          id: id,
          kind: OutKind.attendance,
          room: _room,
          roomName: 'Grade 8 A',
          madeAt: DateTime.now(),
          state: state,
          theirs: theirs,
          names: {for (var i = 1; i <= 6; i++) 'u$i': 'Student number $i'},
          body: {
            'attendanceDate': '${dayKey(today().subtract(const Duration(days: 1)))}T00:00:00Z',
            'records': [for (var i = 1; i <= 6; i++) {'studentId': 's$i', 'userId': 'u$i', 'status': 1}],
          },
        );
    final theirs = {
      'code': 'changed',
      'savedAtUtc': '2026-12-27T05:00:00Z',
      'takenBy': 'Prabhatkumar Bahadur Shrestha',
      'records': [for (var i = 1; i <= 6; i++) {'userId': 'u$i', 'status': i.isEven ? 1 : 2}],
    };
    final homework = OutItem.homework(
      id: 'late',
      room: _room,
      roomName: 'Grade 8 A',
      subjectId: 'sci',
      title: 'Melting and boiling: page 41',
      description: '',
      dueDate: today(),
    ).copyWith(state: OutState.refused, problem: 'No', problemCode: 'due_date_passed');
    return jsonEncode([
      attendance('waiting', OutState.waiting).toJson(),
      attendance('changed', OutState.changed, theirs: theirs).toJson(),
      homework.toJson(),
    ]);
  }

  final pages = <String, Widget Function()>{
    'welcome': () => const StaffWelcomeScreen(),
    'school code': () => const SchoolScreen(),
    'home': () => StaffHomeTab(onOpenNotices: () {}),
    'my classes': () => const MyClassesTab(),
    'class': () => const ClassScreen(room: _room),
    'timetable': () => const MyTimetableScreen(),
    'attendance': () => TakeAttendanceScreen(room: _room, day: today()),
    'homework': () => const GivenHomeworkTab(),
    'give homework': () => const GiveHomeworkScreen(room: _room),
    'waiting to send': () => const OutboxScreen(),
    'which is right': () => const CompareAttendanceScreen(id: 'changed'),
    'offline use': () => const OfflineUseScreen(),
    'fleet': () => const FleetScreen(),
    'profile': () => const StaffProfileTab(),
  };
  for (final MapEntry(key: name, value: page) in pages.entries) {
    testWidgets('$name fits a small phone', (tester) async {
      for (final language in ['en', 'ne']) {
        for (final offline in [false, true]) {
          FlutterSecureStorage.setMockInitialValues({'staff_outbox_me': everyKindOfItem()});
          await open(tester, page(), _Server()..offline = offline, language: language);
          final list = find.byType(ListView);
          for (var i = 0; i < 6 && list.evaluate().isNotEmpty; i++) {
            await tester.drag(list.first, const Offset(0, -400));
            await settle(tester);
          }
          await tester.pumpWidget(const SizedBox());
          await settle(tester);
        }
      }
    });
  }

  final l10n = lookupAppLocalizations(const Locale('en'));

  testWidgets('attendance: everyone starts present, on leave starts absent, and only taps are needed', (tester) async {
    final server = _Server();
    await open(tester, TakeAttendanceScreen(room: _room, day: today()), server);
    // Six students, one of them on leave.
    expect(find.text('5'), findsOneWidget);
    await tester.tap(find.text(l10n.markL).first);
    await settle(tester);
    await tester.tap(find.text(l10n.saveAttendance));
    await settle(tester);
    expect(find.text(l10n.markCounts('4', '1', '1')), findsOneWidget);
    await tester.tap(find.text(l10n.save));
    await settle(tester);
    expect(find.text(l10n.attendanceSaved), findsOneWidget);
    final records = server.posted.single.$2['records'] as List;
    // By roll number, not in the order the server sent them.
    expect((records.first as Map)['userId'], 'u1');
    expect([for (final r in records) (r as Map)['status']], [2, 1, 1, 1, 1, 0]);
  });

  testWidgets('attendance without internet: uses the saved list and keeps the work on the phone', (tester) async {
    final server = _Server();
    await open(tester, TakeAttendanceScreen(room: _room, day: today()), server);
    await tester.pumpWidget(const SizedBox());
    server.offline = true;
    final container = await open(tester, TakeAttendanceScreen(room: _room, day: today()), server);
    expect(find.text(l10n.offlineShort), findsOneWidget);
    await tester.tap(find.text(l10n.saveAttendance));
    await settle(tester);
    await tester.tap(find.text(l10n.save));
    await settle(tester);
    expect(find.text(l10n.savedOnPhoneMessage), findsOneWidget);
    expect(container.read(outboxProvider).single.state, OutState.waiting);
  });

  testWidgets('which is right: nothing is chosen beforehand', (tester) async {
    FlutterSecureStorage.setMockInitialValues({'staff_outbox_me': everyKindOfItem()});
    final server = _Server()..offline = true;
    await open(tester, const CompareAttendanceScreen(id: 'changed'), server);
    server.offline = false;
    expect(find.text(l10n.chooseMore('3')), findsOneWidget);
    await tester.tap(find.text(l10n.useAllTheirs));
    await settle(tester);
    await tester.tap(find.text(l10n.saveAndSend));
    await settle(tester);
    expect([for (final r in server.posted.last.$2['records'] as List) (r as Map)['status']], [2, 1, 2, 1, 2, 1]);
  });

  testWidgets('give homework: says what is missing, then sends it once', (tester) async {
    final server = _Server();
    await open(tester, const GiveHomeworkScreen(room: _room), server);
    final give = find.widgetWithText(ElevatedButton, l10n.giveHomework);
    await tester.enterText(find.byType(TextField).first, 'Questions 1 to 5');
    await tester.tap(give);
    await settle(tester);
    // Two subjects in this class, so one has to be chosen.
    expect(server.posted, isEmpty);
    await tester.ensureVisible(find.text('Science'));
    await tester.tap(find.text('Science'));
    await settle(tester);
    await tester.tap(give);
    await settle(tester);
    expect(server.posted.single.$1, '/api/homework');
    expect(server.posted.single.$2['subjectId'], 'sci');
  });

  testWidgets('fleet: vehicles on one spot are one with a number, and each gets its turn', (tester) async {
    await open(tester, const FleetScreen(), _Server());
    Finder marker(String label) => find.byWidgetPredicate((w) => w is Semantics && w.properties.label == label);
    // Three at the same place, one far away. The inactive one isn't there.
    expect(marker('Bus 1, 3 vehicles here'), findsOneWidget);
    expect(marker('Van 9'), findsOneWidget);
    expect(find.text('Old bus'), findsNothing);

    // The first tap only zooms in; after that every tap opens the next one.
    await tester.tapAt(tester.getCenter(marker('Bus 1, 3 vehicles here')));
    await settle(tester);
    expect(find.byTooltip(l10n.closeDetails), findsNothing);
    for (final name in ['Bus 1', 'Bus 2', 'Bus 3', 'Bus 1']) {
      await tester.tapAt(tester.getCenter(find.byWidgetPredicate(
        (w) => w is Semantics && (w.properties.label ?? '').endsWith('3 vehicles here'),
      )));
      await settle(tester);
      expect(marker('$name, 3 vehicles here'), findsOneWidget);
      expect(find.byTooltip(l10n.closeDetails), findsOneWidget);
    }
    await tester.pumpWidget(const SizedBox());
    await settle(tester);
  });

  testWidgets('fleet: not offered or shown without the permission', (tester) async {
    final server = _Server()..mayViewVehicles = false;
    await open(tester, const StaffProfileTab(), server);
    expect(find.text(l10n.fleet), findsNothing);
    await tester.pumpWidget(const SizedBox());
    await open(tester, const FleetScreen(), server);
    expect(find.text(l10n.fleetNotAllowed), findsOneWidget);
  });

  testWidgets('the way in: school code, is this your school, sign in, home', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 640);
    addTearDown(tester.view.reset);
    final server = _Server();
    await tester.pumpWidget(ProviderScope(
      overrides: [goRouterProvider.overrideWith(staffRouter), apiClientProvider.overrideWithValue(server)],
      child: const LamaSchoolApp(),
    ));
    await settle(tester);
    Future<void> tap(String text) async {
      await tester.ensureVisible(find.text(text).last);
      await tester.pump();
      await tester.tap(find.text(text).last);
      await settle(tester);
    }

    expect(find.text('LamaERP Staff'), findsOneWidget);
    await tap(l10n.getStarted);
    await tap(l10n.findSchool);
    expect(find.text(l10n.enterSchoolCode), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'FIT');
    await tap(l10n.findSchool);
    expect(find.text('Test School'), findsOneWidget);
    await tap(l10n.yesContinue);

    // A parent's account is turned away.
    server.role = 'Parent';
    await tester.enterText(find.byType(TextField).at(0), 'anita');
    await tester.enterText(find.byType(TextField).at(1), 'secret');
    await tap(l10n.signIn);
    expect(find.text(l10n.staffOnly), findsOneWidget);

    server.role = 'Teacher';
    await tap(l10n.signIn);
    expect(find.text(l10n.welcomeName('Anita')), findsOneWidget);
    expect(await AppPrefs.lastSchoolCode, 'FIT');
    expect(await AppPrefs.lastLogin('staff'), 'anita');
    await tap(l10n.classes);
    expect(find.text('Grade 8 A'), findsWidgets);
    await tester.pumpWidget(const SizedBox());
    await settle(tester);
  });
}

class _Server extends ApiClient {
  _Server() : super(l10n: () => lookupAppLocalizations(const Locale('en')));

  bool offline = false;

  /// Goes offline after accepting this many more things.
  int? offlineAfter;

  /// Refusals to give first, before everything is accepted.
  final answers = <ApiResult<Object?>>[];
  final posted = <(String, Map<String, dynamic>)>[];
  String role = 'Teacher';
  bool mayViewVehicles = true;

  @override
  Future<ApiResult<T>> get<T>(
    String path, {
    Map<String, dynamic>? query,
    bool requireAuth = true,
    String? tenantIdOverride,
    T Function(dynamic json)? fromData,
  }) async {
    if (offline) return ApiResult.offline('No internet.');
    final data = _answer(path);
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
    if (path == '/api/auth/tenant/login') {
      return ApiResult.success(fromData!({
        'userId': 'me', 'name': 'Anita Karki', 'email': 'anita', 'role': role, 'accessToken': 'a', 'refreshToken': 'r',
      }));
    }
    if (path != '/api/attendance' && path != '/api/homework') return ApiResult.success(null as T);
    if (offline || offlineAfter == 0) return ApiResult.offline('No internet.');
    if (offlineAfter != null) offlineAfter = offlineAfter! - 1;
    // As it would arrive: through JSON.
    posted.add((path, (jsonDecode(jsonEncode(body)) as Map).cast<String, dynamic>()));
    if (answers.isNotEmpty) {
      final answer = answers.removeAt(0);
      return ApiResult.failure(answer.error!, statusCode: answer.statusCode, details: answer.details);
    }
    return ApiResult.success(fromData!({'savedAtUtc': '2026-12-27T06:00:00Z'}));
  }

  @override
  Future<Uint8List?> getBytes(String path) async => null;

  static const _days = ['Sunday', 'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday'];
  static const _names = ['Aarav Shrestha', 'Sara Karki', 'Prabhatkumar Bahadur Shrestha', 'Bibek Rai', 'Diya Poudel', 'Dipesh Tamang'];

  static Map _period(String day, int order, String start, String end) => {
        'day': day, 'order': order, 'startTime': start, 'endTime': end,
        'classId': 'c8', 'className': 'Grade 8', 'sectionId': 'a', 'sectionName': 'A',
        'subjectName': 'Health, Physical and Creative Arts',
      };

  Object? _answer(String path) => switch (path) {
        '/api/auth/my-permissions' => {
            'isAdmin': false,
            'permissions': ['attendance.view', if (mayViewVehicles) 'vehicle.view'],
          },
        '/api/configuration/organization' => {'latitude': 27.70, 'longitude': 85.36},
        '/api/transportation/vehicles/visible' => [
            for (final name in ['Bus 3', 'Bus 1', 'Bus 2', 'Van 9'])
              {
                'id': name, 'name': name, 'vehicleType': name.split(' ').first, 'color': name == 'Bus 1' ? '#2563eb' : null,
                'numberPlate': 'Ba 2 Kha 4512', 'driverName': 'Prabhatkumar Bahadur Shrestha', 'driverPhone': '9800000000',
                'isActive': true,
              },
            {'id': 'old', 'name': 'Old bus', 'isActive': false},
          ],
        '/api/transportation/vehicles/visible/positions' => {
            'configured': true, 'available': true,
            'positions': [
              for (final name in ['Bus 1', 'Bus 2', 'Bus 3', 'Van 9'])
                {
                  'vehicleId': name, 'latitude': name == 'Van 9' ? 27.75 : 27.72, 'longitude': name == 'Van 9' ? 85.30 : 85.34,
                  'speedKmh': 0, 'course': 90, 'fixTimeUtc': DateTime.now().toUtc().toIso8601String(),
                },
            ],
          },
        '/api/auth/tenant/resolve' => {'identifier': 'fit', 'name': 'Test School'},
        '/api/academic/my-classes' => [
            {
              'classId': 'c8', 'className': 'Grade 8', 'sectionId': 'a', 'sectionName': 'A', 'isClassTeacher': true,
              'subjects': [
                {'id': 'sci', 'name': 'Science'},
                {'id': 'hpc', 'name': 'Health, Physical and Creative Arts'},
              ],
            },
            {
              'classId': 'c0', 'className': 'Nursery', 'sectionId': 'e', 'sectionName': 'Everest',
              'isClassTeacher': false, 'subjects': <Object>[],
            },
          ],
        '/api/attendance/students' => [
            for (var i = _names.length; i >= 1; i--)
              {
                'studentId': 's$i', 'userId': 'u$i', 'name': _names[i - 1], 'rollNumber': i, 'status': null,
                'leaveNotes': i == 6 ? [{'id': 'l', 'leaveType': 'Sick', 'status': 1}] : null,
              },
          ],
        '/api/timetable/teacher/me' => {
            'periods': [
              for (final d in _days) ...[_period(d, 1, '00:00', '23:58'), _period(d, 2, '23:58', '23:59')],
            ],
            'changes': [
              for (final mine in [true, false])
                {
                  'date': '${dayKey(today())}T00:00:00Z', 'takenByMe': mine,
                  'substituteTeacherName': 'Prabhatkumar Bahadur Shrestha',
                  'period': _period(_days[DateTime.now().weekday % 7], mine ? 7 : 2, '12:00', '12:45'),
                },
            ],
          },
        '/api/homework' => {
            'totalCount': 40,
            'items': [
              for (var i = 0; i < 3; i++)
                {
                  'id': 'h$i', 'title': 'Food chains: questions 1 to 5 and the drawing on page 41', 'description': 'In your notebook',
                  'classId': 'c8', 'className': 'Grade 8', 'sectionId': 'a', 'sectionName': 'A', 'subjectName': 'Science',
                  'dueDate': '${dayKey(today().add(Duration(days: i)))}T00:00:00Z', 'totalSubmissions': 19,
                },
            ],
          },
        '/api/notifications/unread-count' => {'unreadCount': 2},
        '/api/notifications' => {
            'page': 1, 'pageSize': 50, 'totalCount': 1,
            'items': [
              {
                'notificationId': 'n1', 'category': 'General', 'title': 'School closes early on Friday',
                'body': 'Classes end at 1:00.', 'isRead': false, 'isNotice': true, 'dispatchType': 'All',
                'createdAtUtc': '2026-12-26T05:00:00Z',
              },
            ],
          },
        _ => null,
      };
}
