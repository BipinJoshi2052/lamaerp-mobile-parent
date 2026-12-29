import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/config/app_kind.dart';
import '../../../core/network/api_result.dart';
import '../../../core/network/providers.dart';
import '../../../core/push/push_providers.dart';
import '../../../core/push/push_service.dart';
import '../../../core/storage/app_prefs.dart';
import '../../../core/storage/secure_storage.dart';
import '../../../core/storage/startup_prefs.dart';
import '../../../l10n/l10n.dart';
import '../data/auth_models.dart';
import '../data/auth_repository.dart';
import 'auth_state.dart';

final authRepositoryProvider = Provider((ref) => AuthRepository(ref.watch(apiClientProvider)));

final authControllerProvider = StateNotifierProvider<AuthController, AuthState>(
  (ref) => AuthController(
    ref.watch(authRepositoryProvider),
    ref.watch(pushServiceProvider),
    () => ref.read(l10nProvider),
  )..checkSession(),
);

class AuthController extends StateNotifier<AuthState> {
  final AuthRepository _repo;
  final PushService _push;
  final AppLocalizations Function() _l10n;
  AuthController(this._repo, this._push, this._l10n) : super(const AuthState.initial()) {
    _repo.onSessionExpired = _handleSessionExpired;
  }

  /// Returned by [signInWithPassword] when the password was right but a second code is needed:
  /// one we just emailed, or one from the user's authenticator app.
  static const pendingEmailCode = 'pending_2fa_email';
  static const pendingAuthenticatorCode = 'pending_2fa_authenticator';

  /// Called once at app start: is there a saved tenant + a usable session already?
  Future<void> checkSession() async {
    final tenantId = await SecureStorage.tenantIdentifier;
    if (tenantId == null) {
      state = state.copyWith(status: AuthStatus.needsTenant);
      return;
    }

    final access = await SecureStorage.accessToken;
    if (access == null) {
      state = state.copyWith(status: AuthStatus.needsSignIn);
      // Re-fetch the org's branding for the sign-in screen header — a cold restart has the
      // tenant identifier in storage but not the display info (name/logo), which only ever
      // lived in memory from the last resolve call.
      _loadSchoolInfo(tenantId);
      return;
    }

    final me = await _repo.fetchMe();
    if (me.ok && me.data != null) {
      await SecureStorage.saveUser(me.data!.toJson());
      await _enter(me.data!);
      _loadSchoolInfo(tenantId);
      unawaited(_push.start());
      return;
    }

    if (me.statusCode == 401) {
      // Access token invalid/expired and refresh (tried inside fetchMe's own 401 handling)
      // was rejected too — back to sign-in, but the school is still remembered.
      await SecureStorage.clearSession();
      state = state.copyWith(status: AuthStatus.needsSignIn, wasSignedOut: true);
      return;
    }

    // Offline, or the server is having trouble: that says nothing about the session, so keep it
    // and open the app as the last known user. If the session really is dead, the first request
    // that gets through reports it via onSessionExpired.
    final saved = await SecureStorage.user;
    if (saved != null) {
      await _enter(CurrentUser.fromJson(saved));
      _loadSchoolInfo(tenantId);
      unawaited(_push.start());
    } else {
      state = state.copyWith(status: AuthStatus.needsSignIn);
    }
  }

  /// The school's name and logo aren't stored, so a restarted app has to ask for them again.
  void _loadSchoolInfo(String tenantId) {
    unawaited(_repo.resolveTenant(tenantId).then((r) {
      if (mounted && r.ok && r.data != null) state = state.copyWith(tenant: r.data);
    }));
  }

  /// For when the app was opened without internet and the school's name is still missing.
  Future<void> loadSchoolIfMissing() async {
    final tenantId = await SecureStorage.tenantIdentifier;
    if (mounted && state.tenant == null && tenantId != null) _loadSchoolInfo(tenantId);
  }

  Future<void> _enter(CurrentUser user) async {
    final setupDone = await AppPrefs.isSetupDone(user.userId);
    if (!mounted) return;
    state = state.copyWith(status: AuthStatus.authenticated, user: user, needsSetup: !setupDone, wasSignedOut: false);
  }

  /// The pages after a first sign-in are finished: the router opens Home.
  Future<void> completeSetup() async {
    final userId = state.user?.userId;
    if (userId != null) await AppPrefs.setSetupDone(userId);
    if (mounted) state = state.copyWith(needsSetup: false);
  }

  /// Makes sure the school is known before a request that needs it. An app made for one school
  /// looks up its own code; one that serves many has already asked for it, and knows it again after
  /// a restart from the last sign-in.
  Future<String?> _ensureSchool() async {
    if (state.tenant != null) return null;
    final code = AppInfo.schoolCode ?? await SecureStorage.tenantIdentifier;
    if (code == null) return _l10n().errorEnterSchoolCodeFirst;
    return resolveTenant(code);
  }

  Future<void> _handleSessionExpired() async {
    if (state.status != AuthStatus.authenticated) return;
    _push.forgetRegistration();
    state = state.copyWith(status: AuthStatus.needsSignIn, clearUser: true, wasSignedOut: true);
    await SecureStorage.clearSession();
  }

  Future<String?> resolveTenant(String codeOrDomain) async {
    final result = await _repo.resolveTenant(codeOrDomain);
    if (!result.ok || result.data == null) return result.error ?? _l10n().errorVerifySchool;

    state = state.copyWith(tenant: result.data, status: AuthStatus.needsSignIn);
    return null;
  }

  Future<String?> requestEmailCode(String email) async {
    final schoolError = await _ensureSchool();
    if (schoolError != null) return schoolError;
    final tenantId = state.tenant!.identifier;
    final result = await _repo.requestEmailCode(email, tenantId: tenantId);
    return result.ok ? null : result.error;
  }

  Future<String?> verifyEmailCode(String email, String code) async {
    final schoolError = await _ensureSchool();
    if (schoolError != null) return schoolError;
    final tenantId = state.tenant!.identifier;
    final result = await _repo.verifyEmailCode(email, code, tenantId: tenantId);
    return _handleLoginResult(result);
  }

  /// Null on success, one of the pending constants above, or an error message to show.
  Future<String?> signInWithPassword(String email, String password, {String? otp}) async {
    final schoolError = await _ensureSchool();
    if (schoolError != null) return schoolError;
    final tenantId = state.tenant!.identifier;
    final result = await _repo.signInWithPassword(email, password, tenantId: tenantId, otp: otp);
    return _handleLoginResult(result);
  }

  Future<String?> requestPasswordReset(String email) async {
    final schoolError = await _ensureSchool();
    if (schoolError != null) return schoolError;
    final tenantId = state.tenant!.identifier;
    final result = await _repo.requestPasswordReset(email, tenantId: tenantId);
    return result.ok ? null : result.error;
  }

  Future<String?> _handleLoginResult(ApiResult<LoginResult> result) async {
    if (!result.ok || result.data == null) return result.error ?? _l10n().errorSignInFailed;
    final login = result.data!;

    if (login.twoFactorRequired) {
      return login.pendingFactor == 'authenticator' ? pendingAuthenticatorCode : pendingEmailCode;
    }
    if (!login.hasTokens) return _l10n().errorSignInFailed;
    if (AppInfo.isStaff && const {'parent', 'student'}.contains(login.role.trim().toLowerCase())) return _l10n().staffOnly;

    // Tenant identifier is only persisted once sign-in actually succeeds — resolving an
    // organization alone shouldn't commit to it as "the remembered school" on this device.
    final tenant = state.tenant;
    await SecureStorage.saveSession(
      accessToken: login.accessToken!,
      refreshToken: login.refreshToken!,
      tenantIdentifier: tenant?.identifier ?? login.tenantIdentifier ?? '',
    );

    final user = CurrentUser(
      userId: login.userId,
      name: login.name,
      email: login.email,
      role: login.role,
      tenantIdentifier: login.tenantIdentifier,
      tenantVerticalName: null,
    );
    await SecureStorage.saveUser(user.toJson());
    // A student may have signed in after choosing "parent". The account is what counts from here on.
    if (!AppInfo.isStaff) await StartupPrefs.setRole(user.isStudent ? SignInRole.student : SignInRole.parent);

    await _enter(user);
    unawaited(_push.start());
    return null;
  }

  Future<void> signOut() async {
    // Deactivate while the access token is still valid — it's cleared right after.
    await _push.deactivate();
    await _repo.signOut();
    await SecureStorage.clearSession();
    await StartupPrefs.forgetRole();
    state = state.copyWith(status: AuthStatus.needsSignIn, clearUser: true);
  }

  /// Fully forgets the school too — the "Cancel"/"switch organization" action.
  Future<void> forgetTenant() async {
    await SecureStorage.clearSession();
    state = const AuthState.initial().copyWith(status: AuthStatus.needsTenant);
  }
}
