part of 'clave_repository.dart';

/// Cl@ve Movil, where the user approves on the Cl@ve app.
mixin _ClaveRepositoryMobile {
  ClaveConfig get config;
  ClaveTokenStorage get _storage;
  ClaveHttpClient get _httpClient;
  ClaveSessionManager get _session;

  /// Sends a Cl@ve Movil notification code for the given [document].
  ///
  /// - [document]: DNI (e.g. `12345678Z`) or NIE (e.g. `X1234567L`).
  /// - [contrast]: Validity date (`dd-MM-yyyy`) for DNI, or support number
  ///   (`C12345678` / `E12345678`) for NIE.
  ///
  /// Returns a [ClaveMobileSession] for [validateNotificationCode], or for
  /// `ClaveMobilePoller`, which calls it until the user answers.
  ///
  /// Throws [ClaveInvalidContrastError] if the contrast doesn't match.
  /// Throws [ClaveRequestAlreadySentError] if a request is already pending.
  Future<ClaveMobileSession> sendNotificationCode({
    required String document,
    required String contrast,
  }) async {
    final session = await _mobile.request(document, contrast);
    await _storage.saveDocument(document);
    return session;
  }

  /// Asks once whether the user has approved, and logs in if so.
  ///
  /// Throws [ClaveIdleError] if the user hasn't responded yet (keep polling).
  /// Throws [ClaveSessionExpiredError] if the session timed out.
  /// Throws [ClaveRefusedError] if the user rejected the request.
  Future<ClaveAuthResult> validateNotificationCode({
    required ClaveMobileSession session,
  }) async => _session.start(await _mobile.validate(session));

  ClaveMobileLogin get _mobile => ClaveMobileLogin(config, _httpClient);
}
