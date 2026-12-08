/// GET /api/auth/tenant/resolve's response shape.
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
        identifier: json['Identifier'] as String,
        code: json['Code'] as String?,
        name: json['Name'] as String? ?? '',
        verticalName: json['VerticalName'] as String?,
        logoUrl: json['LogoUrl'] as String?,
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
        userId: json['UserId'] as String? ?? '',
        name: json['Name'] as String? ?? '',
        email: json['Email'] as String? ?? '',
        role: json['Role'] as String? ?? '',
        accessToken: json['AccessToken'] as String?,
        refreshToken: json['RefreshToken'] as String?,
        expiresAtUtc: json['ExpiresAtUtc'] != null ? DateTime.tryParse(json['ExpiresAtUtc'] as String) : null,
        tenantIdentifier: json['TenantIdentifier'] as String?,
        twoFactorRequired: json['TwoFactorRequired'] as bool? ?? false,
        pendingFactor: json['PendingFactor'] as String?,
        subscriptionExpired: json['SubscriptionExpired'] as bool? ?? false,
        subscriptionExpiringInDays: json['SubscriptionExpiringInDays'] as int?,
      );

  bool get hasTokens => accessToken != null && refreshToken != null;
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
        userId: json['UserId'] as String? ?? '',
        name: json['Name'] as String? ?? '',
        email: json['Email'] as String? ?? '',
        role: json['Role'] as String? ?? '',
        tenantIdentifier: json['TenantIdentifier'] as String?,
        tenantVerticalName: json['TenantVerticalName'] as String?,
      );
}
