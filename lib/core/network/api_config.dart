/// Resolves the API base URL for the current build.
///
/// RELEASE → the production gateway. The tenant is carried entirely in the X-Tenant-Id header
///           (the school code from the sign-in screen), so a single fixed host serves every
///           organization — see TenantResolutionMiddleware in the backend, which now accepts a
///           code there in addition to an identifier or full domain.
/// DEBUG   → the shared dev gateway (api.softwaresharktech.com.np), same fixed-host-plus-header
///           pattern as production, just pointed at the dev server (45.115.217.22) instead of
///           prod. HTTPS already, so no cleartext-traffic exception is needed for this to work on
///           an emulator/device.
class ApiConfig {
  ApiConfig._();

  static const String _debugBaseUrl = 'https://api.softwaresharktech.com.np';
  static const String productionBaseUrl = 'https://lamaerp.com';

  static String get baseUrl {
    var isRelease = true;
    assert(() {
      isRelease = false;
      return true;
    }());
    return isRelease ? productionBaseUrl : _debugBaseUrl;
  }

  static const clientTypeHeader = 'X-Client-Type';
  static const clientTypeValue = 'mobile';
  static const tenantHeader = 'X-Tenant-Id';

  /// Endpoints like tenant/resolve return file URLs (logos, attachments) as a path relative to
  /// the gateway (e.g. "/api/files/blob/public/..."), not a full URL — Image.network and friends
  /// need an absolute one. Already-absolute values (a CDN URL, say) pass through untouched.
  static String resolveUrl(String urlOrPath) =>
      urlOrPath.startsWith('http://') || urlOrPath.startsWith('https://') ? urlOrPath : '$baseUrl$urlOrPath';
}
