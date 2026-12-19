part of 'clave_repository.dart';

/// The stored session.
mixin _ClaveRepositorySession {
  /// The Cl@ve configuration.
  ClaveConfig get config;
  ClaveTokenStorage get _storage;
  ClaveHttpClient get _httpClient;
  ClaveSessionManager get _session;

  /// Returns the stored access token, or `null` if not set.
  ///
  /// It may have expired; see [getValidToken].
  Future<String?> getStoredToken() => _storage.getAccessToken();

  /// An access token that has not expired, or `null` if there is no session.
  ///
  /// Asks the server for a new one only when the stored one is about to
  /// expire, so it can be called before every request. Throws like
  /// [refreshToken].
  Future<String?> getValidToken() => _session.validToken();

  /// Refreshes the access token using the stored refresh token.
  ///
  /// Returns `null` if there is none, or if the server no longer accepts it,
  /// which ends the session. Any other failure throws a [ClaveError] and
  /// leaves the session alone. Calls that overlap share one request.
  Future<String?> refreshToken() => _session.refresh();

  /// The claims of the userInfo endpoint for the current session.
  ///
  /// Empty if there is no session, or if the server rejects it, which ends it.
  /// Throws [ClaveDiscoveryFailedError] if the server is unreachable.
  Future<Map<String, dynamic>> validateToken() async {
    final token = await getValidToken();
    if (token == null) return {};
    final claims = await _userInfo(token);
    if (claims != null) return claims;

    final isStored = await getStoredToken() == token;
    final renewed = isStored ? await refreshToken() : await getStoredToken();
    final retried = renewed == null ? null : await _userInfo(renewed);
    if (retried != null) return retried;
    await logout();
    return {};
  }

  /// Logs out: forgets the tokens and the document, then tells the server.
  ///
  /// The session is gone from the device even if the server cannot be reached.
  Future<void> logout() => _session.end();

  /// The claims, or `null` if the server rejects [token].
  Future<Map<String, dynamic>?> _userInfo(String token) async {
    try {
      return await _httpClient.getUserInfo(
        url: config.userInfoUrl,
        accessToken: token,
      );
    } on ClaveNetworkException catch (e) {
      throw ClaveDiscoveryFailedError(e.message);
    } on ClaveApiException catch (e) {
      if (e.statusCode == 401 || e.statusCode == 403) return null;
      throw ClaveUnknownError('userInfo failed with ${e.statusCode}');
    }
  }
}
