import '../data/auth_models.dart';

enum AuthStatus { checking, needsTenant, needsSignIn, authenticated }

class AuthState {
  final AuthStatus status;
  final TenantInfo? tenant;
  final CurrentUser? user;

  const AuthState({required this.status, this.tenant, this.user});

  const AuthState.initial() : this(status: AuthStatus.checking);

  AuthState copyWith({AuthStatus? status, TenantInfo? tenant, CurrentUser? user, bool clearUser = false}) =>
      AuthState(
        status: status ?? this.status,
        tenant: tenant ?? this.tenant,
        user: clearUser ? null : (user ?? this.user),
      );
}
