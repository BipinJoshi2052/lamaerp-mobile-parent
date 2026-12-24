/// GET /api/auth/tenant/resolve's response shape.
///
/// NOTE on casing: the gateway's ResponseEnvelopeMiddleware wraps every /api/* response in
/// { success, data, message }, but `data` itself is the original endpoint's own JSON untouched —
/// and ASP.NET Core minimal APIs serialize with System.Text.Json's Web defaults, which camelCase
/// every property. So every key here is camelCase (`identifier`, not `Identifier`), even though
/// the C# record/anonymous-object property is PascalCase.
class TenantInfo {
  final String identifier;
  final String? code;
  final String name;
  final String? verticalName;
  final String? logoUrl;

  TenantInfo({
    required this.identifier,
    required this.code,
    required this.name,
    required this.verticalName,
    required this.logoUrl,
  });

  factory TenantInfo.fromJson(Map json) => TenantInfo(
        identifier: json['identifier'] as String,
        code: json['code'] as String?,
        name: json['name'] as String? ?? '',
        verticalName: json['verticalName'] as String?,
        logoUrl: json['logoUrl'] as String?,
      );
}

/// Shared by /tenant/login, /tenant/login/email-code/verify — both return the same LoginResponse.
class LoginResult {
  final String userId;
  final String name;
  final String email;
  final String role;
  final String? accessToken;
  final String? refreshToken;
  final DateTime? expiresAtUtc;
  final String? tenantIdentifier;
  final bool twoFactorRequired;
  final String? pendingFactor;
  final bool subscriptionExpired;
  final int? subscriptionExpiringInDays;

  LoginResult({
    required this.userId,
    required this.name,
    required this.email,
    required this.role,
    required this.accessToken,
    required this.refreshToken,
    required this.expiresAtUtc,
    required this.tenantIdentifier,
    required this.twoFactorRequired,
    required this.pendingFactor,
    required this.subscriptionExpired,
    required this.subscriptionExpiringInDays,
  });

  factory LoginResult.fromJson(Map json) => LoginResult(
        userId: json['userId'] as String? ?? '',
        name: json['name'] as String? ?? '',
        email: json['email'] as String? ?? '',
        role: json['role'] as String? ?? '',
        accessToken: json['accessToken'] as String?,
        refreshToken: json['refreshToken'] as String?,
        expiresAtUtc: json['expiresAtUtc'] != null ? DateTime.tryParse(json['expiresAtUtc'] as String) : null,
        tenantIdentifier: json['tenantIdentifier'] as String?,
        twoFactorRequired: json['twoFactorRequired'] as bool? ?? false,
        pendingFactor: json['pendingFactor'] as String?,
        subscriptionExpired: json['subscriptionExpired'] as bool? ?? false,
        subscriptionExpiringInDays: json['subscriptionExpiringInDays'] as int?,
      );

  bool get hasTokens => (accessToken ?? '').isNotEmpty && (refreshToken ?? '').isNotEmpty;
}

/// GET /api/auth/me's response shape — just the JWT claims, no phone/address (Account screen's
/// profile editor is a later piece of work; this is enough to show who's signed in).
class CurrentUser {
  final String userId;
  final String name;
  final String email;
  final String role;
  final String? tenantIdentifier;
  final String? tenantVerticalName;

  CurrentUser({
    required this.userId,
    required this.name,
    required this.email,
    required this.role,
    required this.tenantIdentifier,
    required this.tenantVerticalName,
  });

  factory CurrentUser.fromJson(Map json) => CurrentUser(
        userId: json['userId'] as String? ?? '',
        name: json['name'] as String? ?? '',
        email: json['email'] as String? ?? '',
        role: json['role'] as String? ?? '',
        tenantIdentifier: json['tenantIdentifier'] as String?,
        tenantVerticalName: json['tenantVerticalName'] as String?,
      );

  Map<String, dynamic> toJson() => {
        'userId': userId,
        'name': name,
        'email': email,
        'role': role,
        'tenantIdentifier': tenantIdentifier,
        'tenantVerticalName': tenantVerticalName,
      };

  bool get isStudent => role.trim().toLowerCase() == 'student';
}
