import 'package:felectronic_clave/src/models/clave_auth_method.dart';
import 'package:felectronic_clave/src/models/clave_loa_level.dart';
import 'package:flutter/foundation.dart';

/// {@template clave_config}
/// The gateway, client and options of a Cl@ve login.
///
/// ```dart
/// const realm = 'https://auth-api.redsara.es/auth/realms/...';
/// final config = ClaveConfig(
///   discoveryUrl: '$realm/.well-known/openid-configuration',
///   clientId: 'my-client-id',
///   redirectUri: 'com.example.app://login-callback',
///   userInfoUrl: '$realm/protocol/openid-connect/userinfo',
///   logoutUrl: '$realm/protocol/openid-connect/logout',
/// );
/// ```
/// {@endtemplate}
@immutable
class ClaveConfig {
  /// {@macro clave_config}
  const ClaveConfig({
    required this.discoveryUrl,
    required this.clientId,
    required this.redirectUri,
    required this.userInfoUrl,
    required this.logoutUrl,
    this.clientSecret,
    this.defaultLoa = ClaveLoaLevel.low,
    this.enabledMethods = const [
      ClaveAuthMethod.clavePin,
      ClaveAuthMethod.clavePermanente,
      ClaveAuthMethod.electronicCertificate,
      ClaveAuthMethod.claveMovil,
    ],
    this.claveMobileCreateUrl,
    this.claveMobileValidateUrl,
    this.preferEphemeralSession = true,
    this.promptLogin = true,
    this.allowInsecureConnections = false,
    this.authorizationUrl,
    this.tokenUrl,
  });

  /// OpenID Connect discovery endpoint URL.
  final String discoveryUrl;

  /// Authorization endpoint. With [tokenUrl], saves fetching [discoveryUrl]
  /// on every login and refresh.
  final String? authorizationUrl;

  /// Token endpoint; see [authorizationUrl].
  final String? tokenUrl;

  /// OAuth 2.0 client identifier.
  final String clientId;

  /// OAuth 2.0 redirect URI (must match native app configuration).
  final String redirectUri;

  /// OAuth 2.0 client secret, if the gateway registered the client with one.
  ///
  /// Anyone can extract it from an app. PKCE is what protects the login.
  final String? clientSecret;

  /// UserInfo endpoint for token validation.
  final String userInfoUrl;

  /// Logout endpoint.
  final String logoutUrl;

  /// Default Level of Assurance for login requests.
  final ClaveLoaLevel defaultLoa;

  /// Authentication methods available to the user.
  final List<ClaveAuthMethod> enabledMethods;

  /// Cl@ve Movil notification creation endpoint, if that method is enabled.
  final String? claveMobileCreateUrl;

  /// Cl@ve Movil token validation endpoint, if that method is enabled.
  final String? claveMobileValidateUrl;

  /// Whether the login browser starts without Safari's cookies, on iOS.
  ///
  /// Otherwise whoever opens the app can reuse a Cl@ve session open in Safari.
  final bool preferEphemeralSession;

  /// Whether to always ask the user to authenticate, with `prompt=login`.
  ///
  /// Otherwise the gateway may answer from a session it already has.
  final bool promptLogin;

  /// Whether to permit plain HTTP and untrusted certificates.
  ///
  /// **Never enable this in a shipped build.** It is for test gateways with
  /// self-signed certificates.
  final bool allowInsecureConnections;

  /// The OAuth issuer, which [discoveryUrl] is under.
  String get issuerUrl =>
      discoveryUrl.replaceAll('/.well-known/openid-configuration', '');
}
