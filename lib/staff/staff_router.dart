import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/push/push_service.dart';
import '../core/router/app_router.dart';
import '../core/security/app_lock.dart';
import '../core/storage/startup_prefs.dart';
import '../features/auth/application/auth_controller.dart';
import '../features/auth/application/auth_state.dart';
import '../features/auth/presentation/forgot_password_screen.dart';
import '../features/auth/presentation/sign_in_screen.dart';
import '../features/auth/presentation/splash_screen.dart';
import '../features/auth/presentation/unlock_screen.dart';
import '../features/notifications/notifications_screen.dart';
import 'attendance/take_attendance_screen.dart';
import 'auth/school_screen.dart';
import 'auth/staff_welcome_screen.dart';
import 'classes/class_screen.dart';
import 'classes/my_timetable_screen.dart';
import 'data/class_list.dart';
import 'fleet/fleet_screen.dart';
import 'home/offline_use_screen.dart';
import 'home/staff_shell.dart';
import 'homework/give_homework_screen.dart';
import 'outbox/compare_attendance_screen.dart';
import 'outbox/outbox_screen.dart';

const _signedOutScreens = {'/welcome', '/school', '/sign-in', '/forgot-password'};

/// The staff app's pages. Takes the place of the family app's router (see main_staff.dart).
GoRouter staffRouter(Ref ref) => GoRouter(
      navigatorKey: PushService.navigatorKey,
      initialLocation: '/splash',
      refreshListenable: AuthRefreshNotifier(ref),
      redirect: (context, state) {
        final auth = ref.read(authControllerProvider);
        final loc = state.matchedLocation;
        switch (auth.status) {
          case AuthStatus.checking:
            return loc == '/splash' ? null : '/splash';
          case AuthStatus.needsTenant:
            if (loc == '/welcome' || loc == '/school') return null;
            return StartupPrefs.welcomeSeen ? '/school' : '/welcome';
          case AuthStatus.needsSignIn:
            return _signedOutScreens.contains(loc) ? null : '/sign-in';
          case AuthStatus.authenticated:
            if (ref.read(appLockProvider).locked) return loc == '/unlock' ? null : '/unlock';
            return loc == '/splash' || loc == '/unlock' || _signedOutScreens.contains(loc) ? '/home' : null;
        }
      },
      routes: [
        GoRoute(path: '/splash', builder: (c, s) => const SplashScreen()),
        GoRoute(path: '/welcome', builder: (c, s) => const StaffWelcomeScreen()),
        GoRoute(path: '/school', builder: (c, s) => const SchoolScreen()),
        GoRoute(path: '/sign-in', builder: (c, s) => const SignInScreen()),
        GoRoute(path: '/forgot-password', builder: (c, s) => ForgotPasswordScreen(initialEmail: s.extra as String?)),
        GoRoute(path: '/unlock', builder: (c, s) => const UnlockScreen()),
        GoRoute(path: '/home', builder: (c, s) => const StaffShell()),
        GoRoute(path: '/notifications', builder: (c, s) => const NotificationsScreen()),
        GoRoute(path: '/class/:room', builder: (c, s) => ClassScreen(room: s.pathParameters['room']!)),
        GoRoute(
          path: '/take-attendance/:room',
          builder: (c, s) => TakeAttendanceScreen(
            room: s.pathParameters['room']!,
            day: DateTime.tryParse(s.uri.queryParameters['day'] ?? '') ?? today(),
          ),
        ),
        GoRoute(path: '/my-timetable', builder: (c, s) => const MyTimetableScreen()),
        GoRoute(path: '/give-homework', builder: (c, s) => GiveHomeworkScreen(room: s.uri.queryParameters['room'])),
        GoRoute(path: '/outbox', builder: (c, s) => const OutboxScreen()),
        GoRoute(path: '/compare/:id', builder: (c, s) => CompareAttendanceScreen(id: s.pathParameters['id']!)),
        GoRoute(path: '/fleet', builder: (c, s) => const FleetScreen()),
        GoRoute(path: '/offline-use', builder: (c, s) => const OfflineUseScreen()),
      ],
    );
