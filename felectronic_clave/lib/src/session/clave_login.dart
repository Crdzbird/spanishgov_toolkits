import 'package:felectronic_clave/src/config/clave_config.dart';
import 'package:felectronic_clave/src/errors/clave_error.dart';
import 'package:felectronic_clave/src/models/clave_auth_method.dart';
import 'package:felectronic_clave/src/models/clave_auth_result.dart';
import 'package:felectronic_clave/src/models/clave_loa_level.dart';
import 'package:felectronic_clave/src/session/app_auth_failure.dart';
import 'package:felectronic_clave/src/session/clave_service.dart';
import 'package:flutter/services.dart';
import 'package:flutter_appauth/flutter_appauth.dart';

/// Runs the browser login. Stores nothing.
final class ClaveLogin {
  /// Logs in with [_config] through [_appAuth].
  const ClaveLogin(this._config, this._appAuth);

  final ClaveConfig _config;
  final FlutterAppAuth _appAuth;

  /// Authenticates with [method], at [loa] or the configured level.
  ///
  /// The gateway rejects a level the method cannot reach rather than lowering
  /// it, so that is refused here. A certificate always gives medium.
  Future<ClaveAuthResult> run(
    ClaveAuthMethod method,
    ClaveLoaLevel? loa,
  ) async {
    final level = method == ClaveAuthMethod.electronicCertificate
        ? ClaveLoaLevel.medium
        : loa ?? _config.defaultLoa;
    if (!method.supportsLoa(level)) {
      throw ClaveUnknownError(
        '${method.name} cannot authenticate at ${level.name} '
        'level of assurance',
      );
    }
    try {
      final response = await _appAuth.authorizeAndExchangeCode(
        _request(method, level),
      );
      return _result(response);
    } on FlutterAppAuthUserCancelledException {
      throw const ClaveAuthCancelledError();
    } on PlatformException catch (e) {
      throw e.toClaveError();
    } on MissingPluginException {
      throw const ClaveUnknownError(
        'Login is available on Android, iOS and macOS only. Elsewhere, give '
        'ClaveRepository a FlutterAppAuth of your own.',
      );
    }
  }

  AuthorizationTokenRequest _request(
    ClaveAuthMethod method,
    ClaveLoaLevel level,
  ) => AuthorizationTokenRequest(
    _config.clientId,
    _config.redirectUri,
    clientSecret: _config.clientSecret,
    discoveryUrl: _config.discoveryUrlIfNeeded,
    serviceConfiguration: _config.serviceConfiguration,
    scopes: ['openid'],
    promptValues: _config.promptLogin ? const ['login'] : null,
    externalUserAgent: _config.preferEphemeralSession
        ? ExternalUserAgent.ephemeralAsWebAuthenticationSession
        : ExternalUserAgent.asWebAuthenticationSession,
    allowInsecureConnections: _config.allowInsecureConnections,
    additionalParameters: {'loa': '${level.value}', 'idp': method.idpValue},
  );

  ClaveAuthResult _result(AuthorizationTokenResponse response) {
    final accessToken = response.accessToken;
    if (accessToken == null) {
      throw const ClaveUnknownError(
        'the token exchange succeeded but returned no access token',
      );
    }
    final now = DateTime.now();
    return ClaveAuthResult(
      accessToken: accessToken,
      refreshToken: response.refreshToken,
      expiresIn: response.accessTokenExpirationDateTime
          ?.difference(now)
          .inSeconds,
      issuedAt: now,
    );
  }
}
