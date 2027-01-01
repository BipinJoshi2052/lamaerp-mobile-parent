import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/config/app_kind.dart';
import 'core/push/push_providers.dart';
import 'core/push/push_service.dart';
import 'core/router/app_router.dart';
import 'core/storage/app_prefs.dart';
import 'core/storage/startup_prefs.dart';
import 'core/theme/app_colors.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/look.dart';
import 'features/auth/application/auth_controller.dart';
import 'features/auth/application/auth_state.dart';
import 'features/home/application/home_providers.dart';
import 'features/notifications/notification_providers.dart';
import 'l10n/l10n.dart';

Future<void> main() => startApp();

/// Starts either app. The staff app brings its own pages (see main_staff.dart).
Future<void> startApp({List<Override> overrides = const []}) async {
  WidgetsFlutterBinding.ensureInitialized();
  await StartupPrefs.load();
  LicenseRegistry.addLicense(_fontLicences);

  // Needs android/app/google-services.json + ios/Runner/GoogleService-Info.plist in place (see
  // FinalLamaErp's documentation/mobile-parent-app/push-notifications-setup.md). Without them this
  // throws, and the app works without notifications.
  try {
    await Firebase.initializeApp();
    FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
    await PushService.initLocalNotifications();
  } catch (e) {
    debugPrint('Push notifications unavailable: $e');
  }

  runApp(ProviderScope(overrides: overrides, child: const LamaSchoolApp()));
}

/// The fonts are free to use as long as their licence comes with the app (Profile > Licences).
Stream<LicenseEntry> _fontLicences() async* {
  for (final font in const ['Urbanist', 'Mukta']) {
    yield LicenseEntryWithLineBreaks([font], await rootBundle.loadString('assets/fonts/$font-OFL.txt'));
  }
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
    AppColors.isDark = _shouldBeDark(ref.read(lookProvider));
    ref.listenManual(lookProvider, (_, _) => _updateLook());
    PushService.onArrived = () {
      if (!mounted) return;
      ref.invalidate(unreadCountProvider);
      ref.invalidate(notificationsPageProvider);
    };
  }

  static bool _shouldBeDark(LookPref look) => switch (look) {
        LookPref.light => false,
        LookPref.dark => true,
        LookPref.sameAsPhone => WidgetsBinding.instance.platformDispatcher.platformBrightness == Brightness.dark,
      };

  @override
  void didChangePlatformBrightness() => _updateLook();

  /// Colours are read straight from [AppColors], so Flutter doesn't know which widgets depend on
  /// them. Every one is drawn again, in place: open pages and half-typed forms stay as they are.
  void _updateLook() {
    final dark = _shouldBeDark(ref.read(lookProvider));
    if (!mounted || dark == AppColors.isDark) return;
    AppColors.isDark = dark;
    // The only colours kept in a provider, so the only ones that would stay as they were.
    ref.invalidate(childColorsProvider);
    void redraw(Element element) {
      element.markNeedsBuild();
      element.visitChildren(redraw);
    }

    setState(() {});
    context.visitChildElements(redraw);
  }

  @override
  void dispose() {
    PushService.onArrived = null;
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
      title: AppInfo.name,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.current(),
      routerConfig: router,
      locale: ref.watch(appLocaleProvider),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
    );
  }
}
