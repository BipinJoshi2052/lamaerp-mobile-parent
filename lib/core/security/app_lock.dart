import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:local_auth/local_auth.dart';

import '../../features/auth/application/auth_controller.dart';
import '../../features/auth/application/auth_state.dart';
import '../../l10n/l10n.dart';
import '../storage/app_prefs.dart';
import '../storage/startup_prefs.dart';
import '../theme/app_colors.dart';

typedef AppLock = ({bool enabled, bool locked});

/// Asks for a face, a fingerprint or the phone's own PIN when the app is opened. It guards an
/// account that is already signed in on this phone; it isn't another way of signing in.
final appLockProvider = StateNotifierProvider<AppLockController, AppLock>((ref) {
  final controller = AppLockController();
  // Signing out ends it, so the next person to sign in here chooses for themselves.
  ref.listen(authControllerProvider.select((s) => s.status), (_, status) {
    if (status == AuthStatus.needsSignIn || status == AuthStatus.needsTenant) controller.reset();
  });
  return controller;
});

/// False on a phone with no screen lock at all, where there is nothing to ask for.
final canLockProvider = FutureProvider<bool>((ref) async {
  try {
    return await LocalAuthentication().isDeviceSupported();
  } on PlatformException {
    return false;
  } on MissingPluginException {
    return false;
  }
});

class AppLockController extends StateNotifier<AppLock> {
  AppLockController() : super((enabled: StartupPrefs.appLock, locked: StartupPrefs.appLock));

  final _auth = LocalAuthentication();

  Future<bool> _confirm(String reason) async {
    try {
      return await _auth.authenticate(localizedReason: reason, options: const AuthenticationOptions(stickyAuth: true));
    } on PlatformException {
      return false;
    }
  }

  Future<bool> unlock(String reason) async {
    final ok = await _confirm(reason);
    if (ok && mounted) state = (enabled: true, locked: false);
    return ok;
  }

  /// Turning it on or off both need the person to prove it's them.
  Future<bool> setEnabled(bool value, String reason) async {
    if (!await _confirm(reason)) return false;
    await AppPrefs.setAppLock(value);
    if (mounted) state = (enabled: value, locked: false);
    return true;
  }

  Future<void> reset() async {
    if (!state.enabled) return;
    state = (enabled: false, locked: false);
    await AppPrefs.setAppLock(false);
  }
}

/// The on/off switch. Takes no space on a phone that can't do it.
class AppLockSwitch extends ConsumerWidget {
  const AppLockSwitch({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final supported = ref.watch(canLockProvider).maybeWhen(data: (v) => v, orElse: () => false);
    if (!supported) return const SizedBox.shrink();
    return SwitchListTile(
      value: ref.watch(appLockProvider).enabled,
      activeTrackColor: AppColors.primary,
      secondary: const Icon(Icons.fingerprint_rounded),
      title: Text(l10n.appLock),
      subtitle: Text(l10n.appLockBody),
      onChanged: (value) async {
        final messenger = ScaffoldMessenger.of(context);
        final ok = await ref.read(appLockProvider.notifier).setEnabled(value, l10n.appLockReason);
        if (!ok) messenger.showSnackBar(SnackBar(content: Text(l10n.appLockFailed)));
      },
    );
  }
}
