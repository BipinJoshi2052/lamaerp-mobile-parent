import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Access/refresh tokens and the resolved tenant identifier — never in SharedPreferences.
/// Everything else per-device but non-secret (remembered school code input, language, date
/// format) lives in AppPrefs instead.
class SecureStorage {
  SecureStorage._();
  static const _storage = FlutterSecureStorage();

  static const _kAccessToken = 'access_token';
  static const _kRefreshToken = 'refresh_token';
  static const _kTenantIdentifier = 'tenant_identifier';

  static Future<void> saveSession({
    required String accessToken,
    required String refreshToken,
    required String tenantIdentifier,
  }) async {
    await Future.wait([
      _storage.write(key: _kAccessToken, value: accessToken),
      _storage.write(key: _kRefreshToken, value: refreshToken),
      _storage.write(key: _kTenantIdentifier, value: tenantIdentifier),
    ]);
  }

  static Future<void> saveTokens({required String accessToken, required String refreshToken}) async {
    await Future.wait([
      _storage.write(key: _kAccessToken, value: accessToken),
      _storage.write(key: _kRefreshToken, value: refreshToken),
    ]);
  }

  static Future<String?> get accessToken => _storage.read(key: _kAccessToken);
  static Future<String?> get refreshToken => _storage.read(key: _kRefreshToken);
  static Future<String?> get tenantIdentifier => _storage.read(key: _kTenantIdentifier);

  static Future<void> clearSession() async {
    await Future.wait([
      _storage.delete(key: _kAccessToken),
      _storage.delete(key: _kRefreshToken),
      // Tenant identifier is deliberately kept — signing out of one account on this device
      // shouldn't force re-entering the school code to sign in as someone else at the same school.
    ]);
  }
}
