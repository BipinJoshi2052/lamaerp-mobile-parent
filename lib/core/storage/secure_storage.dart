import 'dart:convert';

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
  static const _kUser = 'session_user';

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

  /// Who the saved session belongs to, so the app can open while offline.
  static Future<void> saveUser(Map<String, dynamic> user) => _storage.write(key: _kUser, value: jsonEncode(user));

  static Future<Map?> get user async {
    final raw = await _storage.read(key: _kUser);
    if (raw == null) return null;
    try {
      return jsonDecode(raw) as Map;
    } catch (_) {
      return null;
    }
  }

  static Future<String?> get accessToken => _storage.read(key: _kAccessToken);
  static Future<String?> get refreshToken => _storage.read(key: _kRefreshToken);
  static Future<String?> get tenantIdentifier => _storage.read(key: _kTenantIdentifier);

  static Future<void> clearSession() async {
    await Future.wait([
      _storage.delete(key: _kAccessToken),
      _storage.delete(key: _kRefreshToken),
      _storage.delete(key: _kUser),
      // Tenant identifier is deliberately kept — signing out of one account on this device
      // shouldn't force re-entering the school code to sign in as someone else at the same school.
    ]);
  }
}
