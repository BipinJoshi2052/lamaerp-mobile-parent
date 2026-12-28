/// Outcome of an API call with the backend's {success, data, message} (or bare) envelope already
/// unwrapped. Mirrors the existing MAUI apps' own ApiResult<T> pattern (see
/// src/Mobile/School/Parents/Services/ApiClient.cs in the main repo) so anyone familiar with that
/// app recognizes this immediately.
class ApiResult<T> {
  final bool ok;
  final T? data;
  final String? error;
  final int? statusCode;

  /// No answer came back at all. The request may or may not have arrived.
  final bool isOffline;

  /// What a refusal says besides its message, such as `code`.
  final Map? details;

  const ApiResult._({required this.ok, this.data, this.error, this.statusCode, this.isOffline = false, this.details});

  factory ApiResult.success(T data, {int? statusCode}) =>
      ApiResult._(ok: true, data: data, statusCode: statusCode);

  factory ApiResult.failure(String error, {int? statusCode, Map? details}) =>
      ApiResult._(ok: false, error: error, statusCode: statusCode, details: details);

  factory ApiResult.offline(String error) => ApiResult._(ok: false, error: error, isOffline: true);

  /// No answer, or one from a server that isn't working. A saved copy is better than an error then.
  bool get isUnreachable => isOffline || (statusCode ?? 0) >= 500;

  String? get code => details?['code'] as String?;

  /// For FutureProviders: throws on failure so the screen shows an error, not an empty list.
  T get dataOrThrow {
    if (!ok) throw ApiException(error ?? 'Something went wrong. Please try again.', statusCode: statusCode, isOffline: isOffline);
    return data as T;
  }
}

class ApiException implements Exception {
  final String message;
  final int? statusCode;
  final bool isOffline;
  const ApiException(this.message, {this.statusCode, this.isOffline = false});

  @override
  String toString() => message;
}
