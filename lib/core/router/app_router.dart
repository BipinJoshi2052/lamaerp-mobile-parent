import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../config/feature_flags.dart';
import '../security/app_lock.dart';
import '../storage/startup_prefs.dart';
import '../../features/auth/application/auth_controller.dart';
import '../../features/auth/application/auth_state.dart';
import '../../features/auth/presentation/forgot_password_screen.dart';
import '../../features/auth/presentation/role_screen.dart';
import '../../features/auth/presentation/setup_screen.dart';
import '../../features/auth/presentation/sign_in_screen.dart';
import '../../features/auth/presentation/splash_screen.dart';
import '../../features/auth/presentation/unlock_screen.dart';
import '../../features/auth/presentation/welcome_screen.dart';
import '../../features/home/presentation/home_shell.dart';
import '../../features/add_child/add_child_screen.dart';
import '../../features/attendance/attendance_screen.dart';
import '../../features/bus/bus_screen.dart';
import '../../features/calendar/calendar_screen.dart';
import '../../features/compare/compare_screen.dart';
import '../../features/exams/exams_screen.dart';
import '../../features/exams/report_card_screen.dart';
import '../../features/fees/fee_invoice_screen.dart';
import '../../features/fees/fee_models.dart';
import '../../features/fees/fees_tab.dart';
import '../../features/homework/homework_list_screen.dart';
import '../../features/homework/homework_detail_screen.dart';
import '../../features/notifications/notifications_screen.dart';
import '../../features/results/results_screen.dart';
import '../../features/timetable/timetable_screen.dart';
import '../../features/leave/leave_screen.dart';
import '../push/push_service.dart';

/// The screens for someone who isn't signed in.
const _signedOutScreens = {'/welcome', '/role', '/sign-in', '/forgot-password'};

final goRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    navigatorKey: PushService.navigatorKey,
    initialLocation: '/splash',
    refreshListenable: _AuthRefreshNotifier(ref),
    redirect: (context, state) {
      final auth = ref.read(authControllerProvider);
      final loc = state.matchedLocation;

      switch (auth.status) {
        case AuthStatus.checking:
          return loc == '/splash' ? null : '/splash';
        case AuthStatus.needsTenant:
        case AuthStatus.needsSignIn:
          if (_signedOutScreens.contains(loc)) return null;
          // The first screen exists to choose a language, so without a choice it's skipped.
          if (!StartupPrefs.welcomeSeen && ref.read(nepaliLanguageEnabledProvider)) return '/welcome';
          return StartupPrefs.role == null ? '/role' : '/sign-in';
        case AuthStatus.authenticated:
          if (auth.needsSetup) return loc == '/setup' ? null : '/setup';
          if (ref.read(appLockProvider).locked) return loc == '/unlock' ? null : '/unlock';
          return loc == '/splash' || loc == '/setup' || loc == '/unlock' || _signedOutScreens.contains(loc) ? '/home' : null;
      }
    },
    routes: [
      GoRoute(path: '/splash', builder: (c, s) => const SplashScreen()),
      GoRoute(path: '/welcome', builder: (c, s) => const WelcomeScreen()),
      GoRoute(path: '/role', builder: (c, s) => const RoleScreen()),
      GoRoute(path: '/unlock', builder: (c, s) => const UnlockScreen()),
      GoRoute(path: '/setup', builder: (c, s) => const SetupScreen()),
      GoRoute(path: '/sign-in', builder: (c, s) => const SignInScreen()),
      GoRoute(
        path: '/forgot-password',
        builder: (c, s) => ForgotPasswordScreen(initialEmail: s.extra as String?),
      ),
      GoRoute(path: '/home', builder: (c, s) => const HomeShell()),
      // These follow the child chosen in the app, so none of them carries one in its address.
      GoRoute(path: '/attendance', builder: (c, s) => const AttendanceScreen()),
      GoRoute(path: '/homework', builder: (c, s) => const HomeworkListScreen()),
      GoRoute(
        path: '/homework/:studentUserId/:homeworkId',
        builder: (c, s) => HomeworkDetailScreen(
          studentUserId: s.pathParameters['studentUserId']!,
          homeworkId: s.pathParameters['homeworkId']!,
        ),
      ),
      GoRoute(path: '/results', builder: (c, s) => const ResultsScreen()),
      GoRoute(path: '/timetable', builder: (c, s) => const TimetableScreen()),
      GoRoute(path: '/leave', builder: (c, s) => const LeaveScreen()),
      GoRoute(path: '/exams', builder: (c, s) => const ExamsScreen()),
      GoRoute(path: '/bus', builder: (c, s) => const BusScreen()),
      GoRoute(path: '/add-child', builder: (c, s) => const AddChildScreen()),
      GoRoute(path: '/compare', builder: (c, s) => const CompareScreen()),
      GoRoute(
        path: '/report-card/:studentUserId/:examId',
        builder: (c, s) => ReportCardScreen(
          studentUserId: s.pathParameters['studentUserId']!,
          examId: s.pathParameters['examId']!,
        ),
      ),
      GoRoute(path: '/fees', builder: (c, s) => const FeesTab()),
      GoRoute(path: '/fee-invoice', builder: (c, s) => FeeInvoiceScreen(invoice: s.extra as FeeInvoice?)),
      GoRoute(path: '/calendar', builder: (c, s) => const CalendarScreen()),
      GoRoute(path: '/notifications', builder: (c, s) => const NotificationsScreen()),
      GoRoute(path: '/notices', builder: (c, s) => const NotificationsScreen(noticesOnly: true)),
    ],
  );
});

/// Bridges Riverpod's authControllerProvider and appLockProvider changes into go_router's Listenable-based
/// refresh mechanism, so a sign-in/sign-out immediately re-evaluates `redirect` above.
class _AuthRefreshNotifier extends ChangeNotifier {
  _AuthRefreshNotifier(Ref ref) {
    ref.listen(authControllerProvider, (_, _) => notifyListeners());
    ref.listen(appLockProvider, (_, _) => notifyListeners());
  }
}
