import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lamaerp_mobile_parent/core/config/feature_flags.dart';
import 'package:lamaerp_mobile_parent/core/network/api_client.dart';
import 'package:lamaerp_mobile_parent/core/network/api_result.dart';
import 'package:lamaerp_mobile_parent/core/network/providers.dart';
import 'package:lamaerp_mobile_parent/core/storage/app_prefs.dart';
import 'package:lamaerp_mobile_parent/core/storage/startup_prefs.dart';
import 'package:lamaerp_mobile_parent/core/theme/app_theme.dart';
import 'package:lamaerp_mobile_parent/core/widgets/app_dock.dart';
import 'package:lamaerp_mobile_parent/core/widgets/cartoon_face.dart';
import 'package:lamaerp_mobile_parent/core/widgets/school_scene.dart';
import 'package:lamaerp_mobile_parent/features/auth/application/auth_controller.dart';
import 'package:lamaerp_mobile_parent/features/auth/data/auth_models.dart';
import 'package:lamaerp_mobile_parent/features/auth/data/auth_repository.dart';
import 'package:lamaerp_mobile_parent/features/auth/presentation/setup_screen.dart';
import 'package:lamaerp_mobile_parent/features/home/application/home_providers.dart';
import 'package:lamaerp_mobile_parent/features/home/data/guardian_student.dart';
import 'package:lamaerp_mobile_parent/l10n/l10n.dart';
import 'package:lamaerp_mobile_parent/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Text that doesn't fit fails these tests by itself: Flutter reports an overflow as an error.
void main() {
  setUpAll(() async {
    // The real fonts, so text takes the space it takes on a phone.
    for (final (family, file) in [('Urbanist', 'Urbanist-SemiBold'), ('Mukta', 'Mukta-SemiBold')]) {
      await (FontLoader(family)..addFont(rootBundle.load('assets/fonts/$file.ttf'))).load();
    }
  });

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({});
    StartupPrefs.welcomeSeen = false;
    StartupPrefs.role = null;
  });

  void smallPhone(WidgetTester tester) {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 568);
    addTearDown(tester.view.reset);
  }

  // The first screen never stops moving, so pumpAndSettle would wait forever.
  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 12; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> tapText(WidgetTester tester, String text) async {
    await tester.ensureVisible(find.text(text));
    await tester.pump();
    await tester.tap(find.text(text));
    await settle(tester);
  }

  for (final code in ['en', 'ne']) {
    final l10n = lookupAppLocalizations(Locale(code));

    testWidgets('new phone: language, who you are, then sign in ($code)', (tester) async {
      smallPhone(tester);
      await tester.pumpWidget(const ProviderScope(child: LamaSchoolApp()));
      await settle(tester);

      if (code == 'ne') await tapText(tester, 'नेपाली');
      await tapText(tester, l10n.getStarted);
      expect(find.text(l10n.roleTitle), findsOneWidget);

      await tapText(tester, l10n.roleStudent);
      await tapText(tester, l10n.continueButton);
      expect(find.text(l10n.signInAsStudent), findsOneWidget);

      // Nothing typed: it says what is missing instead of asking the server.
      await tapText(tester, l10n.signIn);
      expect(find.text(l10n.enterLoginAndPassword), findsOneWidget);
    });

    testWidgets('after the first sign-in: children, then alerts ($code)', (tester) async {
      smallPhone(tester);
      GuardianStudent child(String id, String name, String? gender) => GuardianStudent.fromJson({
            'studentId': 's$id', 'studentUserId': 'u$id', 'studentName': name,
            'className': 'Grade 8', 'sectionName': 'A', 'gender': gender,
          });
      await tester.pumpWidget(ProviderScope(
        overrides: [
          isStudentProvider.overrideWithValue(false),
          myChildrenProvider.overrideWith((ref) async => [child('1', 'Aarav Shrestha', 'Male'), child('2', 'Sara Shrestha', null)]),
        ],
        child: MaterialApp(
          theme: AppTheme.current(),
          locale: Locale(code),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const SetupScreen(),
        ),
      ));
      await settle(tester);

      expect(find.text(l10n.foundChildren('2')), findsOneWidget);
      expect(find.byType(CartoonFaceView), findsNWidgets(2));
      await tapText(tester, l10n.yesMyChildren);
      expect(find.text(l10n.alertsTitle), findsOneWidget);

      // A switch explains itself and stays on, because the backend can't turn it off yet.
      await tapText(tester, l10n.homework);
      expect(find.text(l10n.alertsComingSoon), findsOneWidget);
      expect(tester.widgetList<Switch>(find.byType(Switch)).every((s) => s.value), isTrue);
    });
  }

  testWidgets('without Nepali there is no language screen', (tester) async {
    await tester.pumpWidget(ProviderScope(
      overrides: [nepaliLanguageEnabledProvider.overrideWithValue(false)],
      child: const LamaSchoolApp(),
    ));
    await settle(tester);
    expect(find.text(lookupAppLocalizations(const Locale('en')).roleTitle), findsOneWidget);
  });

  testWidgets('the bottom bar fits long Nepali words and large text', (tester) async {
    smallPhone(tester);
    final l10n = lookupAppLocalizations(const Locale('ne'));
    int? tapped;
    await tester.pumpWidget(MaterialApp(
      theme: AppTheme.current(),
      home: MediaQuery(
        data: const MediaQueryData(size: Size(320, 568), textScaler: TextScaler.linear(2)),
        child: Scaffold(
          bottomNavigationBar: AppDock(
            index: 0,
            onTap: (i) => tapped = i,
            items: [
              for (final label in [l10n.home, l10n.academics, l10n.calendar, l10n.notifications, l10n.profile])
                DockItem(icon: Icons.circle_outlined, label: label, badge: '99+'),
            ],
          ),
        ),
      ),
    ));
    await tester.tap(find.text(l10n.notifications));
    expect(tapped, 3);
  });

  testWidgets('both languages are in view on the first screen', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(360, 700);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const ProviderScope(child: LamaSchoolApp()));
    await settle(tester);
    final start = tester.getRect(find.text(lookupAppLocalizations(const Locale('en')).getStarted));
    expect(tester.getRect(find.text('मिति वि.सं. र ई.सं. मा')).bottom, lessThan(start.top));
    expect(tester.getSize(find.byType(SchoolScene)).height, greaterThan(100));
  });

  testWidgets('the icon of a newly opened page bounces', (tester) async {
    Widget dock(int index) => MaterialApp(
          home: Scaffold(
            bottomNavigationBar: AppDock(
              index: index,
              onTap: (_) {},
              items: const [
                DockItem(icon: Icons.home_outlined, label: 'Home'),
                DockItem(icon: Icons.person_outline, label: 'Profile'),
              ],
            ),
          ),
        );
    await tester.pumpWidget(dock(0));
    final icon = find.byIcon(Icons.person_outline);
    final resting = tester.getRect(icon).width;
    await tester.pumpWidget(dock(1));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 140));
    expect(tester.getRect(icon).width, greaterThan(resting * 1.05));
    await tester.pumpAndSettle();
    expect(tester.getRect(icon).width, closeTo(resting, 0.1));
  });

  testWidgets('someone the server signed out is told so', (tester) async {
    smallPhone(tester);
    StartupPrefs.welcomeSeen = true;
    StartupPrefs.role = SignInRole.parent;
    FlutterSecureStorage.setMockInitialValues({'tenant_identifier': 'fit', 'access_token': 'old', 'refresh_token': 'old'});
    await tester.pumpWidget(ProviderScope(
      overrides: [authRepositoryProvider.overrideWith((ref) => _RejectsSession(ref.watch(apiClientProvider)))],
      child: const LamaSchoolApp(),
    ));
    await settle(tester);
    expect(find.text(lookupAppLocalizations(const Locale('en')).wasSignedOut), findsOneWidget);
  });

  testWidgets('the login is remembered and the phone may save the password, once it is right', (tester) async {
    StartupPrefs.welcomeSeen = true;
    StartupPrefs.role = SignInRole.parent;
    SharedPreferences.setMockInitialValues({'last_login_parent': 'old@example.com', 'last_login_student': 'student1'});
    FlutterSecureStorage.setMockInitialValues({'tenant_identifier': 'fit'});
    final l10n = lookupAppLocalizations(const Locale('en'));
    bool offeredToSave() => tester.testTextInput.log
        .any((call) => call.method == 'TextInput.finishAutofillContext' && call.arguments == true);

    await tester.pumpWidget(ProviderScope(
      overrides: [authRepositoryProvider.overrideWith((ref) => _AsksForCode(ref.watch(apiClientProvider)))],
      child: const LamaSchoolApp(),
    ));
    await settle(tester);
    expect(find.text('old@example.com'), findsOneWidget);

    await tester.enterText(find.byType(TextField).first, 'new@example.com');
    await tester.enterText(find.byType(TextField).last, 'wrong');
    await tapText(tester, l10n.signIn);
    expect(find.text('Wrong password'), findsOneWidget);
    expect(offeredToSave(), isFalse);
    expect(await AppPrefs.lastLogin('parent'), 'old@example.com');

    await tester.enterText(find.byType(TextField).last, 'right');
    await tapText(tester, l10n.signIn);
    expect(find.text(l10n.codeTitle), findsOneWidget);
    expect(offeredToSave(), isTrue);
    expect(await AppPrefs.lastLogin('parent'), 'new@example.com');
    expect(await AppPrefs.lastLogin('student'), 'student1');
  });

  testWidgets('a student who signs in as a parent is remembered as a student, and signing out asks again', (tester) async {
    smallPhone(tester);
    StartupPrefs.welcomeSeen = true;
    StartupPrefs.role = SignInRole.parent;
    FlutterSecureStorage.setMockInitialValues({'tenant_identifier': 'fit'});
    final l10n = lookupAppLocalizations(const Locale('en'));
    await tester.pumpWidget(ProviderScope(
      overrides: [
        apiClientProvider.overrideWithValue(_NoServer()),
        authRepositoryProvider.overrideWith((ref) => _StudentAccount(ref.watch(apiClientProvider))),
      ],
      child: const LamaSchoolApp(),
    ));
    await settle(tester);
    expect(find.text(l10n.signInAsParent), findsOneWidget);
    await tester.enterText(find.byType(TextField).first, 'student1');
    await tester.enterText(find.byType(TextField).last, 'right');
    await tapText(tester, l10n.signIn);
    await settle(tester);
    expect(StartupPrefs.role, SignInRole.student);
    expect(await AppPrefs.lastLogin('student'), 'student1');
    expect(await AppPrefs.lastLogin('parent'), isNull);

    final container = ProviderScope.containerOf(tester.element(find.byType(LamaSchoolApp)));
    final signingOut = container.read(authControllerProvider.notifier).signOut();
    await settle(tester);
    await signingOut;
    expect(find.text(l10n.roleTitle), findsOneWidget);
    expect(await AppPrefs.signInRole, isNull);
    await tester.pumpWidget(const SizedBox());
    await settle(tester);
  });

  test('a student without a recorded gender gets the neutral cartoon', () {
    expect(CartoonFace.forGender(' Female '), CartoonFace.girl);
    expect(CartoonFace.forGender('M'), CartoonFace.boy);
    expect(CartoonFace.forGender('Other'), CartoonFace.neutral);
    expect(CartoonFace.forGender(null), CartoonFace.neutral);
  });
}

class _RejectsSession extends AuthRepository {
  _RejectsSession(super.api);

  @override
  Future<ApiResult<CurrentUser>> fetchMe() async => ApiResult.failure('Ended', statusCode: 401);
}

/// Accepts one password, then asks for the second code.
class _AsksForCode extends AuthRepository {
  _AsksForCode(super.api);

  @override
  Future<ApiResult<TenantInfo>> resolveTenant(String codeOrDomain) async =>
      ApiResult.success(TenantInfo.fromJson({'identifier': 'fit', 'name': 'Test school'}));

  @override
  Future<ApiResult<LoginResult>> signInWithPassword(
    String email,
    String password, {
    required String tenantId,
    String? otp,
    bool rememberMe = true,
  }) async =>
      password == 'right'
          ? ApiResult.success(LoginResult.fromJson({'twoFactorRequired': true, 'pendingFactor': 'email'}))
          : ApiResult.failure('Wrong password');
}

/// One student's account.
class _StudentAccount extends _AsksForCode {
  _StudentAccount(super.api);

  @override
  Future<ApiResult<LoginResult>> signInWithPassword(
    String email,
    String password, {
    required String tenantId,
    String? otp,
    bool rememberMe = true,
  }) async =>
      ApiResult.success(LoginResult.fromJson({
        'userId': 'u1', 'name': 'Sara', 'email': 'sara', 'role': 'Student', 'accessToken': 'a', 'refreshToken': 'r',
      }));

  @override
  Future<void> signOut() async {}
}

class _NoServer extends ApiClient {
  _NoServer() : super(l10n: () => lookupAppLocalizations(const Locale('en')));

  @override
  Future<ApiResult<T>> get<T>(
    String path, {
    Map<String, dynamic>? query,
    bool requireAuth = true,
    String? tenantIdOverride,
    T Function(dynamic json)? fromData,
  }) async =>
      ApiResult.offline('No internet.');

  @override
  Future<ApiResult<T>> post<T>(
    String path, {
    Object? body,
    bool requireAuth = true,
    String? tenantIdOverride,
    T Function(dynamic json)? fromData,
  }) async =>
      ApiResult.offline('No internet.');
}
