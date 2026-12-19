import 'package:felectronic_clave/src/config/clave_config.dart';
import 'package:felectronic_clave/src/errors/clave_error.dart';
import 'package:felectronic_clave/src/mobile/clave_mobile_failure.dart';
import 'package:felectronic_clave/src/models/clave_auth_result.dart';
import 'package:felectronic_clave/src/models/clave_mobile_session.dart';
import 'package:felectronic_clave/src/network/clave_http_client.dart';

/// Logs in by asking the user to approve on the Cl@ve app. Stores nothing.
final class ClaveMobileLogin {
  /// Uses the Cl@ve Movil endpoints of [_config].
  const ClaveMobileLogin(this._config, this._http);

  final ClaveConfig _config;
  final ClaveHttpClient _http;

  /// Asks the holder of [document] to approve.
  Future<ClaveMobileSession> request(String document, String contrast) async {
    final url = _required(_config.claveMobileCreateUrl, 'create');
    final response = await _reporting(
      () => _http.createNotificationCode(
        url: url,
        clientId: _config.clientId,
        clientSecret: _config.clientSecret,
        document: document,
        contrast: contrast,
      ),
    );
    final token = ClaveKeyValues.read(response, ClaveKeyValues.mobileToken);
    if (token.isEmpty) {
      throw const ClaveUnknownError('Cl@ve Movil answered with no session.');
    }
    return ClaveMobileSession(
      token: token,
      verificationCode: ClaveKeyValues.read(
        response,
        ClaveKeyValues.verificationCode,
      ),
      document: document,
    );
  }

  /// The tokens, once the user has approved. [ClaveIdleError] until then.
  Future<ClaveAuthResult> validate(ClaveMobileSession session) async {
    final url = _required(_config.claveMobileValidateUrl, 'validate');
    final response = await _reporting(
      () => _http.validateNotificationCode(
        url: url,
        clientId: _config.clientId,
        clientSecret: _config.clientSecret,
        nif: session.document,
        tokenClaveMovil: session.token,
      ),
    );
    final accessToken = response['access_token'];
    if (accessToken is! String || accessToken.isEmpty) {
      throw const ClaveIdleError();
    }
    final refreshToken = response['refresh_token'];
    final expiresIn = response['expires_in'];
    return ClaveAuthResult(
      accessToken: accessToken,
      refreshToken: refreshToken is String ? refreshToken : null,
      expiresIn: expiresIn is int ? expiresIn : null,
      issuedAt: DateTime.now(),
    );
  }

  String _required(String? url, String name) {
    if (url != null && url.isNotEmpty) return url;
    throw ClaveUnknownError('Cl@ve Movil $name URL not configured.');
  }

  Future<T> _reporting<T>(Future<T> Function() call) async {
    try {
      return await call();
    } on ClaveNetworkException catch (e) {
      throw ClaveDiscoveryFailedError(e.message);
    } on ClaveApiException catch (e) {
      throw e.toClaveError();
    }
  }
}
