import '../data/auth_models.dart';

enum AuthStatus { checking, needsTenant, needsSignIn, authenticated }

class AuthState {
  final AuthStatus status;
  final TenantInfo? tenant;
  final CurrentUser? user;

  /// Signed in, but not yet through the pages shown after a first sign-in (SetupScreen).
  final bool needsSetup;

  const AuthState({required this.status, this.tenant, this.user, this.needsSetup = false});

  const AuthState.initial() : this(status: AuthStatus.checking);

  AuthState copyWith({AuthStatus? status, TenantInfo? tenant, CurrentUser? user, bool? needsSetup, bool clearUser = false}) =>
      AuthState(
        status: status ?? this.status,
        tenant: tenant ?? this.tenant,
        user: clearUser ? null : (user ?? this.user),
        needsSetup: needsSetup ?? this.needsSetup,
      );
}
