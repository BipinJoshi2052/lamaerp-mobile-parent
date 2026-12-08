import '../../../core/network/api_client.dart';
import '../../../core/network/api_result.dart';
import 'auth_models.dart';

class AuthRepository {
  final ApiClient _api;
  AuthRepository(this._api);

  /// The school-code (or full domain) resolve step — tried before the tenant identifier is known,
  /// so the header carries the raw code the user typed.
  Future<ApiResult<TenantInfo>> resolveTenant(String codeOrDomain) => _api.get<TenantInfo>(
        '/api/auth/tenant/resolve',
        requireAuth: false,
        tenantIdOverride: codeOrDomain,
        fromData: (d) => TenantInfo.fromJson(d as Map),
      );

  Future<ApiResult<bool>> requestEmailCode(String email) => _api.post<bool>(
        '/api/auth/tenant/login/email-code/request',
        requireAuth: false,
        body: {'Email': email},
        fromData: (_) => true,
      );

  Future<ApiResult<LoginResult>> verifyEmailCode(String email, String code, {bool rememberMe = true}) =>
      _api.post<LoginResult>(
        '/api/auth/tenant/login/email-code/verify',
        requireAuth: false,
        body: {'Email': email, 'Code': code, 'RememberMe': rememberMe},
        fromData: (d) => LoginResult.fromJson(d as Map),
      );

  /// NOTE: this endpoint still requires a Cloudflare Turnstile token whenever the backend has one
  /// configured (see TenantLoginCommandHandler) — native apps have no way to solve that challenge.
  /// Until that's resolved, this call will fail with "Please complete the verification challenge"
  /// on any environment where Turnstile is actually on. Email-code sign-in (above) has no such
  /// requirement and is the path that actually works end-to-end today.
  Future<ApiResult<LoginResult>> signInWithPassword(String email, String password, {bool rememberMe = true}) =>
      _api.post<LoginResult>(
        '/api/auth/tenant/login',
        requireAuth: false,
        body: {'Email': email, 'Password': password, 'RememberMe': rememberMe},
        fromData: (d) => LoginResult.fromJson(d as Map),
      );

  Future<ApiResult<CurrentUser>> fetchMe() => _api.get<CurrentUser>(
        '/api/auth/me',
        fromData: (d) => CurrentUser.fromJson(d as Map),
      );

  Future<void> signOut() async {
    await _api.post('/api/auth/logout', requireAuth: false);
  }
}
