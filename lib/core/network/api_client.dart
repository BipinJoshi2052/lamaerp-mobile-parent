import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../../l10n/l10n.dart';
import '../storage/secure_storage.dart';
import 'api_config.dart';
import 'api_result.dart';

/// Thin HTTP layer for the tenant API: attaches X-Tenant-Id/X-Client-Type/bearer token, unwraps
/// the backend's uniform `{ success, data, message }` envelope (every /api/* response is wrapped
/// in this by the gateway's ResponseEnvelopeMiddleware — see src/ApiGateway/Middleware in the main
/// repo), and transparently refreshes the access token once on a 401 before giving up. Mirrors the
/// existing MAUI Parents app's own ApiClient (src/Mobile/School/Parents/Services/ApiClient.cs).
///
/// `data` fields inside the envelope are camelCase — see the casing note in auth_models.dart.
class ApiClient {
  final Dio _dio;

  /// Read at the moment a message is needed, so it follows the current language.
  final AppLocalizations Function() _l10n;

  /// The refresh in progress, if any. Refresh tokens are single-use, so requests that hit a 401
  /// together must share one refresh instead of each spending (or skipping) it.
  Future<_RefreshOutcome>? _refreshInFlight;

  /// Called when the server has rejected both the access and refresh tokens.
  void Function()? onSessionExpired;

  ApiClient({required AppLocalizations Function() l10n})
      : _l10n = l10n,
        _dio = Dio(BaseOptions(
          baseUrl: ApiConfig.baseUrl,
          connectTimeout: const Duration(seconds: 20),
          receiveTimeout: const Duration(seconds: 20),
          // We unwrap the envelope and branch on `success` ourselves — Dio throwing on 4xx/5xx
          // would just mean catching DioException and re-reading the same body.
          validateStatus: (_) => true,
        ));

  Future<ApiResult<T>> get<T>(
    String path, {
    Map<String, dynamic>? query,
    bool requireAuth = true,
    String? tenantIdOverride,
    T Function(dynamic json)? fromData,
  }) =>
      _send<T>('GET', path, query: query, requireAuth: requireAuth, tenantIdOverride: tenantIdOverride, fromData: fromData);

  Future<ApiResult<T>> post<T>(
    String path, {
    Object? body,
    bool requireAuth = true,
    String? tenantIdOverride,
    T Function(dynamic json)? fromData,
  }) =>
      _send<T>('POST', path, body: body, requireAuth: requireAuth, tenantIdOverride: tenantIdOverride, fromData: fromData);

  Future<ApiResult<T>> put<T>(
    String path, {
    Object? body,
    bool requireAuth = true,
    T Function(dynamic json)? fromData,
  }) =>
      _send<T>('PUT', path, body: body, requireAuth: requireAuth, fromData: fromData);

  Future<ApiResult<T>> delete<T>(
    String path, {
    bool requireAuth = true,
    T Function(dynamic json)? fromData,
  }) =>
      _send<T>('DELETE', path, requireAuth: requireAuth, fromData: fromData);

  /// Sends one file as a form. The form is built again for each try, because one that has been sent
  /// can't be sent a second time after the sign-in is refreshed.
  Future<ApiResult<T>> upload<T>(
    String path, {
    required Uint8List bytes,
    required String fileName,
    Map<String, String> fields = const {},
    T Function(dynamic json)? fromData,
  }) {
    final lower = fileName.toLowerCase();
    final type = lower.endsWith('.png')
        ? DioMediaType('image', 'png')
        : lower.endsWith('.jpg') || lower.endsWith('.jpeg')
            ? DioMediaType('image', 'jpeg')
            : null;
    FormData form() =>
        FormData.fromMap({...fields, 'file': MultipartFile.fromBytes(bytes, filename: fileName, contentType: type)});
    return _send<T>('POST', path, body: form, requireAuth: true, fromData: fromData);
  }

  Future<ApiResult<T>> _send<T>(
    String method,
    String path, {
    Map<String, dynamic>? query,
    Object? body,
    required bool requireAuth,
    String? tenantIdOverride,
    T Function(dynamic json)? fromData,
  }) async {
    Response resp;
    try {
      resp = await _rawSend(method, path, query: query, body: body, requireAuth: requireAuth, tenantIdOverride: tenantIdOverride);
    } catch (e) {
      return ApiResult.offline('${_l10n().errorCantReachServer} ${_friendlyNetworkError(e)}');
    }

    // One transparent refresh-and-retry on 401, if we have a refresh token at all.
    if (resp.statusCode == 401 && requireAuth) {
      final outcome = await _refresh();
      if (outcome == _RefreshOutcome.unavailable) {
        // Couldn't ask, so we don't know the session is dead. No status code, so callers don't
        // mistake this for a rejected session.
        return ApiResult.offline('${_l10n().errorCantReachServer} ${_l10n().errorCheckInternet}');
      }
      if (outcome == _RefreshOutcome.rejected) {
        onSessionExpired?.call();
        return ApiResult.failure(_l10n().errorSessionEnded, statusCode: 401);
      }
      if (outcome == _RefreshOutcome.refreshed) {
        try {
          resp = await _rawSend(method, path, query: query, body: body, requireAuth: requireAuth, tenantIdOverride: tenantIdOverride);
        } catch (e) {
          return ApiResult.offline('${_l10n().errorCantReachServer} ${_friendlyNetworkError(e)}');
        }
      }
    }

    final envelope = resp.data;
    if (envelope is! Map) {
      return ApiResult.failure(_l10n().errorUnexpectedResponse, statusCode: resp.statusCode);
    }

    final success = envelope['success'] == true;
    final message = envelope['message'] as String?;
    final data = envelope['data'];

    if (!success) {
      return ApiResult.failure(
        (message == null || message.isEmpty) ? _l10n().errorGeneric : message,
        statusCode: resp.statusCode,
        details: data is Map ? data : null,
      );
    }

    try {
      final parsed = fromData != null ? fromData(data) : data as T;
      return ApiResult.success(parsed, statusCode: resp.statusCode);
    } catch (e) {
      return ApiResult.failure(_l10n().errorUnreadableResponse);
    }
  }

  /// Downloads a private file, such as a student's photo, with the user's sign-in. Null if it can't
  /// be loaded. Only takes gateway-relative paths, so the token is never sent to another host.
  Future<Uint8List?> getBytes(String path) async {
    if (!path.startsWith('/') || path.startsWith('//')) return null;
    try {
      var resp = await _rawSend('GET', path, requireAuth: true, responseType: ResponseType.bytes);
      if (resp.statusCode == 401) {
        final outcome = await _refresh();
        if (outcome == _RefreshOutcome.rejected) onSessionExpired?.call();
        if (outcome != _RefreshOutcome.refreshed) return null;
        resp = await _rawSend('GET', path, requireAuth: true, responseType: ResponseType.bytes);
      }
      final data = resp.data;
      return resp.statusCode == 200 && data is List<int> && data.isNotEmpty ? Uint8List.fromList(data) : null;
    } catch (_) {
      return null;
    }
  }

  Future<Response> _rawSend(
    String method,
    String path, {
    Map<String, dynamic>? query,
    Object? body,
    required bool requireAuth,
    String? tenantIdOverride,
    ResponseType? responseType,
  }) async {
    final headers = <String, String>{ApiConfig.clientTypeHeader: ApiConfig.clientTypeValue};

    final tenantId = tenantIdOverride ?? await SecureStorage.tenantIdentifier;
    if (tenantId != null && tenantId.isNotEmpty) headers[ApiConfig.tenantHeader] = tenantId;

    if (requireAuth) {
      final token = await SecureStorage.accessToken;
      if (token != null) headers['Authorization'] = 'Bearer $token';
    }

    return _dio.request(
      path,
      queryParameters: query,
      data: body is FormData Function() ? body() : body,
      options: Options(
        method: method,
        headers: headers,
        responseType: responseType,
        // The server makes a small copy of a picture before it answers.
        receiveTimeout: body is FormData Function() ? const Duration(seconds: 60) : null,
      ),
    );
  }

  Future<_RefreshOutcome> _refresh() =>
      _refreshInFlight ??= _tryRefresh().whenComplete(() => _refreshInFlight = null);

  Future<_RefreshOutcome> _tryRefresh() async {
    try {
      final refreshToken = await SecureStorage.refreshToken;
      if (refreshToken == null) return _RefreshOutcome.rejected;

      final resp = await _dio.post(
        '/api/auth/refresh',
        data: {'refreshToken': refreshToken},
        options: Options(headers: {ApiConfig.clientTypeHeader: ApiConfig.clientTypeValue}),
      );

      final status = resp.statusCode ?? 0;
      if (status == 400 || status == 401 || status == 403) return _RefreshOutcome.rejected;
      final envelope = resp.data;
      if (status != 200 || envelope is! Map || envelope['success'] != true) return _RefreshOutcome.unavailable;

      // camelCase, like every other response body (see the casing note in auth_models.dart).
      final data = envelope['data'] as Map?;
      final newAccess = data?['accessToken'] as String?;
      final newRefresh = data?['refreshToken'] as String?;
      if (newAccess == null || newRefresh == null) return _RefreshOutcome.unavailable;

      await SecureStorage.saveTokens(accessToken: newAccess, refreshToken: newRefresh);
      return _RefreshOutcome.refreshed;
    } catch (_) {
      return _RefreshOutcome.unavailable;
    }
  }

  String _friendlyNetworkError(Object e) {
    if (e is DioException) {
      switch (e.type) {
        case DioExceptionType.connectionTimeout:
        case DioExceptionType.receiveTimeout:
        case DioExceptionType.sendTimeout:
          return _l10n().errorTimedOut;
        case DioExceptionType.connectionError:
          return _l10n().errorCheckInternet;
        default:
          return kDebugMode ? e.message ?? '' : _l10n().errorPleaseTryAgain;
      }
    }
    return _l10n().errorPleaseTryAgain;
  }
}

enum _RefreshOutcome { refreshed, rejected, unavailable }
