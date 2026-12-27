import '../data/auth_models.dart';

enum AuthStatus { checking, needsTenant, needsSignIn, authenticated }

class AuthState {
  final AuthStatus status;
  final TenantInfo? tenant;
  final CurrentUser? user;

  /// Signed in, but not yet through the pages shown after a first sign-in (SetupScreen).
  final bool needsSetup;

  /// The server ended the session, e.g. after a password change. The sign-in page says so.
  final bool wasSignedOut;

  const AuthState({required this.status, this.tenant, this.user, this.needsSetup = false, this.wasSignedOut = false});

  const AuthState.initial() : this(status: AuthStatus.checking);

  AuthState copyWith({
    AuthStatus? status,
    TenantInfo? tenant,
    CurrentUser? user,
    bool? needsSetup,
    bool? wasSignedOut,
    bool clearUser = false,
  }) =>
      AuthState(
        status: status ?? this.status,
        tenant: tenant ?? this.tenant,
        user: clearUser ? null : (user ?? this.user),
        needsSetup: needsSetup ?? this.needsSetup,
        wasSignedOut: wasSignedOut ?? this.wasSignedOut,
      );
}
