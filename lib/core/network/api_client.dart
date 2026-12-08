import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../storage/secure_storage.dart';
import 'api_config.dart';
import 'api_result.dart';

/// Thin HTTP layer for the tenant API: attaches X-Tenant-Id/X-Client-Type/bearer token, unwraps
/// the backend's uniform `{ success, data, message }` envelope (every /api/* response is wrapped
/// in this by the gateway's ResponseEnvelopeMiddleware — see src/ApiGateway/Middleware in the main
/// repo), and transparently refreshes the access token once on a 401 before giving up. Mirrors the
/// existing MAUI Parents app's own ApiClient (src/Mobile/School/Parents/Services/ApiClient.cs).
///
/// `data` fields inside the envelope are PascalCase (the backend's C# property names pass through
/// the envelope wrapper unchanged) — every model's fromJson in this app reads PascalCase keys.
class ApiClient {
  final Dio _dio;
  bool _isRefreshing = false;

  ApiClient() : _dio = Dio(BaseOptions(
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
      return ApiResult.failure("Can't reach the server. ${_friendlyNetworkError(e)}");
    }

    // One transparent refresh-and-retry on 401, if we have a refresh token at all.
    if (resp.statusCode == 401 && requireAuth && !_isRefreshing) {
      final refreshed = await _tryRefresh();
      if (refreshed) {
        try {
          resp = await _rawSend(method, path, query: query, body: body, requireAuth: requireAuth, tenantIdOverride: tenantIdOverride);
        } catch (e) {
          return ApiResult.failure("Can't reach the server. ${_friendlyNetworkError(e)}");
        }
      }
    }

    final envelope = resp.data;
    if (envelope is! Map) {
      return ApiResult.failure('Unexpected response from server.', statusCode: resp.statusCode);
    }

    final success = envelope['success'] == true;
    final message = envelope['message'] as String?;
    final data = envelope['data'];

    if (!success) {
      return ApiResult.failure(
        (message == null || message.isEmpty) ? 'Something went wrong. Please try again.' : message,
        statusCode: resp.statusCode,
      );
    }

    try {
      final parsed = fromData != null ? fromData(data) : data as T;
      return ApiResult.success(parsed, statusCode: resp.statusCode);
    } catch (e) {
      return ApiResult.failure('Could not read the server response.');
    }
  }

  Future<Response> _rawSend(
    String method,
    String path, {
    Map<String, dynamic>? query,
    Object? body,
    required bool requireAuth,
    String? tenantIdOverride,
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
      data: body,
      options: Options(method: method, headers: headers),
    );
  }

  Future<bool> _tryRefresh() async {
    _isRefreshing = true;
    try {
      final refreshToken = await SecureStorage.refreshToken;
      if (refreshToken == null) return false;

      final resp = await _dio.post(
        '/api/auth/refresh',
        data: {'refreshToken': refreshToken},
        options: Options(headers: {ApiConfig.clientTypeHeader: ApiConfig.clientTypeValue}),
      );

      if (resp.statusCode != 200) return false;
      final envelope = resp.data;
      if (envelope is! Map || envelope['success'] != true) return false;

      final data = envelope['data'] as Map?;
      final newAccess = data?['AccessToken'] as String?;
      final newRefresh = data?['RefreshToken'] as String?;
      if (newAccess == null || newRefresh == null) return false;

      await SecureStorage.saveTokens(accessToken: newAccess, refreshToken: newRefresh);
      return true;
    } catch (_) {
      return false;
    } finally {
      _isRefreshing = false;
    }
  }

  String _friendlyNetworkError(Object e) {
    if (e is DioException) {
      switch (e.type) {
        case DioExceptionType.connectionTimeout:
        case DioExceptionType.receiveTimeout:
        case DioExceptionType.sendTimeout:
          return 'The request timed out.';
        case DioExceptionType.connectionError:
          return 'Check your internet connection.';
        default:
          return kDebugMode ? e.message ?? '' : 'Please try again.';
      }
    }
    return 'Please try again.';
  }
}
