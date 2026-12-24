/// Outcome of an API call with the backend's {success, data, message} (or bare) envelope already
/// unwrapped. Mirrors the existing MAUI apps' own ApiResult<T> pattern (see
/// src/Mobile/School/Parents/Services/ApiClient.cs in the main repo) so anyone familiar with that
/// app recognizes this immediately.
class ApiResult<T> {
  final bool ok;
  final T? data;
  final String? error;
  final int? statusCode;

  const ApiResult._({required this.ok, this.data, this.error, this.statusCode});

  factory ApiResult.success(T data, {int? statusCode}) =>
      ApiResult._(ok: true, data: data, statusCode: statusCode);

  factory ApiResult.failure(String error, {int? statusCode}) =>
      ApiResult._(ok: false, error: error, statusCode: statusCode);

  /// For FutureProviders: throws on failure so the screen shows an error, not an empty list.
  T get dataOrThrow {
    if (!ok) throw ApiException(error ?? 'Something went wrong. Please try again.', statusCode: statusCode);
    return data as T;
  }
}

class ApiException implements Exception {
  final String message;
  final int? statusCode;
  const ApiException(this.message, {this.statusCode});

  @override
  String toString() => message;
}
