import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../storage/onboarding_flag.dart';
import '../../features/auth/application/auth_controller.dart';
import '../../features/auth/application/auth_state.dart';
import '../../features/auth/presentation/onboarding_screen.dart';
import '../../features/auth/presentation/sign_in_screen.dart';
import '../../features/auth/presentation/sign_in_password_screen.dart';
import '../../features/auth/presentation/splash_screen.dart';
import '../../features/auth/presentation/verify_email_code_screen.dart';
import '../../features/home/presentation/home_shell.dart';
import '../../features/attendance/attendance_screen.dart';
import '../../features/homework/homework_list_screen.dart';
import '../../features/homework/homework_detail_screen.dart';
import '../../features/homework/homework_models.dart';
import '../../features/results/results_screen.dart';
import '../../features/timetable/timetable_screen.dart';
import '../../features/leave/leave_screen.dart';
import '../../features/menu/menu_tab.dart';
import '../../features/placeholder/coming_soon_screen.dart';

final goRouterProvider = Provider<GoRouter>((ref) {
  final auth = ref.watch(authControllerProvider);

  return GoRouter(
    initialLocation: '/splash',
    refreshListenable: _AuthRefreshNotifier(ref),
    redirect: (context, state) {
      final status = auth.status;
      final loc = state.matchedLocation;
      final onSplash = loc == '/splash';
      final onOnboarding = loc == '/onboarding';
      final onTenant = loc == '/sign-in';
      final onAuthFlow = loc.startsWith('/sign-in') || loc == '/verify-email-code';

      if (status == AuthStatus.checking) {
        return onSplash ? null : '/splash';
      }
      if (status == AuthStatus.needsTenant) {
        if (onOnboarding || onTenant) return null;
        return OnboardingFlag.seen ? '/sign-in' : '/onboarding';
      }
      if (status == AuthStatus.needsSignIn) {
        return onAuthFlow ? null : '/sign-in';
      }
      // authenticated
      if (onSplash || onOnboarding || onAuthFlow) return '/home';
      return null;
    },
    routes: [
      GoRoute(path: '/splash', builder: (c, s) => const SplashScreen()),
      GoRoute(path: '/onboarding', builder: (c, s) => const OnboardingScreen()),
      GoRoute(path: '/sign-in', builder: (c, s) => const SignInScreen()),
      GoRoute(path: '/sign-in/password', builder: (c, s) => const SignInPasswordScreen()),
      GoRoute(path: '/verify-email-code', builder: (c, s) => VerifyEmailCodeScreen(email: s.extra as String? ?? '')),
      GoRoute(path: '/home', builder: (c, s) => const HomeShell()),
      GoRoute(
        path: '/attendance/:studentUserId',
        builder: (c, s) => AttendanceScreen(studentUserId: s.pathParameters['studentUserId']!),
      ),
      GoRoute(
        path: '/homework/:studentUserId',
        builder: (c, s) => HomeworkListScreen(studentUserId: s.pathParameters['studentUserId']!),
      ),
      GoRoute(
        path: '/homework/:studentUserId/:homeworkId',
        builder: (c, s) => HomeworkDetailScreen(
          studentUserId: s.pathParameters['studentUserId']!,
          homeworkId: s.pathParameters['homeworkId']!,
          preloaded: s.extra as HomeworkItem?,
        ),
      ),
      GoRoute(
        path: '/results/:studentId',
        builder: (c, s) => ResultsScreen(studentId: s.pathParameters['studentId']!),
      ),
      GoRoute(
        path: '/timetable/:studentUserId',
        builder: (c, s) => TimetableScreen(studentUserId: s.pathParameters['studentUserId']!),
      ),
      GoRoute(
        path: '/leave/:studentUserId',
        builder: (c, s) => LeaveScreen(studentUserId: s.pathParameters['studentUserId']!),
      ),
      GoRoute(path: '/menu', builder: (c, s) => const MenuScreen()),
      GoRoute(
        path: '/coming-soon/:title',
        builder: (c, s) => ComingSoonScreen(title: Uri.decodeComponent(s.pathParameters['title']!)),
      ),
    ],
  );
});

/// Bridges Riverpod's authControllerProvider changes into go_router's Listenable-based
/// refresh mechanism, so a sign-in/sign-out immediately re-evaluates `redirect` above.
class _AuthRefreshNotifier extends ChangeNotifier {
  _AuthRefreshNotifier(Ref ref) {
    ref.listen(authControllerProvider, (_, __) => notifyListeners());
  }
}
