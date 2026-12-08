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
}
