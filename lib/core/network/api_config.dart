/// Resolves the API base URL for the current build.
///
/// RELEASE → the production gateway. The tenant is carried entirely in the X-Tenant-Id header
///           (the school code from the sign-in screen), so a single fixed host serves every
///           organization — see TenantResolutionMiddleware in the backend, which now accepts a
///           code there in addition to an identifier or full domain.
/// DEBUG   → a fixed local gateway on your LAN, so you can test against a stack running on your
///           PC. Replace with your machine's LAN IPv4 (run `ipconfig`/`ifconfig`); the phone/
///           emulator must be able to reach it, so prefer a real LAN IP over localhost/10.0.2.2
///           unless you've confirmed your emulator's loopback mapping.
class ApiConfig {
  ApiConfig._();

  static const String _debugBaseUrl = 'http://192.168.1.42:5001';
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
}
