import 'package:felectronic_clave/src/config/clave_config.dart';
import 'package:felectronic_clave/src/models/clave_auth_result.dart';
import 'package:felectronic_clave/src/network/clave_http_client.dart';
import 'package:felectronic_clave/src/session/app_auth_failure.dart';
import 'package:felectronic_clave/src/session/clave_service.dart';
import 'package:felectronic_clave/src/storage/clave_token_storage.dart';
import 'package:felectronic_clave/src/utils/jwt_parser.dart';
import 'package:flutter/services.dart';
import 'package:flutter_appauth/flutter_appauth.dart';

/// Keeps the tokens of the current session: stores, refreshes and ends them.
final class ClaveSessionManager {
  /// Keeps the session of [_config] in [_storage].
  ClaveSessionManager(this._config, this._appAuth, this._storage, this._http);

  final ClaveConfig _config;
  final FlutterAppAuth _appAuth;
  final ClaveTokenStorage _storage;
  final ClaveHttpClient _http;

  Future<String?>? _refreshing;
  int _generation = 0;

  /// Replaces the session with [result], including its refresh token: one left
  /// from before could belong to somebody else.
  Future<ClaveAuthResult> start(ClaveAuthResult result) async {
    _generation++;
    await _storage.saveAccessToken(result.accessToken);
    await switch (result.refreshToken) {
      final String token => _storage.saveRefreshToken(token),
      null => _storage.deleteRefreshToken(),
    };
    return result;
  }

  /// A token that has not expired, refreshing it only if it has to.
  Future<String?> validToken() async {
    final token = await _storage.getAccessToken();
    final isFresh = token != null && JwtParser.isFresh(token);
    return isFresh ? token : await refresh();
  }

  /// Refreshes the access token. Calls that overlap share one request, since a
  /// server that rotates refresh tokens accepts each of them once.
  Future<String?> refresh() =>
      _refreshing ??= _refresh().whenComplete(() => _refreshing = null);

  Future<String?> _refresh() async {
    final refreshToken = await _storage.getRefreshToken();
    if (refreshToken == null) return null;
    final generation = _generation;
    try {
      final response = await _appAuth.token(_request(refreshToken));
      if (generation != _generation) return await _storage.getAccessToken();
      final rotated = response.refreshToken;
      if (rotated != null) await _storage.saveRefreshToken(rotated);
      final accessToken = response.accessToken;
      if (accessToken != null) await _storage.saveAccessToken(accessToken);
      return accessToken;
    } on PlatformException catch (e) {
      if (!e.isSpentGrant) throw e.toClaveError();
      if (generation == _generation) await end();
      return null;
    }
  }

  TokenRequest _request(String refreshToken) => TokenRequest(
    _config.clientId,
    _config.redirectUri,
    clientSecret: _config.clientSecret,
    discoveryUrl: _config.discoveryUrlIfNeeded,
    serviceConfiguration: _config.serviceConfiguration,
    refreshToken: refreshToken,
    allowInsecureConnections: _config.allowInsecureConnections,
  );

  /// Forgets the session, then tells the server if it can be reached.
  Future<void> end() async {
    _generation++;
    final access = await _storage.getAccessToken();
    final refresh = await _storage.getRefreshToken();
    await _storage.deleteAccessToken();
    await _storage.deleteRefreshToken();
    await _storage.clearBackup();
    await _storage.deleteDocument();
    if (access == null && refresh == null) return;
    try {
      await _http.logout(
        url: _config.logoutUrl,
        clientId: _config.clientId,
        clientSecret: _config.clientSecret,
        accessToken: access ?? '',
        refreshToken: refresh ?? '',
      );
    } on ClaveNetworkException {
      return;
    }
  }
}
