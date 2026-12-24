import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/push/push_providers.dart';
import 'core/push/push_service.dart';
import 'core/router/app_router.dart';
import 'core/storage/app_prefs.dart';
import 'core/storage/onboarding_flag.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/application/auth_controller.dart';
import 'features/auth/application/auth_state.dart';
import 'features/notifications/notification_providers.dart';
import 'l10n/l10n.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // go_router's `redirect` runs synchronously, so this one flag is cached before runApp rather
  // than read from SharedPreferences on every redirect check.
  OnboardingFlag.seen = await AppPrefs.onboardingSeen;

  // Needs android/app/google-services.json + ios/Runner/GoogleService-Info.plist in place (see
  // FinalLamaErp's documentation/mobile-parent-app/push-notifications-setup.md) — missing the
  // iOS plist throws here; missing the Android json instead fails the Gradle build itself,
  // before this ever runs.
  try {
    await Firebase.initializeApp();
    FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
    await PushService.initLocalNotifications();
  } catch (e) {
    debugPrint('Push notifications unavailable: $e');
  }

  runApp(const ProviderScope(child: LamaSchoolApp()));
}

class LamaSchoolApp extends ConsumerStatefulWidget {
  const LamaSchoolApp({super.key});

  @override
  ConsumerState<LamaSchoolApp> createState() => _LamaSchoolAppState();
}

class _LamaSchoolAppState extends ConsumerState<LamaSchoolApp> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Re-registers on every resume, not just at sign-in — picks up a token rotation, or a user
    // who denied the OS prompt and later enabled notifications from Settings, without needing
    // to reinstall. `start()` dedupes internally, so this is a cheap no-op most of the time.
    if (state == AppLifecycleState.resumed &&
        ref.read(authControllerProvider).status == AuthStatus.authenticated) {
      ref.read(pushServiceProvider).start();
      ref.invalidate(unreadCountProvider);
    }
  }

  @override
  Widget build(BuildContext context) {
    final router = ref.watch(goRouterProvider);
    return MaterialApp.router(
      title: 'Lama School',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      routerConfig: router,
      locale: ref.watch(appLocaleProvider),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
    );
  }
}
