import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/network/api_result.dart';
import '../../../core/network/providers.dart';
import '../../../core/storage/secure_storage.dart';
import '../data/auth_models.dart';
import '../data/auth_repository.dart';
import 'auth_state.dart';

final authRepositoryProvider = Provider((ref) => AuthRepository(ref.watch(apiClientProvider)));

final authControllerProvider = StateNotifierProvider<AuthController, AuthState>(
  (ref) => AuthController(ref.watch(authRepositoryProvider))..checkSession(),
);

class AuthController extends StateNotifier<AuthState> {
  final AuthRepository _repo;
  AuthController(this._repo) : super(const AuthState.initial());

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
      unawaited(_repo.resolveTenant(tenantId).then((r) {
        if (r.ok && r.data != null) state = state.copyWith(tenant: r.data);
      }));
      return;
    }

    final me = await _repo.fetchMe();
    if (me.ok && me.data != null) {
      state = state.copyWith(status: AuthStatus.authenticated, user: me.data);
    } else {
      // Access token invalid/expired and refresh (tried inside fetchMe's own 401 handling)
      // didn't pan out either — back to sign-in, but the school is still remembered.
      await SecureStorage.clearSession();
      state = state.copyWith(status: AuthStatus.needsSignIn);
    }
  }

  Future<String?> resolveTenant(String codeOrDomain) async {
    final result = await _repo.resolveTenant(codeOrDomain);
    if (!result.ok || result.data == null) return result.error ?? 'Could not verify that organization.';

    state = state.copyWith(tenant: result.data, status: AuthStatus.needsSignIn);
    return null;
  }

  Future<String?> requestEmailCode(String email) async {
    final result = await _repo.requestEmailCode(email);
    return result.ok ? null : result.error;
  }

  Future<String?> verifyEmailCode(String email, String code) async {
    final result = await _repo.verifyEmailCode(email, code);
    return _handleLoginResult(result);
  }

  Future<String?> signInWithPassword(String email, String password) async {
    final result = await _repo.signInWithPassword(email, password);
    return _handleLoginResult(result);
  }

  Future<String?> _handleLoginResult(ApiResult<LoginResult> result) async {
    if (!result.ok || result.data == null) return result.error ?? 'Sign in failed. Please try again.';
    final login = result.data!;

    if (login.twoFactorRequired) {
      return 'pending_2fa';
    }
    if (!login.hasTokens) return 'Sign in failed. Please try again.';

    // Tenant identifier is only persisted once sign-in actually succeeds — resolving an
    // organization alone shouldn't commit to it as "the remembered school" on this device.
    final tenant = state.tenant;
    await SecureStorage.saveSession(
      accessToken: login.accessToken!,
      refreshToken: login.refreshToken!,
      tenantIdentifier: tenant?.identifier ?? login.tenantIdentifier ?? '',
    );

    state = state.copyWith(
      status: AuthStatus.authenticated,
      user: CurrentUser(
        userId: login.userId,
        name: login.name,
        email: login.email,
        role: login.role,
        tenantIdentifier: login.tenantIdentifier,
        tenantVerticalName: null,
      ),
    );
    return null;
  }

  Future<void> signOut() async {
    await _repo.signOut();
    await SecureStorage.clearSession();
    state = state.copyWith(status: AuthStatus.needsSignIn, clearUser: true);
  }

  /// Fully forgets the school too — the "Cancel"/"switch organization" action.
  Future<void> forgetTenant() async {
    await SecureStorage.clearSession();
    state = const AuthState.initial().copyWith(status: AuthStatus.needsTenant);
  }
}
