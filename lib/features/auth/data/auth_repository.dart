import '../../../core/network/api_client.dart';
import '../../../core/network/api_result.dart';
import '../../../core/storage/secure_storage.dart';
import 'auth_models.dart';

class AuthRepository {
  final ApiClient _api;
  AuthRepository(this._api);

  set onSessionExpired(void Function() callback) => _api.onSessionExpired = callback;

  /// The school-code (or full domain) resolve step — tried before the tenant identifier is known,
  /// so the header carries the raw code the user typed.
  Future<ApiResult<TenantInfo>> resolveTenant(String codeOrDomain) => _api.get<TenantInfo>(
        '/api/auth/tenant/resolve',
        requireAuth: false,
        tenantIdOverride: codeOrDomain,
        fromData: (d) => TenantInfo.fromJson(d as Map),
      );

  Future<ApiResult<bool>> requestEmailCode(String email, {required String tenantId}) => _api.post<bool>(
        '/api/auth/tenant/login/email-code/request',
        requireAuth: false,
        tenantIdOverride: tenantId,
        body: {'Email': email},
        fromData: (_) => true,
      );

  Future<ApiResult<LoginResult>> verifyEmailCode(
    String email,
    String code, {
    required String tenantId,
    bool rememberMe = true,
  }) =>
      _api.post<LoginResult>(
        '/api/auth/tenant/login/email-code/verify',
        requireAuth: false,
        tenantIdOverride: tenantId,
        body: {'Email': email, 'Code': code, 'RememberMe': rememberMe},
        fromData: (d) => LoginResult.fromJson(d as Map),
      );

  Future<ApiResult<LoginResult>> signInWithPassword(
    String email,
    String password, {
    required String tenantId,
    String? otp,
    bool rememberMe = true,
  }) =>
      _api.post<LoginResult>(
        '/api/auth/tenant/login',
        requireAuth: false,
        tenantIdOverride: tenantId,
        body: {'Email': email, 'Password': password, 'RememberMe': rememberMe, if (otp != null) 'Otp': otp},
        fromData: (d) => LoginResult.fromJson(d as Map),
      );

  Future<ApiResult<CurrentUser>> fetchMe() => _api.get<CurrentUser>(
        '/api/auth/me',
        fromData: (d) => CurrentUser.fromJson(d as Map),
      );

  /// Emails a reset link that opens the school's web portal. The backend always answers OK, so it
  /// never reveals whether the email has an account.
  Future<ApiResult<bool>> requestPasswordReset(String email, {required String tenantId}) => _api.post<bool>(
        '/api/auth/request-password-reset',
        requireAuth: false,
        tenantIdOverride: tenantId,
        body: {'Email': email},
        fromData: (_) => true,
      );

  /// /logout only clears browser cookies, which this app doesn't use. /revoke is what makes the
  /// server stop accepting this device's tokens.
  Future<void> signOut() async {
    // Twice at most: if the access token had expired, the first call is answered with a fresh pair
    // (see ApiClient), and that new pair has to be cancelled as well.
    for (var attempt = 0; attempt < 2; attempt++) {
      final accessToken = await SecureStorage.accessToken;
      final refreshToken = await SecureStorage.refreshToken;
      if (accessToken == null) return;
      await _api.post('/api/auth/revoke', body: {'AccessToken': accessToken, 'RefreshToken': refreshToken});
      if (await SecureStorage.refreshToken == refreshToken) return;
    }
  }
}
