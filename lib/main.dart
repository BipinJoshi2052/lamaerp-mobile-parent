import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/router/app_router.dart';
import 'core/storage/app_prefs.dart';
import 'core/storage/onboarding_flag.dart';
import 'core/theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // go_router's `redirect` runs synchronously, so this one flag is cached before runApp rather
  // than read from SharedPreferences on every redirect check.
  OnboardingFlag.seen = await AppPrefs.onboardingSeen;

  runApp(const ProviderScope(child: LamaSchoolApp()));
}

class LamaSchoolApp extends ConsumerWidget {
  const LamaSchoolApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(goRouterProvider);
    return MaterialApp.router(
      title: 'Lama School',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      routerConfig: router,
    );
  }
}
